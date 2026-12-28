# 0019: Client building blocks

- **Status:** Accepted
- **Date:** 2026-12-25
- **Amended:** 2026-12-26 (one size of each image; country flags; `uuid`); 2026-12-28 (flags live in the design system)
- **Decision owner:** Maintainer

## Context

[ADR 0002](0002-feature-first-clean-architecture-bloc.md) left dependency injection, routing and code generation open. Working offline first on Android ([0009](0009-offline-first-and-realtime.md)) also needs a database on the device.

## Decision

### Structure

| Need | Choice | Why |
|---|---|---|
| State | [`flutter_bloc`](https://pub.dev/packages/flutter_bloc) | [`bloc`](https://pub.dev/packages/bloc) is the core without Flutter. `flutter_bloc` includes it and adds the widgets, so only `flutter_bloc` is listed. |
| Dependency injection | One plain Dart function creates the repositories. `RepositoryProvider` and `BlocProvider`, from `flutter_bloc`, hand them to widgets. | No second mechanism. Background syncing has no widgets, so it calls the function directly. |
| Routing | [`go_router`](https://pub.dev/packages/go_router) | Real web addresses, and links that open the right screen on Android |
| States and entities | Dart sealed classes and [`equatable`](https://pub.dev/packages/equatable) | Little generated code |
| JSON | [`json_serializable`](https://pub.dev/packages/json_serializable), in the Data layer only | Avoids hand-written mapping |
| Database on the device | [`drift`](https://pub.dev/packages/drift) (SQLite), Android only | Typed queries, tested migrations, and it tells screens when data changes. The app and background syncing [share one connection](https://drift.simonbinder.eu/isolates/), or screens would miss what the other changed. |
| Text length | [`characters`](https://pub.dev/packages/characters), in the Domain | Counts what people see as one character, such as an emoji, as Flutter's text fields do. The server's limit is looser ([0011](0011-where-server-rules-run.md)). |
| New IDs | [`uuid`](https://pub.dev/packages/uuid), version 4 | Records and changes get their ID on the device ([0020](0020-sync-protocol.md)). Version 4 is random, so an ID doesn't reveal when it was made, as version 7 does. |
| Background syncing | [`workmanager`](https://pub.dev/packages/workmanager), Android only | Sends unsent changes when the app is closed |

### Device and outside services

| Need | Choice | Notes |
|---|---|---|
| Push | [`firebase_messaging`](https://pub.dev/packages/firebase_messaging) and [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) | The second shows the text that the device writes ([0021](0021-push-notifications.md)) |
| Error reports | [`sentry_flutter`](https://pub.dev/packages/sentry_flutter), not plain [`sentry`](https://pub.dev/packages/sentry) | Adds Android's own crashes and [offline storage](https://docs.sentry.io/platforms/dart/guides/flutter/features/), which stays on with its [default of 30](https://docs.sentry.io/platforms/dart/guides/flutter/configuration/options/). Not available on the web. Follows the "never sent" list of [0014](0014-error-monitoring-with-sentry.md). |
| Connectivity | [`connectivity_plus`](https://pub.dev/packages/connectivity_plus) | Only a hint to start syncing. It can't tell whether the internet can be reached, so the result of the request decides. |
| Preferences | [`shared_preferences`](https://pub.dev/packages/shared_preferences), through `SharedPreferencesWithCache` | Language and theme (R-ACC-41), and whether beers show as a list or a grid (R-CAT-51). Never anything that mustn't be lost: its own page warns against that. |
| Barcodes | [`mobile_scanner`](https://pub.dev/packages/mobile_scanner) | Android and web |
| Choosing photos | [`image_picker`](https://pub.dev/packages/image_picker) | Also shrinks a large photo before Hoppd handles it |
| Image size | [`image`](https://pub.dev/packages/image) | Shrinks images to the size in [0012](0012-storage-buckets.md), as WebP, on Android and the web. Depends on the speed test below. |
| Sharing | [`share_plus`](https://pub.dev/packages/share_plus) | The share card and links. A browser that can't share downloads the image instead. |
| Opening links | [`url_launcher`](https://pub.dev/packages/url_launcher) | Websites, email and the update page |

### Interface

| Need | Choice | Notes |
|---|---|---|
| Translations | Flutter's own [`gen_l10n`](https://docs.flutter.dev/ui/internationalization), with [`intl`](https://pub.dev/packages/intl) | They work together: `gen_l10n` holds the texts, `intl` formats dates, numbers and prices |
| Loading placeholders | [`skeletonizer`](https://pub.dev/packages/skeletonizer) | Makes the placeholder from the real layout, so the two can't drift apart |
| Country flags | SVG files in `packages/design_system/assets/flags/country/`, named by country code (`pt.svg`), shown with [`flutter_svg`](https://pub.dev/packages/flutter_svg) | They rarely change, work offline and use no traffic. The flag comes from the code ([Backoffice spec](../requirements/backoffice/README.md)), so the database holds nothing. A package can only bundle its own files. |
| Splash screen | [`flutter_native_splash`](https://pub.dev/packages/flutter_native_splash) | Android and web |
| Animations | Flutter's [own animated widgets](https://docs.flutter.dev/ui/animations) | Enough for what the specs need. Shared ones go in `design_system`. |
| Long lists | Flutter's own lists, with the Bloc asking for more near the end | On Android, lists are live queries on the device |

### Development

| Need | Choice | Notes |
|---|---|---|
| Lint rules | [`very_good_analysis`](https://pub.dev/packages/very_good_analysis) | Strict, because there is no second reviewer. The rules that are off are in [linting](../engineering/linting.md#dart). |

### Rules
- Generated files are committed, and CI fails if they are out of date.
- A new package needs a reason, active maintenance, a licence that fits an open-source project, and iOS support ([0001](0001-flutter-client-web-and-android.md)).
- The app and the Backoffice are two apps in one [pub workspace](https://dart.dev/tools/pub/workspaces). They share the packages `domain`, `data_remote` and `design_system`; `data_local` is only for Android. Each is divided by capability. [Client architecture](../architecture/client.md) shows them.

## Consequences

- Domain code has no Flutter, Supabase or JSON code in it, and CI checks that.
- The code of one feature is spread over several packages. In return, a forbidden import doesn't compile.
- `equatable` needs each class to list its fields. A forgotten one is a bug that tests have to catch.

## To check while building

- How long `image` takes on the reference phone, and whether it freezes the page on the web. If it is too slow, [`flutter_image_compress`](https://pub.dev/packages/flutter_image_compress) is native on Android, but its WebP support on the web depends on the browser.
- How to refuse a photo over 20 MB ([0012](0012-storage-buckets.md)) when `image_picker` returns the version it already shrank.
- Which set of flags to use. Its licence must fit an open-source project.

## Alternatives considered

- **One package per feature,** with three layers in each: keeps a feature together, but means many more packages for one developer to maintain.
- [`get_it`](https://pub.dev/packages/get_it): works without the widget tree, but hides what a class depends on. [`injectable`](https://pub.dev/packages/injectable) only generates its setup.
- [`freezed`](https://pub.dev/packages/freezed): convenient, but adds more generated code to every feature. [`built_value`](https://pub.dev/packages/built_value) needs more code still for each class.
- [`sqflite`](https://pub.dev/packages/sqflite): simpler and without generated code, but Hoppd would have to write its own live updates and migration tests, and queries are unchecked text.
- Plain files or key-value storage on the device: no queries or migrations.
- [`lint`](https://pub.dev/packages/lint): fewer rules, and only one of Dart's three [strict type checks](https://dart.dev/tools/analysis#enabling-additional-type-checks).
- [`mime`](https://pub.dev/packages/mime): not needed, because Hoppd converts every image to WebP itself.
- Country flags in Supabase Storage: they would use traffic and need a connection the first time. Emoji flags need no files, but Windows usually shows them as letters.
- [`shimmer`](https://pub.dev/packages/shimmer): each placeholder has to be drawn by hand and kept like the real screen.
- [`infinite_scroll_pagination`](https://pub.dev/packages/infinite_scroll_pagination): well maintained and works with BLoC, but built around fixed pages, which don't suit lists that change while they are shown.
- [`flutter_animate`](https://pub.dev/packages/flutter_animate): pleasant to use, but last released in November 2024. Reconsider if a design needs animations that are awkward without it.
- [`feedback`](https://pub.dev/packages/feedback): sends an annotated screenshot and text, last released in July 2025. A screenshot can show other people's private data, and [0014](0014-error-monitoring-with-sentry.md) never sends one. Reporting a review is a feature of its own.

## References

- [Flutter app architecture guide](https://docs.flutter.dev/app-architecture)
- [Flutter internationalization](https://docs.flutter.dev/ui/internationalization) and [animations](https://docs.flutter.dev/ui/animations)
- [Sentry for Flutter: features](https://docs.sentry.io/platforms/dart/guides/flutter/features/) and [options](https://docs.sentry.io/platforms/dart/guides/flutter/configuration/options/)
- drift: [isolates](https://drift.simonbinder.eu/isolates/) and [migrations](https://drift.simonbinder.eu/migrations/)
- [Dart pub workspaces](https://dart.dev/tools/pub/workspaces)
- Package pages on [pub.dev](https://pub.dev/), linked above and checked on 2026-12-25 (`flutter_svg` and `uuid` on 2026-12-26)
