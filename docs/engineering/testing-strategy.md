# Testing strategy

Status: Draft (2026-12-28). Database tests for accounts and the Catalog exist. The rest is still to be written.

What Hoppd tests, with which tool, and when. Why is in [ADR 0024](../adr/0024-testing.md). Which checks run at each moment is in [CI/CD](../operations/ci-cd.md#checks).

## The kinds of test

| Kind | Proves that | Tool | Where | When |
|---|---|---|---|---|
| **Unit** | Domain rules and use cases are right | `test` | `packages/domain/test/` | Pull request |
| **Bloc** | Each action leads to the right states | `bloc_test` | `apps/*/test/` | Pull request |
| **Widget** | A screen shows each state and reacts correctly | `flutter_test` | `apps/*/test/` | Pull request |
| **Golden** | Shared widgets still look the same | `flutter_test` | `packages/design_system/test/`, and the share card in the app | Pull request |
| **Architecture** | Layers and capabilities import only what they may | `tool/check_imports.dart` | `tool/` | Pull request |
| **Database and access rules** | Functions, constraints and Row Level Security are right | [pgTAP](https://supabase.com/docs/guides/local-development/testing/overview) | `supabase/tests/` | Pull request |
| **Edge Functions** | Checks on the caller, error codes and limits are right | [`deno test`](https://supabase.com/docs/guides/functions/unit-test) | Beside each function | Pull request |
| **Contract** | The device, the server and the fake follow the same rules | `test` | `packages/test_support/lib/contracts/` | Pull request |
| **Integration** | The Data layer works with a real Supabase | `test` | `packages/data/*/test/` | Pull request |
| **Sync** | No change is lost, repeated or missed | `test` | `packages/data/local/test/sync/` | Pull request |
| **Migration** | Existing data survives an update | [drift](https://drift.simonbinder.eu/migrations/tests/) and Supabase | `packages/data/local/test/migrations/`, CI | Pull request |
| **End to end** | The main flows work in the whole app | `integration_test` | `apps/hoppd/integration_test/` | Chrome: pull request. Android: release |
| **Old version** | The oldest supported Android version still works | Its own integration tests | CI | Release |
| **Performance** | The speed targets are met | By hand, in profile mode | The reference phone | Before a minor release |
| **Mutation** | The tests would notice a mistake | `mutation_test` | `packages/domain/` | By hand |

**Most tests should be unit and database tests**, because that is where the rules are, and they are fast.

## Which test for what

| To check | Use |
|---|---|
| A calculation or a rule without the server, such as splitting a price | Unit |
| Who may see or change something | pgTAP, never only a widget test |
| Two people acting at once (NFR-23) | Integration, with several connections. pgTAP runs in only one. |
| That a button is hidden or disabled | Widget |
| That search gives the same result on Android and the web | Contract |
| What happens when Splitwise fails | Edge Function test with a fake, and a widget test for the message |
| That signing up, then rating a beer, works | End to end |

**Don't test** generated code, packages, or that a widget has a certain colour or position. Don't repeat at a higher level what a lower one already proved.

## Writing tests

1. **For a rule,** read it in the spec and write a test that fails. Then write the least code that makes it pass, and tidy up. Repeat for the next rule.
2. **For a screen,** build it, then test each of its states: loading, empty, failed and loaded ([ADR 0015](../adr/0015-error-handling.md)).
3. **For a bug,** first write the test that shows it. It then stays fixed.

- **Names** start with the rule's ID and say what should happen: `R-SHF-12: shows the newest purchase first`. `tool/check_rule_tests.dart` uses the IDs to list rules without a test (NFR-33).
- **A rule with several cases** needs a test for each: the normal one, the limits and the refusals. An acceptance criterion or the worked example in a spec is a ready-made test.
- **Never change a test only to make it pass.** If the spec changed, change the spec first. This applies especially to AI agents.
- **Each test creates its own data** and doesn't depend on another test or its order.
- **Time and random values are given to the code**, never read directly, so that tests control them.
- **All test data is invented**, as in the seed data ([ADR 0010](../adr/0010-local-and-production-environments.md)).
- **A feature that adds a table also adds its own rows to `supabase/seed.sql`**, so that its screens have something to show locally. Only the `seed.test.sql` files may depend on the seed.

### Black box and white box

These aren't more kinds of test, but two ways to write one. A black-box test knows only what goes in and comes out. A white-box test knows how the code works inside.

Hoppd's tests are **black box by default**: they use a package's public contract, or call the server as an app would. **The sync engine also has white-box tests**, because "the connection was lost after the server saved, but before it answered" can't be produced from outside.

## The parts that need most care

### Access rules
Every table and function is tried as a visitor, User, friend, member, owner and Admin (NFR-01). For each, test what is allowed **and** what is refused. Also test someone who lost access, such as a removed member.

### Sync
Each of these is a test (NFR-22 to NFR-24, NFR-36 and NFR-37):
- the connection is lost before sending, before the answer, and halfway through receiving
- the app closes at each of those moments
- the same change is sent twice, and two devices send at once
- a change is refused, with and without others that depend on it
- the app is updated with changes unsent
- access to a Shelf is lost while offline
- the server was restored from a backup, or its deletion markers were cleaned up

### Updates
- **Device:** drift's tests upgrade from every earlier version of the database, with data in it.
- **Server:** each migration runs on an empty database and on seed data from before it.
- **Old Android versions:** before a release, the integration tests of the oldest supported version run against the new server. This shows whether a migration would break the app of someone who hasn't updated.

### Money and quantities
Splitting prices, units left and Splitwise expenses are tested with awkward numbers: amounts that don't divide evenly, one unit left, and the largest allowed.

## Screens

- **Widths:** 320, 600, 1,024 and 1,440 px (NFR-31), in both languages where the length of the text matters.
- **Accessibility isn't tested** (decided 2026-12-26). NFR-25 to NFR-27 stay as goals to design for.
- **Hostile text:** what Users write is shown as plain text (NFR-05).

### Golden tests

A golden test draws a widget and compares it with an image saved in the repository, the "golden" one. If a pixel differs, it fails and shows both. Either the change was a mistake, or the new image is accepted as the golden one.

- They cover the shared widgets of the design system in light and dark, and the share card.
- Images look slightly different on [another system or Flutter version](https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html). So only CI compares them, and new ones come from its run. `tool/check.sh` on the maintainer's computer skips them.

## End-to-end flows

Few, because they are slow and the first to break for no good reason. They run against local Supabase, with outside services as fakes:

1. Sign up, sign out and sign in
2. Find a beer, rate it and see the average change
3. Submit a beer
4. Create a collection and add a beer
5. Become friends and see a friend's rating
6. Share a Shelf: add a purchase, and another member drinks from it
7. **Android:** rate and record a drink without a connection, restart the app, reconnect
8. Delete the account
9. **Backoffice:** verify a beer, and it appears in the Catalog

## Performance

- Speed is measured in the [reference conditions](../requirements/non-functional.md#how-to-read-this), on a real phone in [profile mode](https://docs.flutter.dev/testing/build-modes). Emulators and debug mode don't show real speed.
- The local database is filled to the size in NFR-10 by a script.
- NFR-38 is timed with 10 connected devices, simulated. That, and the hourly limits (NFR-06), are the only tests with many requests.

## Code coverage

Coverage is the share of lines that ran during the tests. The targets:

| Part | All code (NFR-39) | New code (NFR-40) |
|---|---:|---:|
| Domain | 90% | 90% |
| Everything else, together: Data layer, Blocs, screens, design system and Edge Functions | 65% | 80% |

- **New code** is the lines that a pull request adds or changes. It shows a gap at once, while the total for all code barely moves.
- **Database functions aren't counted**, because pgTAP doesn't measure coverage. Each of their rules has a test instead.

- It is measured by `dart test`, `flutter test` and [`deno test`](https://docs.deno.com/runtime/reference/cli/coverage/), without an outside service. [`diff-cover`](https://github.com/Bachmann1234/diff_cover) compares the result with the changed lines. Generated files don't count.
- The Data layer's number includes the tests that need Supabase.
- Each pull request shows the numbers. **Below a target, it warns but doesn't block.**
- Use it to find what was forgotten, not as proof that the tests are good: a line can run without anything checking its result. Never write a test only to raise the number.

## Mutation testing

A tool changes the code in small ways, such as `>` to `>=`, and runs the tests each time. If they still pass, nothing was checking that line.

- Run it on a capability's folder in the Domain when its rules are finished, especially if AI wrote the tests.
- Look at what survived, and add the missing tests. There is no score to reach, because some changes make no real difference.
- It repeats the tests for every change, so it is too slow for CI.

## By hand

- Google sign-in, verification and password-reset emails, push, Turnstile and Splitwise with test accounts, in production ([ADR 0010](../adr/0010-local-and-production-environments.md))
- Edge, Firefox and Safari before a minor release (NFR-30)
- Installing an update over an older version on a real phone
- Restoring a backup, before launch and every six months ([ADR 0013](../adr/0013-backups.md))
- Using the app freely for a while, to find what nobody thought of

The checklist for each release goes in `operations/releasing.md`, still to be written.

## Assumptions to confirm

- The nine end-to-end flows are the right ones.
- The oldest supported version is tested before each release. The first releases have none to test.
- Falling below a coverage target only warns.
- A failing golden test blocks a merge, like any other test.

## To check while building

- Whether `mutation_test` works well with a [pub workspace](https://dart.dev/tools/pub/workspaces). [`dart_mutant`](https://pub.dev/packages/dart_mutant) is the alternative.
- Whether the end-to-end tests in Chrome are quick and steady enough to run on every pull request.

## References

- Flutter: [testing](https://docs.flutter.dev/testing/overview), [integration tests](https://docs.flutter.dev/testing/integration-tests) and [build modes](https://docs.flutter.dev/testing/build-modes)
- Supabase: [testing](https://supabase.com/docs/guides/local-development/testing/overview) and [testing Edge Functions](https://supabase.com/docs/guides/functions/unit-test)
- drift: [testing](https://drift.simonbinder.eu/testing/) and [testing migrations](https://drift.simonbinder.eu/migrations/tests/)
- [Test coverage](https://martinfowler.com/bliki/TestCoverage.html)
- [Contract tests](https://martinfowler.com/bliki/ContractTest.html) and [the practical test pyramid](https://martinfowler.com/articles/practical-test-pyramid.html)
- [Non-functional requirements](../requirements/non-functional.md)
