# Project structure

Status: Draft (2026-12-27). The workspace, both apps, the packages and the local Supabase project exist. Most files listed below are still to be written.

Where every kind of file goes. Why it is divided this way is in [client architecture](client.md) and [ADR 0019](../adr/0019-client-building-blocks.md). File names are examples, except those a tool requires.

Names in angle brackets stand for something repeated:
- **`<capability>`** is one of `accounts`, `catalog`, `ratings`, `collections`, `social`, `shelves`, `backoffice` or `ai`, as in the [requirements](../requirements/overview.md). A package has only the folders it needs.
- **`<name>`** is one screen, entity or action.

## The repository

```
Hoppd/
├── apps/
│   ├── hoppd/                      the app, for Android and web
│   └── backoffice/                 the Backoffice, on localhost only
├── packages/
│   ├── domain/                     rules, in plain Dart
│   ├── data/
│   │   ├── local/                  package data_local: database on the device and syncing, Android only
│   │   └── remote/                 package data_remote: Supabase
│   ├── design_system/              theme and shared widgets
│   └── test_support/               fakes and shared tests, never in a release
├── supabase/                       the server
├── tool/                           scripts for development
├── docs/
├── .github/
│   ├── dependabot.yml              package updates
│   ├── ISSUE_TEMPLATE/             one for each type of issue
│   ├── pull_request_template.md    one for every pull request
│   └── workflows/
├── .run/                           Android Studio launches for both apps
├── .scratch/                       specs in progress and working files
├── pubspec.yaml                    the workspace: lists the apps and packages
├── pubspec.lock                    one for the whole workspace
├── analysis_options.yaml           lint rules for everything, from very_good_analysis
├── .gitignore
├── AGENTS.md
├── CHANGELOG.md                    for Users, in English
├── CHANGELOG.pt.md                 the same in pt-PT
├── GLOSSARY.md
├── LICENSE
└── README.md
```

## The app

```
apps/hoppd/
├── lib/
│   ├── main_android.dart           starts the app with dependencies_android.dart
│   ├── main_web.dart
│   ├── app/
│   │   ├── app.dart                MaterialApp, theme and language
│   │   ├── router.dart             every route
│   │   ├── dependencies.dart       the repositories the app needs
│   │   ├── dependencies_android.dart   creates them; the only file that imports data_local; also used by background syncing
│   │   ├── dependencies_web.dart
│   │   ├── config.dart             settings given at build time
│   │   ├── error_reporting.dart    Sentry, and what is removed before sending
│   │   └── failure_messages.dart   failures as text in the app's language
│   ├── device/                     adapters for the device
│   │   ├── background_sync.dart    Android only
│   │   ├── connectivity.dart
│   │   ├── preferences.dart        language and theme
│   │   ├── push.dart
│   │   ├── scanner.dart
│   │   └── sharing.dart
│   ├── presentation/
│   │   └── <capability>/
│   │       ├── <name>_screen.dart
│   │       ├── <name>_bloc.dart    or <name>_cubit.dart
│   │       ├── <name>_state.dart
│   │       ├── <name>_event.dart   only with a Bloc
│   │       └── widgets/            used only by this capability
│   └── l10n/
│       ├── app_en.arb
│       ├── app_pt.arb              pt-PT
│       └── generated/
├── test/presentation/<capability>/ Bloc and widget tests
├── integration_test/               main flows on a device and in Chrome
├── assets/                         images and fonts
├── android/
│   └── app/
│       ├── build.gradle.kts        separate app IDs for local and production
│       └── src/main/
│           ├── AndroidManifest.xml
│           └── res/xml/            backup exclusions and HTTPS only
├── web/
│   ├── index.html
│   ├── manifest.json
│   ├── _headers                    security headers, for Cloudflare Pages
│   ├── firebase-messaging-sw.js    push while the app isn't open
│   └── .well-known/assetlinks.json opens Hoppd's links in the Android app
├── .env.example                    names of the settings; copied to .env, which Git ignores
├── flutter_native_splash.yaml
├── l10n.yaml
└── pubspec.yaml
```

