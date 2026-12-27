# 0018: No feature-flag service

- **Status:** Accepted
- **Date:** 2026-12-24
- **Amended:** 2026-12-26 (Android Users update from inside the app)
- **Decision owner:** Maintainer

## Context

Feature flags hide unfinished work, release to some people first, or turn off something that is failing. Hoppd has few Users, no analytics to compare groups with, and one developer.

## Decision

- **No feature-flag service and no gradual rollouts.**
- **Unfinished work** is merged without a way to reach it, or behind a build-time constant that is on only locally. The constant is deleted in the release that ships the feature.
- **Two switches on the server** can turn off what depends on others: **Send to Splitwise**, and the **Open Food Facts** barcode lookup. The maintainer changes them in Supabase, without a release.
- Switches are read when the app starts. If they can't be read, the last known values apply. The server checks them too, so an old app can't get around one.
- When one is off, the app says that the feature is temporarily unavailable, and everything else works.

## Consequences

- If Splitwise withdraws access ([0005](0005-shelves-track-beer-splitwise-handles-money.md)), installed apps stop offering it without an update.
- The switches share a table with the minimum version ([0016](0016-versioning-and-changelog.md)).
- AI needs no switch: it is used only in the Backoffice, and removing its key turns it off.

## Alternatives considered

- Firebase Remote Config or a similar service: another outside service for two switches.
- No switches: a broken integration would need an app update, which Android Users can postpone.

## References

- [Splitwise API terms](https://dev.splitwise.com/)
- [Open Food Facts data](https://world.openfoodfacts.org/data)
