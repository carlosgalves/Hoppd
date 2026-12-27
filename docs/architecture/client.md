# Client architecture

Status: Draft (2026-12-25). Error handling and most offline details are not yet written.

How the Hoppd app and the Backoffice are put together. The reasons are in the ADRs: [Flutter](../adr/0001-flutter-client-web-and-android.md), [Clean Architecture with BLoC](../adr/0002-feature-first-clean-architecture-bloc.md), [offline-first](../adr/0009-offline-first-and-realtime.md), [errors](../adr/0015-error-handling.md), [packages](../adr/0019-client-building-blocks.md) and [syncing](../adr/0020-sync-protocol.md).

## Clean and hexagonal

Hoppd uses one structure, which both names describe. Business rules sit in the middle and know nothing about Flutter or Supabase.

| Clean Architecture | Hexagonal | In Hoppd |
|---|---|---|
| Presentation | Driving side | Screens and Blocs |
| Domain | The core, with its **ports** | Entities, rules, use cases and repository interfaces |
| Data | Driven side: **adapters** | Repositories that implement those interfaces |

## Packages

![The apps depend on design_system, the data packages and domain. The data packages depend on domain. domain depends on nothing.](diagrams/client-packages.svg)

- **The Domain and Data layers are separate packages**, so the Domain can't import Flutter or Supabase by accident: its `pubspec.yaml` doesn't have them. The Data layer is two packages, `data_local` and `data_remote`, side by side in `packages/data/`.
- **The Presentation layer is in the apps**, under `lib/presentation/`, because each app has its own screens. `design_system` holds only the theme and shared widgets, never screens or Blocs.
- **Inside each layer, code is grouped by capability** (`catalog/`, `ratings/` and so on). A capability uses another only through the file that exports its public contract. CI checks both rules (NFR-32).
- The app has two entry points, `main_android.dart` and `main_web.dart`. Only `dependencies_android.dart`, which the Android one calls, imports `data_local`, so the web build has no database.
- Dependencies are created in one plain Dart function per entry point. `RepositoryProvider` hands them to the widgets. Background syncing on Android, which has no widgets, calls the same function.

Every folder and file is in [project structure](project-structure.md).

## A feature from screen to server

