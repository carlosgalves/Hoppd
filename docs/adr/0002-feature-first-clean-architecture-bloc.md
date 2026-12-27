# 0002: Feature-first Clean Architecture with BLoC

- **Status:** Accepted
- **Date:** 2026-12-10
- **Amended:** 2026-12-25 (the hexagonal terms; when BLoC isn't needed; layers as packages, divided by feature)
- **Decision owner:** Maintainer
- **Supersedes:** draft ADR-002 (not published)

## Context

The client needs business rules that can be tested without Flutter or Supabase, and a structure where one feature's code stays together.

## Decision

- Domain and Data are **packages**, and Presentation is a folder in each app. Inside each layer, code is organized **by feature** (business capability). The compiler then keeps Flutter and Supabase out of the Domain, and the app and the Backoffice can share code.
- Each feature has **Presentation → Domain ← Data** layers. Domain is pure Dart and owns the repository interfaces; Data implements them. In hexagonal terms, the interfaces are **ports** and their implementations are **adapters**.
- Manage state with [`flutter_bloc`](https://pub.dev/packages/flutter_bloc): Bloc for event-heavy flows, Cubit for simple ones. State that belongs to one widget and disappears with it, such as an open panel, stays in that widget.
- A feature reaches another feature only through that feature's public domain contract.

## Consequences

- Widgets never call Supabase directly.
- Domain use cases are unit-tested without Flutter.
- Shared code is extracted only once it is actually reused by more than one feature.
- Dependency injection, routing and code generation are in [ADR 0019](0019-client-building-blocks.md), and [client architecture](../architecture/client.md) shows the structure.

## Alternatives considered

- Layer-first folders (`screens/`, `models/`, `services/`), not divided by feature.
- Purely feature-first, with the layers inside each feature: the original decision here, replaced on 2026-12-25. It keeps a feature in one place, but two apps share the Domain and Data code, the web must leave out the device's database, and the features share one database and one sync.
- Riverpod or Provider for state management.
- Widgets talking to the database directly.

## References

- [Flutter app architecture guide](https://docs.flutter.dev/app-architecture)
- [Bloc library](https://bloclibrary.dev/)
