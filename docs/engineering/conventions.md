# Conventions

Status: Draft (2026-12-26). The workspace exists; features do not.

How Hoppd's code is named and written, where a tool can't decide it. Formatters and lints settle the rest.

| Looking for | Where |
|---|---|
| Lint rules, formatting, ignoring a rule | [Linting](linting.md) |
| Where a file goes | [Project structure](../architecture/project-structure.md) |
| What each part may call | [Client architecture](../architecture/client.md#calls-between-components) |
| Writing and naming tests | [Testing strategy](testing-strategy.md#writing-tests) |
| Branches, pull requests and commit messages | [ADR 0022](../adr/0022-branches-and-pull-requests.md) |
| Tables and columns | [ERD](../domain/erd/erd.md#conventions) |
| Names of settings and secrets | [Environments](../operations/environments.md#settings-and-secrets) |

## Everywhere

- **Use the words of the [glossary](../../GLOSSARY.md)**, in the code, the database and the interface. A drink is a `Drink`, never a `Consumption`. A new concept goes in the glossary before the code.
- **One concept has one name everywhere:** table `purchases`, entity `Purchase`, JSON `purchase_id`, translation key `purchase…`.
- **American spelling** in code and the database: `favorites`, `color`, `anonymize`. Dart, Flutter and SQL use it too, so nobody has to remember which spelling a name has. The app's English text and the glossary's terms are American too, such as Favorites (decided 2026-12-28).
- **No abbreviations**, except common ones (`id`, `url`, `abv`, `ibu`).
- **Yes-or-no names** read as a statement: `isPending`, `canAddBeer`. Never negative, such as `isNotVerified`.

### Comments
- They explain why, not what ([ADR 0019](../adr/0019-client-building-blocks.md)). If the code needs a "what", rename something first.
- Name the rule when the code would look odd without it: `// R-SHF-08: the entered price is kept, so don't store the unit price.`
- No code that is commented out. Git has it.
- Unfinished work is marked `// TODO: retry the upload`, without a name or issue.

## Dart

[Effective Dart](https://dart.dev/effective-dart) applies. This adds Hoppd's own names, with rating a beer as the example:

| Part | Name | Example |
|---|---|---|
| Entity | The glossary term | `Rating` |
| Use case | A verb and what it acts on, with one public method, [`call`](https://dart.dev/language/callable-objects) | `RateBeer` |
| Port | Entity + `Repository` | `RatingRepository` |
| Adapter | `Local` or `Remote` + port | `LocalRatingRepository` |
| Fake | `Fake` + port | `FakeRatingRepository` |
| JSON class | Entity + `Dto` | `RatingDto` |
| Screen | What it does or shows + `Screen` | `RateBeerScreen` |
| Bloc or Cubit | The screen's name + `Bloc` or `Cubit` | `RateBeerBloc` |

### Repositories
The first word of a method says what it does:

| Starts with | Returns | Example |
|---|---|---|
| `watch` | A stream that gives new values when the data changes | `watchRatings(beerId)` |
| `get` | One answer | `getRating(id)` |
| Another verb | The result of a change, named after what the User does and not `update` | `removeUnits(…)` |

### Results and failures
- What can fail returns `Result<T>`: `Ok` with the value, or `Failed` with a `Failure`. It never throws ([ADR 0015](../adr/0015-error-handling.md)).
- A `switch` on a failure lists every kind, without `default` or `_`. The compiler then shows what is missing when one is added.
- Catch only specific exceptions, and only in the Data layer.

### Blocs and Cubits
- **Events** say what happened, in the past, as [Bloc recommends](https://bloclibrary.dev/naming-conventions/): `RateBeerSubmitted`, not `SubmitRating`. The first load is `RateBeerStarted`.
- **Cubit methods** are verbs: `submit()`.
- **States that exclude each other** are a sealed class, as on a screen that loads data: `BeerLoading`, `BeerLoaded`, `BeerFailed`. Empty is `BeersLoaded` without items.
- **A form** is one class with a status, because what was typed has to survive a failure: `RateBeerState` with `RateBeerStatus`.
- Events and states are `part` files of their Bloc, so one import brings all three. Nothing else uses `part`, except generated code: [many Dart developers avoid it](https://dart.dev/effective-dart/usage).

### Values
- **Immutable:** entities, events and states have `final` fields, a `const` constructor and `equatable`.
- **Money** is never a `double`, where [0.1 + 0.2 isn't exactly 0.3](https://0.30000000000000004.com/). A `Money` class holds a whole number of the currency's smallest unit, and the currency.
- **A moment** is a `DateTime` in UTC, turned into local time only when shown. **A day the User chooses**, such as a tasting date, is a class of its own without a time or time zone. As a moment, 14 March at 00:00 in Lisbon would show as 13 March in New York.
- **IDs** are UUIDs, as in the database. In the app they are `String`s, and new ones come from the [`uuid`](https://pub.dev/packages/uuid) package, version 4 ([ADR 0019](../adr/0019-client-building-blocks.md)).
- **The current time, random values and new IDs** are passed in, so that tests control them.
- **Parameters** are named when there are two or more of the same type, such as `beerId` and `shelfId`.

### Widgets
- A piece of a screen is a widget class, not a method that returns a widget. Flutter [rebuilds it separately](https://api.flutter.dev/flutter/widgets/StatelessWidget-class.html#performance-considerations).
- Colours, text styles and spacing come from `design_system`, never written in a screen.
- Text comes from the translations. The Backoffice is in English only, so its text is written in the code.

### Translation keys
`camelCase`, starting with the screen: `rateBeerSubmitButton`. Text used by several screens starts with `common`. A server code becomes `failure` and the code: `username_taken` is `failureUsernameTaken`.

### Web addresses
English, lower case, with hyphens and plural nouns: `/beers/<id>`, `/shelves/<id>/purchases`. An address that was released keeps working, because people share links.

## SQL

Keywords are in lower case. The [ERD](../domain/erd/erd.md#conventions) has the conventions for tables.

| What | Name | Example |
|---|---|---|
| Function | A verb and what it acts on, the same as the use case if there is one | `rate_beer` |
| Its parameters | `p_` first | `p_beer_id` |
| Its variables | `v_` first | `v_units_left` |
| Trigger | Table + what it does | `beers_set_sync_xid` |
| Index | Table + columns + `idx` | `purchases_shelf_id_idx` |
| Constraint | Table + what must be true | `purchases_units_in_range` |
| Security rule | A sentence: who, and what they may do | `"Members read their Shelves"` |

- **The prefixes prevent a real mistake.** In a function written in SQL, a parameter with the same name as a column [silently means the column](https://www.postgresql.org/docs/current/xfunc-sql.html):

  ```sql
  -- Wrong: compares the column with itself, so it counts everyone's ratings
  create function public.count_ratings(user_id uuid) returns bigint
  language sql set search_path = ''
  as $$ select count(*) from public.ratings where user_id = user_id $$;

  -- Right: compares the column with the parameter
  create function public.count_ratings(p_user_id uuid) returns bigint
  language sql set search_path = ''
  as $$ select count(*) from public.ratings where user_id = p_user_id $$;
  ```

- **Full names:** tables and functions are written with their schema, such as `public.beers`, because `search_path` is fixed ([ADR 0011](../adr/0011-where-server-rules-run.md)).
- **List the columns.** Never `select *`, or a column added later is sent to the apps by accident.
- **An error is a code**, from the list in [backend](../architecture/backend.md#errors). A new code is added there and in the app at the same time.

### Migrations
- Created with `supabase migration new <name>`, named after the change: `add_barcodes`.
- One that is on `main` is **never edited**. Correct it with a new one.
- Removing or renaming something takes two releases ([ADR 0017](../adr/0017-release-strategy.md)).

## Edge Functions

- Names and JSON fields are in `snake_case`, like the database. TypeScript variables and functions are in `camelCase`, and types in `PascalCase`.
- `index.ts` only checks the caller and the input, calls the work and answers. Outside services sit behind an interface, so that tests use a fake.
- What comes from outside is `unknown` until it is checked. No `any`.
- Packages have an exact version.

## Shell scripts

They start with `#!/usr/bin/env bash` and `set -euo pipefail`, so that they stop at the first error. Variables are always in quotes.

## Documentation

- Short sentences and simple words. A table when things are compared.
- Each fact is in one document, and the others link to it.
- Outside facts link to their source, and each document ends with References.
- "The maintainer", never a person's name.
- Where each document goes, and IDs such as `R-` and `UC-`, are in [ADR 0008](../adr/0008-documentation-strategy.md).

## What checks this

Formatters and lints check only a small part of it, and `tool/check_imports.dart` the imports. The rest is checked when reading the diff. If the same mistake keeps coming back, look for a lint before adding a sentence here.

## Assumptions to confirm

- `p_` and `v_` in SQL. The parameters then have the prefix in the API too, but only `data_remote` sees it.
- A day the User chooses has no time zone.
- Prices are stored as `numeric` in the database and as a whole number in the app.
- `part` files for events and states. Separate files with their own imports also work.
- UUIDs are `String`s in the app. A type for each kind of ID would stop them being mixed up, but adds conversions everywhere.
- Web addresses are the same in both languages.

## References

- [Effective Dart](https://dart.dev/effective-dart) and [callable objects](https://dart.dev/language/callable-objects)
- Bloc: [naming](https://bloclibrary.dev/naming-conventions/) and [modelling state](https://bloclibrary.dev/modeling-state/)
- [Flutter: results](https://docs.flutter.dev/app-architecture/design-patterns/result)
- [PostgreSQL: functions in SQL](https://www.postgresql.org/docs/current/xfunc-sql.html)
- [Supabase: migrations](https://supabase.com/docs/guides/deployment/database-migrations)
- [Deno style guide](https://docs.deno.com/runtime/contributing/style_guide/)
