# Linting and code analysis

Status: Draft (2026-12-29). `analysis_options.yaml` and `tool/check.sh` are in place. GitHub Actions run the same command on each pull request.

The tools and why they were chosen are in [ADR 0023](../adr/0023-code-analysis.md). When they run is in [CI/CD](../operations/ci-cd.md).

## Running it

- **`tool/check.sh`** runs everything that CI requires before a merge.
- **`tool/check.sh --fix`** first applies the fixes that tools can make by themselves, and then formats the code.
- The editor shows the Dart rules while typing, because it reads the same `analysis_options.yaml`.

## What blocks a merge

| Blocks | Only warns |
|---|---|
| Errors from `dart analyze` or `deno check`: the code is wrong or doesn't compile | Lints and warnings from `dart analyze`, `bloc_lint` and `deno lint` |
| A forbidden import | Formatting |
| Errors from the database linters | Their warnings |
| Secrets, and critical or high vulnerabilities with a fix | Other vulnerabilities |
| Generated files that are out of date, and missing translations | `actionlint`, `zizmor` and ShellCheck |

Failing tests also block. Warnings appear on the pull request, with their total in the summary of the checks. `tool/check.sh` follows the same table.

## Dart

One `analysis_options.yaml` at the root applies to every app and package. It starts from [`very_good_analysis`](https://pub.dev/packages/very_good_analysis), which also turns on Dart's three [strict type checks](https://dart.dev/tools/analysis#enabling-additional-type-checks).

| Difference from `very_good_analysis` | Why |
|---|---|
| `public_member_api_docs` is off | Names should be enough. Comments explain why, not what ([ADR 0019](../adr/0019-client-building-blocks.md)). |
| `lines_longer_than_80_chars` is off | `dart format` already wraps code at 80. What remains are long texts and links, where breaking the line doesn't help. |
| `flutter_style_todos` is off | It requires a name in every `TODO`. A plain `TODO` is enough with one maintainer. |
| Generated files are excluded | Nobody edits them. CI checks instead that they are up to date. |

- `dart analyze` runs with `--no-fatal-warnings`. By default, warnings would fail it.
- [`bloc_lint`](https://bloclibrary.dev/lint/) adds its recommended rules for Blocs and Cubits, such as [no Flutter imports](https://bloclibrary.dev/lint-rules/avoid_flutter_imports/).

### Imports

`tool/check_imports.dart` fails when (NFR-32):
- `domain` imports Flutter, Supabase, drift or JSON code
- a capability imports another's files instead of its public contract
- any file except `dependencies_android.dart` imports `data_local`
- the Domain layer imports any other layer
- the Presentation layer, which includes `design_system`, imports the Data layer, Supabase or drift
- the Data layer imports the Presentation layer, an app or Bloc
- a Bloc imports another Bloc
- a package imports another by its path, or imports files in its `src/`

The full table of what each part may use is in [client architecture](../architecture/client.md#calls-between-components).

## The database

Both linters need local Supabase running with every migration applied. `tool/check.sh` fails if the local database has other migrations than the branch, and never applies them itself.

- **`supabase db lint`** finds mistakes inside database functions, such as a column that doesn't exist.
- **`supabase db advisors`** finds tables without Row Level Security, functions without a fixed `search_path`, foreign keys without an index, and similar.
- By default **both report problems without failing**. Always pass `--fail-on error`.
- Hoppd's own rules are pgTAP tests, not lints: every exposed table has a policy ([ADR 0011](../adr/0011-where-server-rules-run.md)), and every synced table has its column, index and triggers ([ADR 0020](../adr/0020-sync-protocol.md)).

## When a rule is wrong

1. Fix the code if the rule has a point.
2. For one place, ignore it on that line, with the reason beside it. In Dart, the `document_ignores` rule requires the reason.
3. If the same rule is ignored often, turn it off for everything and add it to the table above.

Never ignore a whole folder. The one exception is the secret scan, which leaves out the test folders and Edge Function tests (`tool/betterleaks.toml`), because tests hold made-up passwords. Never put a real secret in a test: nothing would find it. An ignored vulnerability also needs a date to look at it again.

## Changing versions

Tools and `very_good_analysis` have exact versions. A new version is its own pull request, together with the fixes it asks for, so that new findings don't appear in unrelated work.

## References

- [Dart: customizing static analysis](https://dart.dev/tools/analysis) and [`dart format`](https://dart.dev/tools/dart-format)
- [`very_good_analysis`](https://pub.dev/packages/very_good_analysis) and [Bloc linter](https://bloclibrary.dev/lint/)
- [`supabase db lint`](https://supabase.com/docs/reference/cli/supabase-db-lint) and [`supabase db advisors`](https://supabase.com/docs/reference/cli/supabase-db-advisors)
- [ADR 0019](../adr/0019-client-building-blocks.md), [ADR 0023](../adr/0023-code-analysis.md) and [non-functional requirements](../requirements/non-functional.md)