![A screen uses a Bloc or Cubit, which calls a use case or a repository interface in the Domain. Two adapters implement the interface: one on the device's database for Android, one on Supabase for the web.](diagrams/client-components.svg)

Every feature has this shape. On Android, a change that works offline is saved in the device's database, and the sync engine sends it later. On the web, and for what always needs a connection, it goes straight to the server. The screen, the Bloc and the Domain are the same for both. [Project structure](project-structure.md#example-where-rating-a-beer-lives) shows one real example.

- **A use case class exists only when there is something to decide**, such as rating a beer that is on the Wishlist. For a plain read, the Bloc calls the repository.
- An outside service gets a port when the Domain needs it, or when tests need a fake.

## Calls between components

The general order of calls when a User saves something. A new feature should fit this diagram, with its own names in place of the general ones.

```mermaid
sequenceDiagram
    actor User
    box transparent Presentation (apps)
        participant Screen
        participant Bloc as Bloc or Cubit
    end
    box transparent Domain (domain)
        participant UC as Use case
        participant Entity
    end
    box transparent Data (data_local, data_remote)
        participant Repo as Adapter<br>«implements Repository»
        participant DB as Local database
        participant Sync as Sync engine
        participant API as API client
    end
    participant Server as Supabase

    User->>Screen: Action
    Screen->>Bloc: Event or method call
    Bloc->>UC: Run, with Domain types
    UC->>Entity: Check the rules
    Entity-->>UC: Valid, or a failure
    opt Valid
        Note over UC,Repo: The use case knows only the port, Repository
        UC->>Repo: Save the entity
        alt Android, works offline
            Repo->>DB: Save as an unsent change
            DB-->>Repo: Saved
        else Web, or always needs a connection
            Repo->>API: Send as JSON
            API->>Server: Request
            Server-->>API: Answer or error code
            API-->>Repo: Data or failure
        end
        Repo-->>UC: Result, a value or a failure
    end
    UC-->>Bloc: Result
    Bloc-->>Screen: New state
    Screen-->>User: Updated screen, or a message

    opt Android, later, with a connection
        Sync->>DB: Read the unsent change
        Sync->>API: Send it, then ask for changes
        API->>Server: Requests
        Server-->>API: Answers
        API-->>Sync: Data or failure
        Sync->>DB: Store the outcome
        DB-->>Repo: Live query has new data
        Repo-->>Bloc: Stream of entities
        Bloc-->>Screen: New state
    end
```

- **Without a use case**, the Bloc calls the port itself. Reading works this way, and on Android it is a live query on the device.
- **A call isn't a dependency.** The use case's call reaches the Data layer when the app runs, but its code mentions only the port, which is in the Domain. The adapter depends on the Domain, never the reverse.

What each part may use:

| Part | May use | Never |
|---|---|---|
| Screen | Its Bloc or Cubit, Domain types, `design_system` | A use case, a repository, the Data layer |
| Bloc or Cubit | Use cases, ports, Domain types | Another Bloc, an adapter, Supabase, drift |
| Use case | Entities, ports, another capability's public contract | Flutter, Supabase, JSON, the Data layer |
| Entity | Other Domain types | Ports, and everything a use case can't use |
| Adapter | The port it implements, Domain types, the local database or API client | Screens, Blocs |
| Sync engine | The local database, the API client, Domain types | Screens, Blocs |

- **Only the code that creates the dependencies** when the app starts knows both the ports and their adapters.
- **What crosses each line:** JSON and database rows stay in the Data layer, which returns entities. Exceptions from Supabase and drift stop there too, and become failures ([ADR 0015](../adr/0015-error-handling.md)).
- **What checks it:** each package's `pubspec.yaml` and the import check in CI (NFR-32). A diagram can't enforce anything, so what the import check doesn't cover is checked in review.

## State management

| Where the state is needed | Use |
|---|---|
| In one widget, and gone with it: a text field, an open panel, an animation | `StatefulWidget` |
| A screen or several widgets, changed by simple calls | Cubit |
| Changes whose order or timing matters: search while typing, realtime signals | Bloc |

Start with the first that fits. Anything that calls a use case or a repository is in a Cubit or Bloc, never in a widget. Blocs don't call each other; they listen to the same repository.

## An unsent change on Android

A change that works offline goes through these states on the device. The rules are in ADRs [0009](../adr/0009-offline-first-and-realtime.md#sending-changes) and [0020](../adr/0020-sync-protocol.md#sending).

```mermaid
stateDiagram-v2
    state "Held back" as Held
    state "Couldn't be saved" as Refused
    [*] --> Waiting: User saves
    Waiting --> Sending: Its turn comes, with a connection
    Sending --> Waiting: No answer, keeps its change ID
    Sending --> [*]: Server accepts it, or already had it
    Sending --> Refused: Server refuses it
    Waiting --> Held: A change it depends on is refused
    Held --> Waiting: That change is accepted
    Held --> [*]: User discards that change, after a warning
    Refused --> Waiting: User corrects it, gets a new change ID
    Refused --> Waiting: User sends it again
    Refused --> [*]: User discards it
```

- **Waiting:** marked as unsent, and shown on top of what the server sent. Nobody else sees it.
- **Couldn't be saved:** in the list of that name with the reason ([UC-ACC-20](../requirements/accounts/use-cases/UC-ACC-20-settle-refused-changes.md)), while screens show the server's version.
- Signing out, after a warning, or a deleted account ends every state (NFR-37).

## Changing a diagram

Edit the `.drawio` file in [`diagrams/`](diagrams/) with [draw.io](https://www.drawio.com/), keep it black and white, export it again and commit both:

```
for f in docs/architecture/diagrams/*.drawio; do
  drawio -x -f svg --theme light -b 15 -o "${f%.drawio}.svg" "$f"
done
```

## References

- [Flutter app architecture guide](https://docs.flutter.dev/app-architecture)
- [The Clean Architecture](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html) and [Hexagonal architecture](https://alistair.cockburn.us/hexagonal-architecture/)
- [Bloc concepts](https://bloclibrary.dev/bloc-concepts/)
- [Dart pub workspaces](https://dart.dev/tools/pub/workspaces)
