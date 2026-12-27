# 0001: Flutter client for web and Android; iOS deferred

- **Status:** Accepted
- **Date:** 2026-12-10
- **Decision owner:** Maintainer (Hoppd is a solo project to be shipped to real users)
- **Supersedes:** draft ADR-001 (not published)

## Context

Hoppd needs a user-facing app on the web and on phones, built and maintained by one person.

## Decision

Build the user-facing client in [Flutter](https://docs.flutter.dev/platform-integration/web) from a single codebase, targeting **web** and **Android**. **iOS is not being built now.**

## Consequences

- One codebase; the responsive layout has to cover phone and desktop browser sizes.
- No Mac or [Apple Developer Program](https://developer.apple.com/support/enrollment/) membership is needed for now.
- Avoid packages or platform channels that can never support iOS, so it stays cheap to add later ([iOS setup](https://docs.flutter.dev/platform-integration/ios/setup)).
- iOS users can still use the web client.

## Alternatives considered

- Native Android plus a separate web app: two codebases for one developer.
- Including iOS now: extra cost (hardware and the developer program) with no current need.

## References

- [Flutter web](https://docs.flutter.dev/platform-integration/web)
- [Flutter iOS setup](https://docs.flutter.dev/platform-integration/ios/setup)
- [Apple Developer Program enrollment](https://developer.apple.com/support/enrollment/)
