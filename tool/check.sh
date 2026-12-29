#!/usr/bin/env bash
set -euo pipefail

# Runs every check that a change must pass. Warnings are listed at the end
# and do not fail the command. See docs/engineering/linting.md.
# --job runs one GitHub job's part: dart, dart-tests, server, web, security
# or docs.

root="$(cd "$(dirname "$0")/.." && pwd)"
cd "${root}"

export PATH="${HOME}/.local/bin:${HOME}/.pub-cache/bin:${PATH}"
export BLOC_UPDATE_CHECK=false

fix=0
job="all"
while (( $# > 0 )); do
  case "$1" in
    --fix)
      fix=1
      ;;
    --job)
      job="${2:-}"
      shift
      ;;
    *)
      echo "Usage: tool/check.sh [--fix] [--job dart|dart-tests|server|web|security|docs]" >&2
      exit 1
      ;;
  esac
  shift
done

case "${job}" in
  all | dart | dart-tests | server | web | security | docs) ;;
  *)
    echo "Usage: tool/check.sh [--fix] [--job dart|dart-tests|server|web|security|docs]" >&2
    exit 1
    ;;
esac

failed=()
warned=()

flutter_version="3.47.5"
dart_version="3.13.4"
supabase_version="3.8.0"
betterleaks_version="2.0.3"
osv_scanner_version="2.7.1"
shellcheck_version="0.12.0"
bloc_tools_version="0.1.0-dev.26"
deno_version="2.9.10"
actionlint_version="1.7.12"
zizmor_version="1.33.1"

# The folders with Hoppd's Dart code. The root can also hold clones of other
# repositories, which Git ignores and these checks must not read or change.
dart_folders=(apps packages tool)

fail() {
  failed+=("$1")
}

warn() {
  warned+=("$1")
}

runs() {
  [[ "${job}" == "all" || "${job}" == "$1" ]]
}

require_tool() {
  local name="$1"
  local command_name="$2"
  local required="$3"
  local installed=""

  if ! command -v "${command_name}" >/dev/null; then
    echo "${name} is missing. Install version ${required}." >&2
    fail "${name} is missing (need ${required})"
    return 1
  fi

  installed="$("${@:4}")"
  if [[ "${installed}" != "${required}" ]]; then
    echo "${name} ${required} is required, found ${installed}." >&2
    warn "${name} has another version (need ${required}, found ${installed})"
  fi
}

installed_flutter() {
  flutter --version | awk 'NR==1 { print $2 }'
}

installed_dart() {
  dart --version 2>&1 | awk '{ print $4 }'
}

installed_supabase() {
  supabase --version
}

installed_betterleaks() {
  betterleaks version
}

installed_osv() {
  osv-scanner --version | awk '/^osv-scanner version:/ { print $3 }'
}

installed_shellcheck() {
  shellcheck --version | awk '/^version:/ { print $2 }'
}

installed_bloc() {
  bloc --version | awk 'NR==1 { print $1 }'
}

installed_deno() {
  deno --version | awk 'NR==1 { print $2 }'
}

installed_actionlint() {
  actionlint -version | awk 'NR==1 { print $1 }'
}

installed_zizmor() {
  zizmor --version | awk '{ print $2 }'
}

echo "Checking tools"
if runs dart || runs dart-tests || runs server || runs web; then
  require_tool "Flutter" flutter "${flutter_version}" installed_flutter || true
fi
if runs dart || runs dart-tests || runs server || runs web || runs security ||
  runs docs; then
  require_tool "Dart" dart "${dart_version}" installed_dart || true
fi
if runs dart; then
  require_tool "bloc_tools" bloc "${bloc_tools_version}" installed_bloc || true
fi
if runs server; then
  require_tool "Supabase CLI" supabase "${supabase_version}" installed_supabase || true
  require_tool "Deno" deno "${deno_version}" installed_deno || true
fi
if runs security; then
  require_tool "Betterleaks" betterleaks "${betterleaks_version}" installed_betterleaks || true
  require_tool "OSV-Scanner" osv-scanner "${osv_scanner_version}" installed_osv || true
  require_tool "ShellCheck" shellcheck "${shellcheck_version}" installed_shellcheck || true
  require_tool "actionlint" actionlint "${actionlint_version}" installed_actionlint || true
  require_tool "zizmor" zizmor "${zizmor_version}" installed_zizmor || true
