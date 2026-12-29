#!/usr/bin/env bash
set -euo pipefail

# Local Auth skips per-address limits unless it can read the client from a
# header. Kong sends X-Forwarded-For. The CLI does not set
# GOTRUE_RATE_LIMIT_HEADER, so password sign-in never returns 429.
# R-ACC-10, NFR-06.
#
# The replacement keeps the original name, network alias, labels, command and
# health check. If it does not become healthy, the original container is put
# back, so later database tests still have Auth.

root="$(cd "$(dirname "$0")/.." && pwd)"
project_id="$(awk -F'"' '/^project_id/ { print $2; exit }' "${root}/supabase/config.toml")"
container="supabase_auth_${project_id}"
backup="${container}_before_limit"

if ! docker inspect "${container}" >/dev/null 2>&1; then
  echo "Local Auth is not running. Start it with supabase start." >&2
  exit 1
fi

wait_until_healthy() {
  local name="$1"
  local status=""
  for _ in $(seq 1 60); do
    status="$(docker inspect "${name}" --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}')"
    if [[ "${status}" == "healthy" || "${status}" == "running" ]]; then
      return 0
    fi
    sleep 1
  done
  echo "Local Auth did not become healthy." >&2
  return 1
}

restore_original() {
  docker rm -f "${container}" >/dev/null 2>&1 || true
  if docker inspect "${backup}" >/dev/null 2>&1; then
    docker rename "${backup}" "${container}"
    docker start "${container}" >/dev/null
    wait_until_healthy "${container}" || true
  fi
}

auth_env="$(docker inspect "${container}" --format '{{range .Config.Env}}{{println .}}{{end}}')"
if grep -q '^GOTRUE_RATE_LIMIT_HEADER=' <<<"${auth_env}"; then
  wait_until_healthy "${container}"
  exit 0
fi

env_file="$(mktemp)"
cleanup() {
  rm -f "${env_file}"
}
trap cleanup EXIT

umask 077
docker inspect "${container}" --format '{{range .Config.Env}}{{println .}}{{end}}' >"${env_file}"
printf '%s\n' 'GOTRUE_RATE_LIMIT_HEADER=X-Forwarded-For' >>"${env_file}"

image="$(docker inspect "${container}" --format '{{.Config.Image}}')"
network="$(docker inspect "${container}" --format '{{range $name, $_ := .NetworkSettings.Networks}}{{$name}}{{end}}')"
restart="$(docker inspect "${container}" --format '{{.HostConfig.RestartPolicy.Name}}')"
user="$(docker inspect "${container}" --format '{{.Config.User}}')"

user_args=()
if [[ -n "${user}" ]]; then
  user_args=(--user "${user}")
fi

mount_args=()
while IFS= read -r bind; do
  [[ -n "${bind}" ]] && mount_args+=(--volume "${bind}")
done < <(docker inspect "${container}" --format '{{range .HostConfig.Binds}}{{println .}}{{end}}')

port_args=()
while IFS= read -r binding; do
  [[ -n "${binding}" ]] && port_args+=(--publish "${binding}")
done < <(docker inspect "${container}" --format '{{range $port, $bindings := .HostConfig.PortBindings}}{{range $bindings}}{{if .HostPort}}{{printf "%s:%s\n" .HostPort $port}}{{end}}{{end}}{{end}}')

label_args=()
while IFS= read -r label; do
  [[ -n "${label}" ]] && label_args+=(--label "${label}")
done < <(docker inspect "${container}" --format '{{range $key, $value := .Config.Labels}}{{printf "%s=%s\n" $key $value}}{{end}}')

host_args=()
while IFS= read -r host; do
  [[ -n "${host}" ]] && host_args+=(--add-host "${host}")
done < <(docker inspect "${container}" --format '{{range .HostConfig.ExtraHosts}}{{println .}}{{end}}')

cmd_args=()
while IFS= read -r part; do
  [[ -n "${part}" ]] && cmd_args+=("${part}")
done < <(docker inspect "${container}" --format '{{range .Config.Cmd}}{{println .}}{{end}}')

docker rm -f "${backup}" >/dev/null 2>&1 || true
docker stop "${container}" >/dev/null
docker rename "${container}" "${backup}"

if ! docker run -d --name "${container}" \
  --network "${network}" --network-alias auth \
  --restart "${restart}" \
  --health-cmd 'exec wget --no-verbose --tries=1 --spider http://127.0.0.1:9999/health' \
  --health-interval 10s --health-timeout 2s --health-retries 3 --health-start-period 10s \
  "${user_args[@]}" \
  "${host_args[@]}" \
  "${mount_args[@]}" \
  "${port_args[@]}" \
  "${label_args[@]}" \
  --env-file "${env_file}" \
  "${image}" "${cmd_args[@]}" >/dev/null; then
  echo "Local Auth could not be started with the sign-in limit." >&2
  restore_original
  exit 1
fi
rm -f "${env_file}"

if ! wait_until_healthy "${container}"; then
  restore_original
  exit 1
fi

docker rm -f "${backup}" >/dev/null