## The Backoffice

```
apps/backoffice/
├── lib/
│   ├── main.dart
│   ├── app/                        router, dependencies, settings, error reporting
│   └── presentation/<capability>/  as in the app
├── test/presentation/<capability>/
├── web/index.html
├── .env.example                    copied to .env and .env.production
└── pubspec.yaml
```

It is in English only, so it has no `l10n/`.

## Packages

```
packages/domain/
├── lib/
│   ├── <capability>.dart           public contract: exports what others may use
│   ├── core.dart
│   └── src/
│       ├── core/
│       │   ├── result.dart         a value or a failure
│       │   └── failure.dart        the closed list of failures
│       └── <capability>/
│           ├── <name>.dart             entity and its rules
│           ├── <name>_repository.dart  port
│           └── <action>.dart           use case
├── test/<capability>/
└── pubspec.yaml                    no Flutter, Supabase or JSON

packages/data/remote/               package data_remote
├── lib/
│   ├── data_remote.dart
│   └── src/
│       ├── api/
│       │   ├── api_client.dart         calls, timeouts and change IDs
│       │   └── failure_mapping.dart    server codes to failures
│       ├── realtime/realtime_signals.dart
│       └── <capability>/
│           ├── remote_<name>_repository.dart   adapter
│           ├── <name>_dto.dart                 JSON
│           └── <name>_dto.g.dart               generated
├── test/<capability>/
└── pubspec.yaml

packages/data/local/                package data_local
├── lib/
│   ├── data_local.dart
│   └── src/
│       ├── database/
│       │   ├── hoppd_database.dart
│       │   ├── hoppd_database.g.dart           generated
│       │   ├── migrations.dart
│       │   └── tables/<capability>_tables.dart
│       ├── sync/
│       │   ├── sync_engine.dart
│       │   ├── unsent_changes.dart
│       │   └── image_cache.dart
│       └── <capability>/
│           └── local_<name>_repository.dart   adapter
├── drift_schemas/                  each version of the database, to test upgrades
├── test/                           <capability>/, sync/ and migrations/
└── pubspec.yaml

packages/design_system/
├── lib/
│   ├── design_system.dart
│   └── src/
│       ├── theme/                  colours, typography and spacing
│       └── widgets/                shared buttons, lists, empty and error states
├── assets/
│   ├── flags/country/              SVG flags, with LICENSE.md
│   └── placeholder_beer.webp       bottle for a beer without a photo
├── fonts/
├── test/
└── pubspec.yaml

packages/test_support/
├── lib/
│   ├── fakes/                      fake repositories and outside services
│   └── contracts/<capability>/     tests that both adapters of a port must pass
└── pubspec.yaml
```

Rules such as Catalog search exist on both the device and the server ([ADR 0009](../adr/0009-offline-first-and-realtime.md)). The tests in `contracts/` run against both adapters.

## The server

```
supabase/
├── config.toml                     settings, for local and production
├── migrations/
│   └── <timestamp>_<name>.sql      tables, security rules, database functions, triggers, buckets and jobs
├── seed.sql                        invented data for local use
├── tests/
│   └── <capability>/<name>.test.sql    pgTAP
└── functions/                      Edge Functions
    ├── .env.example                names of their variables; copied to .env
    ├── _shared/                    checking the caller, error codes, Sentry
    ├── sign_up/                    with the Turnstile check
    ├── delete_account/             by the User or an Admin
    ├── send_push/
    ├── splitwise/
    ├── look_up_barcode/            Open Food Facts
    ├── ai_suggest/
    ├── delete_files/               images no longer used
    └── health/                     called by the uptime monitor
```

