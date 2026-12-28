#!/usr/bin/env bash
set -euo pipefail

# Scans the files Git would publish, and the history of the current branch,
# for secrets. Other local branches are left out: they are not this change.
# Ignored files such as .env are left out: they are meant to hold secrets and
# are never published. Tests are left out too, in betterleaks.toml. Findings
# hide the secret itself.

required_version="2.0.3"
root="$(cd "$(dirname "$0")/.." && pwd)"
config="${root}/tool/betterleaks.toml"

if ! command -v betterleaks >/dev/null; then
  echo "Betterleaks is missing. Install version ${required_version}." >&2
  exit 1
fi

installed_version="$(betterleaks version)"
if [[ "${installed_version}" != "${required_version}" ]]; then
  echo "Betterleaks ${required_version} is required, found ${installed_version}." >&2
  exit 1
fi

cd "${root}"

scan_root="$(mktemp -d)"
trap 'rm -rf "${scan_root}"' EXIT

while IFS= read -r -d '' file; do
  if [[ -f "${file}" ]]; then
    mkdir -p "${scan_root}/$(dirname -- "${file}")"
    cp -- "${file}" "${scan_root}/${file}"
  fi
done < <(git ls-files -z -co --exclude-standard)

status=0

files_code=0
(
  cd "${scan_root}"
  betterleaks fs . --config "${config}" --redact --no-banner
) || files_code=$?
if (( files_code > status )); then
  status="${files_code}"
fi

history_code=0
betterleaks git . --config "${config}" --redact --no-banner --revision HEAD || history_code=$?
if (( history_code > status )); then
  status="${history_code}"
fi

exit "${status}"
