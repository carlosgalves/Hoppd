#!/usr/bin/env bash
set -euo pipefail

# Local Auth skips per-address limits unless it can read the client from a
# header. Kong sends X-Forwarded-For. The CLI does not set
# GOTRUE_RATE_LIMIT_HEADER, so password sign-in never returns 429.
# R-ACC-10, NFR-06.

root="$(cd "$(dirname "$0")/.." && pwd)"
project_id="$(awk -F'"' '/^project_id/ { print $2; exit }' "${root}/supabase/config.toml")"
container="supabase_auth_${project_id}"

if ! docker inspect "${container}" >/dev/null 2>&1; then
  echo "Local Auth is not running. Start it with supabase start." >&2
  exit 1
fi

wait_until_healthy() {
  local status=""
  for _ in $(seq 1 60); do
    status="$(docker inspect "${container}" --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}')"
    if [[ "${status}" == "healthy" || "${status}" == "running" ]]; then
      return 0
    fi
    sleep 1
  done
  echo "Local Auth did not become healthy." >&2
  return 1
}

auth_env="$(docker inspect "${container}" --format '{{range .Config.Env}}{{println .}}{{end}}')"
if grep -q '^GOTRUE_RATE_LIMIT_HEADER=' <<<"${auth_env}"; then
  wait_until_healthy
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

label_args=()
while IFS= read -r label; do
  [[ -n "${label}" ]] && label_args+=(--label "${label}")
done < <(docker inspect "${container}" --format '{{range $key, $value := .Config.Labels}}{{printf "%s=%s\n" $key $value}}{{end}}')

host_args=()
while IFS= read -r host; do
  [[ -n "${host}" ]] && host_args+=(--add-host "${host}")
done < <(docker inspect "${container}" --format '{{range .HostConfig.ExtraHosts}}{{println .}}{{end}}')

docker stop "${container}" >/dev/null
docker rm "${container}" >/dev/null
docker run -d --name "${container}" \
  --network "${network}" --network-alias auth \
  --restart "${restart}" \
  --health-cmd 'exec wget --no-verbose --tries=1 --spider http://127.0.0.1:9999/health' \
  --health-interval 10s --health-timeout 2s --health-retries 3 --health-start-period 10s \
  "${host_args[@]}" \
  "${label_args[@]}" \
  --env-file "${env_file}" \
  "${image}" >/dev/null

wait_until_healthy
