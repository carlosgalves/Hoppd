# 0023: Code analysis with tools in CI only

- **Status:** Accepted
- **Date:** 2026-12-26
- **Amended:** 2026-12-27 (Betterleaks replaces Gitleaks); 2026-12-29 (Dependabot updates this pub workspace)
- **Decision owner:** Maintainer

## Context

[ADR 0019](0019-client-building-blocks.md) chose `very_good_analysis` for Dart. Hoppd also has SQL, TypeScript, JavaScript, shell scripts and workflows, and the [non-functional requirements](../requirements/non-functional.md) ask for scans of secrets (NFR-02), vulnerable packages (NFR-04) and imports (NFR-32).

## Decision

**No outside code-analysis service.** Every tool runs with the same command on the maintainer's computer and in CI:

| What | Tool |
|---|---|
| Dart | [`dart analyze`](https://dart.dev/tools/analysis) with `very_good_analysis`, and [`dart format`](https://dart.dev/tools/dart-format) |
| Blocs and Cubits | [`bloc_lint`](https://pub.dev/packages/bloc_lint), recommended rules |
| Layers and public contracts | Hoppd's own `tool/check_imports.dart` |
| Edge Functions and the service worker | [`deno lint`](https://docs.deno.com/runtime/reference/cli/lint/) and [`deno fmt`](https://docs.deno.com/runtime/reference/cli/fmt/); `deno check` for the Edge Functions' types |
| Database functions | [`supabase db lint`](https://supabase.com/docs/reference/cli/supabase-db-lint) |
| Database security and speed | [`supabase db advisors`](https://supabase.com/docs/reference/cli/supabase-db-advisors), the rules behind the dashboard's advisors |
| Workflows | [`actionlint`](https://github.com/rhysd/actionlint) for mistakes and [`zizmor`](https://docs.zizmor.sh/) for security |
| Shell scripts | [ShellCheck](https://www.shellcheck.net/) |
| Secrets | [Betterleaks](https://github.com/betterleaks/betterleaks), on the history and on the built apps |
| Vulnerable packages | [OSV-Scanner](https://github.com/google/osv-scanner), which reads `pubspec.lock` |

**Style findings warn, and real problems block.** A lint warning is shown on the pull request, but it can still be merged. These block it:
- code that doesn't compile, and errors from the database linters, such as a table without Row Level Security
- a forbidden import (NFR-32)
- a secret (NFR-02)
- a critical or high vulnerability that has a fix (NFR-04)

The details are in [linting](../engineering/linting.md).

**[OWASP](https://owasp.org/) is used as a checklist, not as a tool.** The design is compared once with [ASVS](https://owasp.org/www-project-application-security-verification-standard/) level 1 for the web app and server, and [MASVS](https://mas.owasp.org/MASVS/) for the Android app. What isn't met is in [security](../architecture/security.md#owasp-check).

**[Dependabot](https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference) proposes updates** of Dart packages and GitHub Actions once a month, in one pull request for each, and security fixes at once. Those of packages get the label `patch`, and those of Actions `internal` ([0016](0016-versioning-and-changelog.md)). Nothing merges by itself. One `pub` entry at the repository root updates this [pub workspace](https://dart.dev/tools/pub/workspaces), which has one `pubspec.lock`.

## Assumptions to confirm

- GitHub's own secret scanning and [push protection](https://docs.github.com/en/code-security/concepts/secret-security/push-protection) are also on. They stop a secret before it is public; Betterleaks finds it only afterwards.

## Consequences

- One strict rule set replaces some of what a second reviewer would notice, but not mistakes in the design.
- Warnings can pile up, since nothing forces anyone to fix them. The checks show how many there are.
- Nothing reports duplicated or overly complex code. That is left to review.
- A new release of a tool can bring new findings, so versions are pinned and updated on purpose.
- A vulnerability published today can fail a check on code that didn't change.

## To check while building

- `bloc_lint` runs through [`bloc_tools`](https://pub.dev/packages/bloc_tools), which had only development versions on 2026-12-26. If it is unreliable, `check_imports.dart` can cover the most important rule, no Flutter in a Bloc.
- NFR-04 allows a vulnerability that has no fix yet or is below high. Check whether OSV-Scanner can be set to do the same, or whether a script must read its results.

## Alternatives considered

- [SonarQube Cloud](https://docs.sonarsource.com/sonarqube-cloud/analyzing-source-code/languages/dart): supports Dart, has a plan for open-source projects, and reports duplication and complexity. Rejected because it overlaps with the strict lints and is one more outside service.
- [CodeQL](https://codeql.github.com/docs/codeql-overview/supported-languages-and-frameworks/): doesn't support Dart. It could read only the Edge Functions.
- [`import_lint`](https://pub.dev/packages/import_lint) instead of `check_imports.dart`: would show mistakes in the editor. Reconsider if Hoppd's own script becomes hard to maintain.
- Blocking on every lint warning: keeps the code cleaner, but holds up a change over matters of style.
- [ZAP](https://www.zaproxy.org/), OWASP's scanner of running websites: not for now. The main risk is one User reading another's data, which the database tests check directly (NFR-01).
- [Squawk](https://squawkhq.com/) for migrations: mostly warns about locking large, busy tables, which Hoppd won't have.
- [Gitleaks](https://github.com/gitleaks/gitleaks) for secrets: it now gets only security fixes, and its author moved to Betterleaks.

## References

- The tools' pages, linked above and checked on 2026-12-26. Betterleaks was checked on 2026-12-27.
- [Dependabot options](https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference) and [Dart pub workspaces](https://dart.dev/tools/pub/workspaces)
- [Bloc linter](https://bloclibrary.dev/lint/)
- [Supabase: testing and linting](https://supabase.com/docs/guides/local-development/cli/testing-and-linting)
- [OSV-Scanner: supported files](https://google.github.io/osv-scanner/supported-languages-and-lockfiles/)
