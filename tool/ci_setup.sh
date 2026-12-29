#!/usr/bin/env bash
set -euo pipefail

# Installs the pinned tools a GitHub job needs, besides Flutter, the Supabase
# CLI and Deno, which their own Actions install.

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}"

job="${1:-all}"
bin="${HOME}/.local/bin"
mkdir -p "${bin}"
export PATH="${bin}:${PATH}"

need() {
  local name="$1"
  case "${job}" in
    all) return 0 ;;
    dart | dart-tests | web | docs)
      [[ "${name}" == dart ]]
      ;;
    server)
      [[ "${name}" == dart || "${name}" == deno ]]
      ;;
    security)
      [[ "${name}" == dart || "${name}" == betterleaks || "${name}" == osv ||
        "${name}" == shellcheck || "${name}" == actionlint ||
        "${name}" == zizmor ]]
      ;;
    *)
      echo "Unknown job ${job}" >&2
      exit 1
      ;;
  esac
}

if need betterleaks && [[ ! -x "${bin}/betterleaks" ]]; then
  curl -sSfL -o /tmp/betterleaks.tgz \
    https://github.com/betterleaks/betterleaks/releases/download/v2.0.3/betterleaks_2.0.3_linux_x64.tar.gz
  echo "08300905d9c526a19712779ba05084a734ed9fdcc633da72a8ec4a708a6ba2ac  /tmp/betterleaks.tgz" |
    sha256sum -c
  tar -xzf /tmp/betterleaks.tgz -C /tmp betterleaks
  install -m 755 /tmp/betterleaks "${bin}/betterleaks"
fi

if need osv && [[ ! -x "${bin}/osv-scanner" ]]; then
  curl -sSfL -o /tmp/osv-scanner \
    https://github.com/google/osv-scanner/releases/download/v2.7.1/osv-scanner_linux_amd64
  echo "fb7dab19a8bd9bbe5c3189f09d4b7ee1820c9553a23bac202648a56efd2f6ee8  /tmp/osv-scanner" |
    sha256sum -c
  install -m 755 /tmp/osv-scanner "${bin}/osv-scanner"
fi

if need shellcheck && [[ ! -x "${bin}/shellcheck" ]]; then
  curl -sSfL -o /tmp/shellcheck.tar.xz \
    https://github.com/koalaman/shellcheck/releases/download/v0.12.0/shellcheck-v0.12.0.linux.x86_64.tar.xz
  echo "28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754  /tmp/shellcheck.tar.xz" |
    sha256sum -c
  tar -xf /tmp/shellcheck.tar.xz -C /tmp
  install -m 755 /tmp/shellcheck-v0.12.0/shellcheck "${bin}/shellcheck"
fi

if need actionlint && [[ ! -x "${bin}/actionlint" ]]; then
  curl -sSfL -o /tmp/actionlint.tgz \
    https://github.com/rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_linux_amd64.tar.gz
  echo "8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8  /tmp/actionlint.tgz" |
    sha256sum -c
  tar -xzf /tmp/actionlint.tgz -C /tmp actionlint
  install -m 755 /tmp/actionlint "${bin}/actionlint"
fi

if need zizmor && [[ ! -x "${bin}/zizmor" ]]; then
  curl -sSfL -o /tmp/zizmor.tgz \
    https://github.com/zizmorcore/zizmor/releases/download/v1.33.1/zizmor-x86_64-unknown-linux-gnu.tar.gz
  echo "3e6a301c7a820a2501915f5a9de8c0486da82bdec7965f068477538a98743d43  /tmp/zizmor.tgz" |
    sha256sum -c
  mkdir -p /tmp/zizmor-extract
  tar -xzf /tmp/zizmor.tgz -C /tmp/zizmor-extract
  install -m 755 /tmp/zizmor-extract/zizmor "${bin}/zizmor"
fi
