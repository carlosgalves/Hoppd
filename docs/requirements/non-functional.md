# Non-functional requirements (`NFR`)

Status: Accepted on 2026-12-24 · Amended on 2026-12-26 (accessibility isn't tested; NFR-39 and NFR-40 add code coverage)

How well Hoppd must work, across all capabilities. What it does is in the [capability specs](./), and how it is built is in the [ADRs](../adr/). Terms follow the [glossary](../../GLOSSARY.md).

## How to read this

The [vision](vision-and-scope.md#32-project-priorities) lets polish wait, but never security, privacy or data integrity. So each requirement is one of two kinds:

- **Limit:** a release that breaks it doesn't go out.
- **Target:** missing it is recorded as an issue, and the release can still go out.

**Reference conditions** for the numbers below:
- **Phone:** a mid-range Android phone about four years old. The maintainer picks one and uses it every time.
- **Network:** 4G, simulated as 10 Mbit/s with 100 ms delay.
- **Data:** a local database filled to the size in NFR-10.
- "95%" means that 95 of 100 tries are at least that fast.

## Security

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-01** | Every rule about who can see or change something holds when the API is called directly, without the app. | Limit | Database tests for a visitor, User, friend, member, owner and Admin ([ADR 0011](../adr/0011-where-server-rules-run.md)) |
| **NFR-02** | No secret is in the repository, its history or a published app. | Limit | Secret scan in CI, and of the built web app and APK |
| **NFR-03** | All traffic is encrypted (HTTPS). The Android app refuses anything else. | Limit | App configuration; test in CI |
| **NFR-04** | No release has a known critical or high vulnerability in a package it uses, if a fixed version exists. | Limit | Dependency scan in CI |
| **NFR-05** | What Users write is always shown as plain text, never run or treated as markup. | Limit | Tests with hostile text |
| **NFR-06** | One account or address can't flood Hoppd: sign-up, sign-in, friend requests, uploads and the functions that call outside services are limited per hour. | Limit | Tests that go past each limit; the numbers are set with each feature |

## Privacy

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-07** | Personal data is stored in the EU: database, images, backups and error reports. Push, Google sign-in, emails that verify an address or reset a password, Turnstile and Splitwise are exceptions, named in the privacy policy. | Limit | Region of each service, checked before launch |
| **NFR-08** | Error reports and logs hold no personal data, as listed in [ADR 0014](../adr/0014-error-monitoring-with-sentry.md). | Limit | Test on what the app sends |
| **NFR-09** | Deleted data is gone from the database at once, from file storage within a day and from backups within 30 days. | Limit | Test of account deletion; age of the oldest backup |

## Capacity and cost

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-10** | Hoppd meets its speed targets with 20 Users, up to 10 of them active at the same moment, 2,000 beers, 5,000 ratings and 20 group Shelves. | Target | Timed tests on a local database of that size |
| **NFR-11** | Hoppd runs at no cost, within each service's free plan. | Limit | Monthly look at usage. At 75% of any allowance, the maintainer decides what to do. |

The maintainer expects 10 to 20 Users (2026-12-24). The other sizes are proposed: the existing app has 587 beers and 492 ratings. The free plan holds about 6,600 images ([ADR 0012](../adr/0012-storage-buckets.md)), enough for one on each of 2,000 beers, plus avatars.

## Speed

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-12** | Searching or filtering the Catalog, and opening a beer, Shelf or collection, shows its content within 1.5 seconds for 95% of tries. Images may follow. | Target | Timed test in the reference conditions |
| **NFR-13** | On Android, saving a rating or a drink shows it as saved on the device within 0.2 seconds, with or without a connection. With one, on Android and the web, the server has it within 2 seconds for 95% of tries. | Target | As above |
| **NFR-14** | The Android app can be used within 3 seconds of opening it. | Target | Timed on the reference phone |
| **NFR-15** | The web app can be used within 6 seconds on a first visit, and 3 on later ones. | Target | Timed in the reference conditions |
| **NFR-16** | Every tap gets a visible reaction within 0.1 seconds. Anything longer than 1 second shows that it is working. | Target | Widget tests and trying it out |
| **NFR-17** | Scrolling through 500 beers stays smooth: fewer than 1% of frames take longer than 16 ms. | Target | Flutter's performance profile on the reference phone |

## Reliability and recovery

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-18** | Hoppd promises no uptime. The maintainer is alerted within 15 minutes when it is unreachable, and fixes it when they can. | Target | Uptime monitor; test alert before launch |
| **NFR-19** | At most 24 hours of data are lost in a disaster. | Limit | Daily backup and its alert ([ADR 0013](../adr/0013-backups.md)) |
| **NFR-20** | Hoppd can be restored to a new, empty Supabase project within one day of work, by following the written steps. | Limit | Practice restore before launch and every six months |
| **NFR-21** | When Splitwise, Open Food Facts, push, Sentry or AI fails, only the feature that uses it stops. When Realtime fails, changes arrive at the next sync instead, or on the web at the next refresh. | Limit | Tests that make each one fail |

## Offline and sync

How this works is in [ADR 0009](../adr/0009-offline-first-and-realtime.md).

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-36** | After one full sync, everything ADR 0009 lists as working offline works on Android with no connection, including after a restart. | Limit | Main flows tested in flight mode |
| **NFR-37** | No unsent change is ever lost silently: it is accepted, or the User sees that it was refused and why. The exceptions are signing out after a warning, and an account that was deleted. The web has no unsent changes. | Limit | Tests that cut the connection, close the app and update it with changes unsent |
| **NFR-38** | A change to a group Shelf or shared collection appears on the other members' open apps within 3 seconds of reaching the server, for 95% of tries. | Target | Timed test with 10 connected devices |

NFR-34 and NFR-35 were removed and are not reused.

## Data integrity

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-22** | An action that changes several things is saved completely or not at all. | Limit | Tests that interrupt each one |
| **NFR-23** | Two people acting at once never break a rule. For example, two members can't both drink the last bottle. | Limit | Tests with simultaneous requests |
| **NFR-24** | Trying again after a lost connection never saves something twice, nor creates a second Splitwise expense. | Limit | Tests that lose the answer and repeat the request |

## Accessibility and languages

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-25** | The app meets [WCAG 2.2](https://www.w3.org/TR/WCAG22/) level AA, as far as Flutter allows. Known gaps are listed in `design/accessibility.md`. | Target | Not tested; followed while designing |
| **NFR-26** | Screen readers work on the web without the person having to turn anything on. | Target | Flutter leaves this [off by default](https://docs.flutter.dev/ui/accessibility/web-accessibility); Hoppd's code turns it on. Not tested. |
| **NFR-27** | Everything can still be used with text at twice its normal size. | Target | Not tested; followed while designing |
| **NFR-28** | Everything the app itself says exists in English and `pt-PT`, with dates and numbers written as each language does. | Limit | CI fails on a missing translation |

The Backoffice has one user and is in English only. NFR-25 to NFR-28 don't apply to it.

## Compatibility

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-29** | The Android app runs on Android 11 (API 30) and later (decided 2026-12-24). Older phones can use the web app. Flutter itself [supports API 24 and later](https://docs.flutter.dev/reference/supported-platforms). | Limit | Automated tests on the oldest and newest versions |
| **NFR-30** | The web app works on the latest two versions of Chrome, Edge and Firefox, and on Safari 15.6 and later, on computers and phones. | Limit | Main flows in Chrome in CI; the others by hand before a minor release |
| **NFR-31** | Every screen works from 320 px wide upwards, without scrolling sideways. The Backoffice needs at least 1,024 px. | Limit | Widget tests at 320, 600, 1,024 and 1,440 px |

## Maintainability

| ID | Requirement | Kind | How it is checked |
|---|---|---|---|
| **NFR-32** | Domain code depends on no Flutter, Supabase or JSON code, and features reach each other only through their public contracts ([ADR 0002](../adr/0002-feature-first-clean-architecture-bloc.md)). | Limit | Import check in CI |
| **NFR-33** | Every rule (`R-`) in the specs has at least one automated test that names its ID, or a note saying why not. | Target | Script in CI that lists the missing ones |
| **NFR-39** | Tests run at least 90% of the lines in the Domain, and 65% of all other code. | Target | Measured in CI on each pull request, without generated code |
| **NFR-40** | Tests run at least 80% of the lines that a pull request adds or changes, and 90% of those in the Domain. | Target | As above |

Database functions have no percentage, because their tests can't measure it: see the [testing strategy](../engineering/testing-strategy.md#code-coverage).

## Assumptions

Nothing has been measured yet, so the numbers may change once there is a first build. These matter most:

1. **Catalog size:** 2,000 beers and 5,000 ratings (NFR-10).
2. **No promised uptime** (NFR-18).
3. **WCAG AA is a target,** not something that blocks a release (NFR-25).
4. **The privacy exceptions** in NFR-07 are acceptable.
5. **The 6-second first visit on the web** (NFR-15). Flutter web downloads a lot at first; to be measured on the first build.

## References

- [Vision and scope](vision-and-scope.md) and [ADRs](../adr/)
- Old draft (unapproved, used as raw input), not published
- [WCAG 2.2](https://www.w3.org/TR/WCAG22/)
- [Flutter: supported platforms](https://docs.flutter.dev/reference/supported-platforms), [web accessibility](https://docs.flutter.dev/ui/accessibility/web-accessibility) and [performance](https://docs.flutter.dev/perf/best-practices)
- [Supabase pricing](https://supabase.com/pricing)
