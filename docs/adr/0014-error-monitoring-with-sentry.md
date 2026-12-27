# 0014: Error monitoring with Sentry

- **Status:** Accepted
- **Date:** 2026-12-24
- **Decision owner:** Maintainer

## Context

The maintainer needs to know when Hoppd breaks on someone else's device. Supabase's free plan keeps logs for [one day](https://supabase.com/docs/guides/telemetry/logs). Usage analytics are out of scope (OUT-10 in the [vision](../requirements/vision-and-scope.md)).

## Decision

- The app, the Backoffice and the Edge Functions send **unexpected errors** to [Sentry](https://sentry.io/pricing/)'s free plan. Expected ones, such as no connection or a wrong password, aren't sent ([0015](0015-error-handling.md)).
- The Sentry organisation uses the **EU region**. It is chosen when the account is created and [can't be changed later](https://docs.sentry.io/organization/data-storage-location/).
- **Sent:** the error and where in the code it happened, the app version, the type of device, system and browser, the screen's route pattern, and a random reference.
- **Never sent:** usernames, user IDs, email addresses, IP addresses, anything typed, request contents, tokens, links with IDs in them, screenshots and session recordings. The app removes them before sending, and Sentry's own scrubbing is on as a second barrier.
- Performance tracing and session replay are off.
- **Alerts** go to the maintainer by email: a new kind of error, a failed backup ([0013](0013-backups.md)), and Hoppd being unreachable.
- The free plan includes one uptime monitor and one cron monitor. The uptime one calls a small public function that reads from the database, so it covers Supabase too. With 10 to 20 Users, those regular reads should also help keep the project from being [paused for low activity](https://supabase.com/docs/guides/platform/free-project-pausing), though Supabase doesn't say how much is enough.
- Server logs follow the same "never sent" list.

## Consequences

- The privacy policy must name Sentry and say what it receives.
- Without user IDs, the maintainer can't see whose error it was. The error screen shows the reference, which the person can pass on.
- If the free allowance runs out, errors are lost until it renews. Hoppd itself isn't affected.
- Local builds send nothing.

## Alternatives considered

- An error table in Supabase: no alert when Supabase itself is down, and grouping has to be built.
- Supabase logs only: crashes on devices never appear there.
- [Firebase Crashlytics](https://firebase.google.com/docs/crashlytics): not compared in detail. Sentry covers the app, the Edge Functions, uptime and the backup job in one place.

## References

- [Sentry pricing](https://sentry.io/pricing/), [data location](https://docs.sentry.io/organization/data-storage-location/) and [removing sensitive data in Flutter](https://docs.sentry.io/platforms/dart/guides/flutter/data-management/sensitive-data/)
- [Supabase logs](https://supabase.com/docs/guides/telemetry/logs)