Each function has an `index.ts` and an `index.test.ts`. What each one does is in [backend](backend.md#edge-functions).

## Automation

```
.github/workflows/
├── checks.yml                      every pull request and release: lints, tests, scans
├── version_label.yml               every pull request: has one version label
├── version.yml                     after a merge: raises the version and tags it
├── release.yml                     started by hand for a version tag: checks, builds, backup, database, functions, web and APK
└── backup.yml                      every day

tool/
├── check.sh                        the same checks, on the maintainer's computer
├── ci_setup.sh                     pinned tools a GitHub job installs
├── betterleaks.toml                what the secret scan leaves out
├── bump_version.dart               the next version, in the apps and both changelogs
├── backup.sh                       makes a backup, daily and in a release
├── check_imports.dart              layers and public contracts (NFR-32)
├── check_migrations.dart           the local database has the branch's migrations
├── check_rule_tests.dart           rules without a test (NFR-33)
├── check_links.dart                links between files in the repository
├── check_changelogs.dart           both changelogs have the same versions and entries
├── check_translations.dart         English and pt-PT have the same keys (NFR-28)
├── check_coverage.dart             line coverage against NFR-39 and NFR-40
├── check_vulnerabilities.dart      OSV-Scanner results against NFR-04
├── contrast.py                     contrast of the colours in tokens.css (NFR-25)
├── fill_database.dart              fills local Supabase to the size in NFR-10
├── icon.py                         draws the app icon into assets/icon/
├── restore.sh                      restores a backup
├── scan_secrets.sh                 secrets in the files to publish and in Git history
├── tokens.css                      the colours that both Python scripts read
└── migrate_old_app/                moves accounts and ratings from the existing app
```

What each workflow does is in [CI/CD](../operations/ci-cd.md).

## Documentation

`docs/` is described in [ADR 0008](../adr/0008-documentation-strategy.md#structure).

## Example: where rating a beer lives

| Part | File |
|---|---|
| Screen | `apps/hoppd/lib/presentation/ratings/rate_beer_screen.dart` |
| Bloc | `apps/hoppd/lib/presentation/ratings/rate_beer_bloc.dart` |
| Entity | `packages/domain/lib/src/ratings/rating.dart` |
| Use case | `packages/domain/lib/src/ratings/rate_beer.dart` |
| Port | `packages/domain/lib/src/ratings/rating_repository.dart` |
| Adapter on Android | `packages/data/local/lib/src/ratings/local_rating_repository.dart` |
| Adapter on the web | `packages/data/remote/lib/src/ratings/remote_rating_repository.dart` |
| Rules on the server | a database function in `supabase/migrations/` |
| Server tests | `supabase/tests/ratings/rate_beer.test.sql` |

## Conventions

- This covers files and folders. Names inside the code are in [conventions](../engineering/conventions.md).
- Files and folders are in `snake_case`, as [Dart recommends](https://dart.dev/effective-dart/style). A file is named after the main class in it.
- A folder has the same name as its package, except `data/local` and `data/remote`. Their packages are `data_local` and `data_remote`, so that imports say what is local or remote.
- Everything in a package's `lib/src/` is [private to it](https://dart.dev/tools/pub/package-layout). Others import only the files directly in `lib/`.
- A test sits in the same place under `test/` as its file under `lib/`.
- Generated files are committed ([ADR 0019](../adr/0019-client-building-blocks.md)).

## References

- [Dart package layout](https://dart.dev/tools/pub/package-layout) and [pub workspaces](https://dart.dev/tools/pub/workspaces)
- [Effective Dart: style](https://dart.dev/effective-dart/style)
- [Supabase local development](https://supabase.com/docs/guides/local-development) and [Edge Functions](https://supabase.com/docs/guides/functions)
- [drift: migrations](https://drift.simonbinder.eu/migrations/)
- ADRs [0010](../adr/0010-local-and-production-environments.md), [0011](../adr/0011-where-server-rules-run.md), [0013](../adr/0013-backups.md) and [0017](../adr/0017-release-strategy.md)
