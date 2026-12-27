# 0017: Release strategy

- **Status:** Accepted
- **Date:** 2026-12-24
- **Amended:** 2026-12-26 (Android Users update from inside the app; checks run before the approval, and both apps are built before anything in production changes); 2026-12-27 (CI creates the version tags; the maintainer starts a release)
- **Decision owner:** Maintainer

## Context

One developer releases a web app, an Android APK and a database that must keep working together. What each release contains isn't planned: it is whatever is finished ([overview](../requirements/overview.md#order-of-work)).

## Decision

- **`main` is always releasable.** Work happens on short branches, merged when CI passes. There are no release branches. How changes are merged is in [0022](0022-branches-and-pull-requests.md).
- **Releases happen when something is ready**, not on a schedule.
- **CI tags versions, and the maintainer releases them.** Each merge that changes Hoppd gets a version and a tag ([0016](0016-versioning-and-changelog.md)), which releases nothing. The maintainer chooses a tag and starts one workflow, which stops at the first failure. It runs all checks, waits for the maintainer to [approve it](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments), and then does the rest in this order:
  1. builds the web app and the signed APK
  2. a backup ([0013](0013-backups.md))
  3. database migrations
  4. Edge Functions
  5. the web app, on Cloudflare Pages
  6. the APK and the changelog, on a GitHub Release
- **Database changes come in two steps.** The first only adds. What is no longer used is removed in a later release, once no supported Android version needs it ([parallel change](https://martinfowler.com/bliki/ParallelChange.html)).
- **Going back:**
  - web: [return to the previous deployment](https://developers.cloudflare.com/pages/configuration/rollbacks/)
  - Android: publish a new patch version, since Android doesn't install an older one over a newer one
  - database: a new migration that corrects the problem; restoring a backup is the last resort
- **The [signing key](https://developer.android.com/studio/publish/app-signing)** is kept in GitHub's secrets, in the maintainer's password manager and in one offline copy.
- **Rollout:** friends first during `0.x`, then an announced public launch at `1.0.0`. Sign-up is technically open from the start; Hoppd just isn't announced.

## Consequences

- The server must also accept unsent changes that were made with an older supported version ([0009](0009-offline-first-and-realtime.md)).
- If the signing key is lost, nobody can update: they would have to uninstall and install again.
- After a failure halfway, the old web and Android apps still work, because the database change only added things.
- There is no beta channel.

## Alternatives considered

- Starting a release from every new tag: most would only wait for an approval that never comes, after running the slow Android tests.
- Deploying every merge: Android Users would be asked to confirm an update far too often.
- Git Flow with release branches: made for teams that maintain several versions.

## References

- [GitHub Actions environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)
- [Cloudflare Pages rollbacks](https://developers.cloudflare.com/pages/configuration/rollbacks/)
- [Android app signing](https://developer.android.com/studio/publish/app-signing)
- [Parallel change](https://martinfowler.com/bliki/ParallelChange.html)
