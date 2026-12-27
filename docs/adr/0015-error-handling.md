# 0015: Error-handling policy

- **Status:** Accepted
- **Date:** 2026-12-24
- **Decision owner:** Maintainer

## Context

The specs say what the User sees when something fails. This decides how errors travel through the code, so that each feature does it the same way.

## Decision

- Repositories return a **result: a value or a typed failure**. Exceptions from Supabase and other packages are caught in the Data layer and never go further.
- There is one shared, closed list of failures:

| Failure | What the User sees | Sent to Sentry |
|---|---|:---:|
| No connection or timeout | On Android, what works offline is saved on the device and marked as unsent. Otherwise, and always on the web, it wasn't saved, what they entered is kept, and they can try again. | |
| Signed out | Sign in, then return to where they were (R-ACC-19) | |
| Not found **or** not allowed | One message for both, as the specs require (such as R-SHF-03) | |
| Changed by someone else | The new version, before choosing again | |
| Breaks a rule | The specific reason, beside the field if there is one | |
| Limit reached | The limit | |
| Outside service failed | Which part isn't available; the rest keeps working | After repeated failures |
| Unexpected | A general message and a reference | ✓ |

- The server sends **stable codes**, not text. The app turns them into messages in English and `pt-PT`. A code it doesn't know counts as unexpected.
- **Timeouts:** 10 seconds for ordinary requests, 30 for uploads, 60 for AI.
- **Automatic retries:** reading, twice with a growing pause. On Android, unsent changes are sent again until the server accepts or refuses them, and never save twice ([0009](0009-offline-first-and-realtime.md)). What needs a connection, and everything on the web, is retried only when the User asks.
- **A refused unsent change** goes to the "Couldn't be saved" list, with the same reason the User would have seen online.
- Every screen that loads data has loading, empty, failed and loaded states. One failed section doesn't take down the page.
- Programming mistakes are not caught and hidden: they reach a single handler for the whole app, which reports them.

## Consequences

- The compiler shows where a new kind of failure isn't handled, through Dart's [sealed classes](https://dart.dev/language/class-modifiers#sealed).
- "Not found" and "not allowed" can't be told apart by the User, nor in what the server sends.

## Alternatives considered

- Letting exceptions reach the UI: nothing shows which ones a screen has to handle.
- A functional programming package for results: a sealed class does the same without a dependency.

## References

- [Flutter: error handling with Result objects](https://docs.flutter.dev/app-architecture/design-patterns/result)
- [Dart sealed classes](https://dart.dev/language/class-modifiers#sealed)