fi

if (( ${#failed[@]} > 0 )); then
  echo
  echo "Summary"
  echo "Failed:"
  printf '  %s\n' "${failed[@]}"
  echo "Warned:"
  echo "  none"
  exit 1
fi

if (( fix == 1 )) && runs dart; then
  echo "Formatting and applying fixes"
  for folder in "${dart_folders[@]}"; do
    dart fix --apply "${folder}"
  done
  # Last, because the fixes don't format what they change.
  dart format "${dart_folders[@]}"
fi

if runs dart; then
  echo "Formatting"
  if ! dart format --set-exit-if-changed --output=none "${dart_folders[@]}"; then
    warn "Formatting"
  fi

  echo "Dart analyzer"
  analyze_status=0
  analyze_output="$(dart analyze --no-fatal-warnings "${dart_folders[@]}" 2>&1)" || analyze_status=$?
  echo "${analyze_output}"
  if (( analyze_status != 0 )); then
    fail "Dart analyzer"
  elif [[ "${analyze_output}" == *"warning -"* || "${analyze_output}" == *"info -"* ]]; then
    warn "Dart analyzer lints"
  fi

  echo "Bloc linter"
  if ! bloc lint "${dart_folders[@]}"; then
    warn "Bloc linter"
  fi

  echo "Imports"
  if ! dart tool/check_imports.dart; then
    fail "Forbidden import"
  fi

  echo "Generated files"
  generating=()
  while IFS= read -r -d '' pubspec; do
    if grep -qE '^ +build_runner:' "${pubspec}"; then
      generating+=("$(dirname "${pubspec}")")
    fi
  done < <(git ls-files -z -co --exclude-standard -- 'apps/*pubspec.yaml' 'packages/*pubspec.yaml')
  if (( ${#generating[@]} > 0 )); then
    generated=1
    # From the root, build_runner builds only the root package.
    for package_dir in "${generating[@]}"; do
      echo "  ${package_dir}"
      if ! (
        cd "${package_dir}"
        dart run build_runner build --delete-conflicting-outputs
      ); then
        fail "Generating files in ${package_dir}"
        generated=0
      fi
    done
    if (( generated == 1 )); then
      if ! git diff --exit-code -- '*.g.dart' '*.freezed.dart'; then
        fail "Generated files are out of date"
      fi
      # git diff leaves out files that were never added.
      untracked_generated="$(git ls-files --others --exclude-standard -- '*.g.dart' '*.freezed.dart')"
      if [[ -n "${untracked_generated}" ]]; then
        echo "${untracked_generated}"
        fail "Generated files are not in Git"
      fi
    fi
  else
    echo "No generated Dart files to check"
  fi

  echo "Translations"
  if ! dart tool/check_translations.dart; then
    fail "Missing translations"
  fi
fi

coverage_dir="${root}/coverage"
if runs dart-tests || runs security || runs server; then
  rm -rf "${coverage_dir}"
  mkdir -p "${coverage_dir}"
fi

if runs dart-tests; then
  echo "Tests"
  golden_args=()
  if [[ "${GITHUB_ACTIONS:-}" != "true" ]]; then
    golden_args=(--exclude-tags golden)
  fi

  run_dart_tests() {
    local package_dir="$1"
    local name="$2"
    echo "  ${name}"
    if ! (
      cd "${package_dir}"
      dart test --coverage="${coverage_dir}/${name}-json"
    ); then
      fail "Tests in ${name}"
      return
    fi
    if ! dart run coverage:format_coverage \
      --packages="${root}/.dart_tool/package_config.json" \
      --report-on="${package_dir}/lib" \
      --lcov \
      --in="${coverage_dir}/${name}-json" \
      --out="${coverage_dir}/${name}.info" \
      --check-ignore; then
      fail "Coverage of ${name}"
      return
    fi
    if [[ -f "${coverage_dir}/${name}.info" ]]; then
      sed -i "s|^SF:${package_dir}/|SF:${package_dir#"${root}/"}/|" \
        "${coverage_dir}/${name}.info"
    fi
  }

  run_flutter_tests() {
    local package_dir="$1"
    local name="$2"
    local prefix="${package_dir#"${root}/"}"
    echo "  ${name}"
    local extra=()
    if [[ "${name}" == "design_system" ]]; then
      extra=("${golden_args[@]}")
    fi
    if [[ "${name}" == "data_remote" ]]; then
      extra=(--exclude-tags supabase)
    fi
    if ! (
      cd "${package_dir}"
      flutter test --coverage --coverage-path="${coverage_dir}/${name}.info" "${extra[@]}"
    ); then
      fail "Tests in ${name}"
      return
    fi
    if [[ -f "${coverage_dir}/${name}.info" ]]; then
      sed -i "s|^SF:lib/|SF:${prefix}/lib/|" "${coverage_dir}/${name}.info"
    fi
  }

  run_dart_tests "${root}/packages/domain" domain
  run_flutter_tests "${root}/packages/data/remote" data_remote
  run_dart_tests "${root}/packages/test_support" test_support
  run_dart_tests "${root}/tool" tool
  run_flutter_tests "${root}/packages/design_system" design_system
  run_flutter_tests "${root}/packages/data/local" data_local
  run_flutter_tests "${root}/apps/hoppd" hoppd
  run_flutter_tests "${root}/apps/backoffice" backoffice

  echo "Coverage"
  lcov_files=()
  for info in "${coverage_dir}"/*.info; do
    if [[ -f "${info}" ]]; then
      lcov_files+=("${info}")
    fi
  done
  if ! coverage_output="$(dart tool/check_coverage.dart "${lcov_files[@]}")"; then
    fail "Coverage could not be read"
  fi
  echo "${coverage_output}"
  if [[ "${coverage_output}" == *"warning:"* ]]; then
    warn "Coverage"
  fi

  echo "Rule tests"
  if ! rule_output="$(dart tool/check_rule_tests.dart)"; then
    fail "Rule tests could not be read"
  fi
  echo "${rule_output}"
  if [[ "${rule_output}" == *"Rules without a test:"* ]]; then
    warn "Rules without a test"
  fi
fi

if runs server; then
  echo "Database"
  mkdir -p "${coverage_dir}"
  if ! supabase status >/dev/null 2>&1; then
    echo "Local Supabase is not running. Start it with supabase start." >&2
    fail "Database checks need local Supabase"
  else
    if [[ "${GITHUB_ACTIONS:-}" == "true" ]]; then
      echo "Migrations on an empty database"
      if ! supabase db reset --no-seed; then
        fail "Migrations on an empty database"
      fi
      echo "Migrations on seed data"
      if ! supabase db reset; then
        fail "Migrations on seed data"
      fi
    fi
    if ! supabase migration list --output-format json >"${coverage_dir}/migrations.json"; then
      fail "Migrations could not be listed"
    elif ! dart tool/check_migrations.dart "${coverage_dir}/migrations.json"; then
      # The checks below would run on another schema than the one in this change.
      fail "Local database doesn't have this branch's migrations"
    else
      if ! supabase test db; then
        fail "Database tests"
      fi
      if ! supabase db lint --schema public --fail-on error; then
        fail "Database linter errors"
      elif ! supabase db lint --schema public --fail-on warning >/dev/null; then
        warn "Database linter warnings"
      fi
      if ! supabase db advisors --fail-on error; then
        fail "Database advisor errors"
      elif ! supabase db advisors --fail-on warn >/dev/null; then
        warn "Database advisor warnings"
      fi
      echo "Dart tests that need Supabase"
      # R-ACC-10: local Auth applies the sign-in limit only after this.
      if ! "${root}/tool/enable_local_auth_limits.sh"; then
        fail "Local Auth sign-in limit"
      elif ! (
        cd "${root}/packages/data/remote"
        # Sign-out needs a successful Admin sign-in. The limit test spends
        # this address's quota, so every other Supabase test runs before it.
        flutter test test/accounts/sign_out_without_connection_test.dart &&
        while IFS= read -r file; do
          case "${file}" in
            test/accounts/sign_out_without_connection_test.dart | test/accounts/sign_in_limit_test.dart) continue ;;
          esac
          flutter test "${file}" || exit 1
        done < <(grep -rl "@Tags(\\['supabase'\\])" test | sort) &&
        flutter test test/accounts/sign_in_limit_test.dart
      ); then
        fail "Dart tests that need Supabase"
      fi
      # The limit test spends this address's sign-in quota. Restarting Auth
      # clears that count, so the next local sign-in is not refused.
      docker restart "supabase_auth_$(awk -F'"' '/^project_id/ { print $2; exit }' "${root}/supabase/config.toml")" >/dev/null || true
    fi
  fi

  echo "Edge Functions"
  functions_failed=0
  functions_warned=0
  (
    cd supabase/functions
    deno fmt --check
  ) || functions_warned=1
  (
    cd supabase/functions
    deno lint
  ) || functions_warned=1
  (
    cd supabase/functions
    deno check sign_up/index.ts
    deno test --allow-env --allow-net sign_up/index.test.ts
  ) || functions_failed=1
  if (( functions_failed == 1 )); then
    fail "Edge Functions"
  elif (( functions_warned == 1 )); then
    warn "Edge Functions"
  fi
fi

if runs web; then
  echo "Web"
  prepare_env() {
    local example="$1"
    local dest="$2"
    if [[ ! -f "${dest}" ]]; then
      cp "${example}" "${dest}"
    fi
    if grep -q '^SUPABASE_PUBLISHABLE_KEY=$' "${dest}"; then
      sed -i 's/^SUPABASE_PUBLISHABLE_KEY=$/SUPABASE_PUBLISHABLE_KEY=local-build/' "${dest}"
    fi
  }
  prepare_env apps/hoppd/.env.example apps/hoppd/.env
  prepare_env apps/backoffice/.env.example apps/backoffice/.env
  if ! (
    cd apps/hoppd
    flutter build web --release -t lib/main_web.dart --dart-define-from-file=.env
  ); then
    fail "Web build of the app"
  fi
  if ! (
    cd apps/backoffice
    flutter build web --release --dart-define-from-file=.env
  ); then
    fail "Web build of the Backoffice"
  fi
fi

if runs security; then
  echo "Secrets"
  if ! tool/scan_secrets.sh; then
    fail "Secrets"
  fi

  echo "Vulnerable packages"
  mkdir -p "${coverage_dir}"
  osv_json="${coverage_dir}/osv.json"
  osv_status=0
  osv-scanner scan source -L pubspec.lock --format json >"${osv_json}" || osv_status=$?
  if (( osv_status > 1 )); then
    fail "OSV-Scanner failed"
  else
    vuln_status=0
    vuln_output="$(dart tool/check_vulnerabilities.dart "${osv_json}" 2>&1)" || vuln_status=$?
    echo "${vuln_output}"
    if (( vuln_status == 1 )); then
      fail "Critical or high vulnerabilities with a fix"
    elif (( vuln_status != 0 )); then
      fail "Vulnerabilities could not be read"
    fi
    if [[ "${vuln_output}" == *"warning:"* ]]; then
      warn "Other vulnerabilities"
    fi
  fi

  echo "Shell scripts"
  shell_status=0
  while IFS= read -r -d '' script; do
    shellcheck --severity=warning "${script}" || shell_status=$?
  done < <(git ls-files -z -- '*.sh')
  if (( shell_status != 0 )); then
    warn "ShellCheck"
  fi

  echo "Workflows"
  if [[ -d .github/workflows ]]; then
    if ! actionlint; then
      warn "actionlint"
    fi
    if ! zizmor --offline .github/workflows; then
      warn "zizmor"
    fi
  fi
fi

if runs docs; then
  echo "Links"
  if ! dart tool/check_links.dart; then
    fail "Broken link"
  fi

  echo "Changelogs"
  if ! dart tool/check_changelogs.dart; then
    fail "Changelogs"
  fi
fi

echo
echo "Summary"
if (( ${#failed[@]} == 0 )); then
  echo "Failed:"
  echo "  none"
else
  echo "Failed:"
  printf '  %s\n' "${failed[@]}"
fi
if (( ${#warned[@]} == 0 )); then
  echo "Warned:"
  echo "  none"
else
  echo "Warned:"
  printf '  %s\n' "${warned[@]}"
fi

if (( ${#failed[@]} > 0 )); then
  exit 1
fi
