# 0024: What is tested, and how

- **Status:** Accepted
- **Date:** 2026-12-26
- **Decision owner:** Maintainer

## Context

There is no second reviewer or test team, and part of the code is written by AI agents. The [specs](../requirements/) already say what to test: numbered rules, acceptance criteria and [non-functional requirements](../requirements/non-functional.md). What remains is how to test, and what isn't worth testing.

## Decision

- **Test first for rules, not for screens.** For Domain rules, database functions, access rules and syncing, the failing test is written from the spec before the code ([test-driven development](https://martinfowler.com/bliki/TestDrivenDevelopment.html)). Screens get their tests in the same pull request, in any order.
- **Each rule is tested at the lowest level that can prove it.** Higher levels check only that the parts work together.
- **Tests check behaviour, not how the code works inside** (black box), so the code can be reorganised without changing them. The sync engine is the exception: it is also tested by its internal states.
- **The server is tested as it is:** a real local Supabase, never an imitation of it. Outside services such as Splitwise are always fakes.
- **Fakes rather than mocks.** A fake repository is written once in `test_support` and passes the same tests as the real one. [`bloc_test`](https://pub.dev/packages/bloc_test) tests Blocs, and [`fake_async`](https://pub.dev/packages/fake_async) controls time.
- **End-to-end tests** use Flutter's own [`integration_test`](https://docs.flutter.dev/testing/integration-tests), for a few main flows only.
- **Screenshot tests** ([golden tests](https://api.flutter.dev/flutter/flutter_test/matchesGoldenFile.html)) cover only the design system and the share card.
- **[Mutation testing](https://pub.dev/packages/mutation_test)** is run by hand on the Domain, never in CI.
- **Code coverage has a target** (NFR-39): 90% of the lines in the Domain and 65% of everything else. **New code has its own** (NFR-40): 80% of the lines a pull request adds or changes, and 90% in the Domain. Falling below either warns, but doesn't block a merge.
- **No load tests and no accessibility tests.**

The details are in the [testing strategy](../engineering/testing-strategy.md).

## Consequences

- A test written from the spec can show that the code is wrong. One written from the code tends to repeat its mistakes, which matters most when AI wrote both.
- Rules checked on both the device and the server are tested twice, once in each place.
- Nothing warns when a change makes the app harder to use with a screen reader, a keyboard or large text.
- Tests against a real Supabase need Docker and are slower than the rest.
- Coverage shows which lines no test ran, not whether the tests check the right thing. NFR-33, a test for every rule, covers that side.

## Alternatives considered

- Test first for everything: slow for layouts that are still being tried out.
- Tests in any order: simpler, but gives up the check against the spec.
- Mocks of Supabase: fast, but would pass even when an access rule is wrong.
- Load tests with [k6](https://grafana.com/docs/k6/latest/): made for far more people than the 20 Users of NFR-10.
- [Patrol](https://patrol.leancode.co/) for end-to-end tests: can also press buttons of Android itself, such as permission requests. Reconsider if those flows break often.
- One percentage for everything: well-tested simple code would hide a gap in the rules.
- Blocking a merge below the target: invites tests that only run lines to raise the number.
- Screenshots of every screen: many images to replace after each design change.

## References

- [Flutter: testing](https://docs.flutter.dev/testing/overview) and [Supabase: testing](https://supabase.com/docs/guides/local-development/testing/overview)
- [The practical test pyramid](https://martinfowler.com/articles/practical-test-pyramid.html)
- The tools' pages, linked above and checked on 2026-12-26
