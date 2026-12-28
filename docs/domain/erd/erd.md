# Entity-relationship diagram

Status: Draft, 2026-12-26

The tables Hoppd needs, their columns and how they refer to each other. It turns the [domain model](../domain-model/domain-model.md) into a design for the PostgreSQL database on [Supabase](https://supabase.com/docs/guides/database/overview).

The migrations in `supabase/migrations/` are the schema. [ADR 0008](../../adr/0008-documentation-strategy.md) says that this file is generated from the real schema. Until that generation is in place, the diagrams here stay the design, and a migration that differs from them is a mistake unless a spec says otherwise.

The [specs](../../requirements/) win if they differ from this. Terms follow the [glossary](../../../GLOSSARY.md).

## How to read the diagrams

- Each line is one foreign key. Its right end is at the column that holds it, and its left end is at the table it refers to. Only the line from `shelves` to itself goes around the table.
- Line ends use [crow's foot notation](https://en.wikipedia.org/wiki/Entity%E2%80%93relationship_model#Crow's_foot_notation): two bars mean exactly one, a circle and a bar mean none or one, and a circle and a crow's foot mean any number.
- `PK` is the primary key, `FK` a foreign key and `UK` a unique column. Two `PK` columns form one key together. Primary keys are underlined.
- A column is required unless it says "optional".
- A box without columns is described in another diagram.
- `sync_xid` is left out of the diagrams. [Synced tables](#synced-tables) lists the tables that have it.

The sources are the `.drawio` files in this folder. Edit them with [draw.io](https://www.drawio.com/) and keep them black and white. Export a diagram again after a change, as described in the [requirements overview](../../requirements/overview.md#changing-a-diagram), and commit both files. When a key changes, check whether `erd-overview.drawio` has it too. Every change to a table also goes in the [full diagram](#full-diagram).

## Conventions

| Topic | Convention |
|---|---|
| Names | English, `snake_case`, tables in the plural |
| Keys | `uuid`, made on the device for records that can be created offline ([ADR 0020](../../adr/0020-sync-protocol.md)). Tables that only link two others use both columns as the key. |
| Users | `profiles.id` is the same ID as in Supabase's `auth.users`. Columns that refer to a User point to `profiles`. |
| Translations | `_en` and `_pt` columns, because there are exactly two languages |
| Dates | `timestamptz` for a moment, `date` for a day the User chooses |
| Images | One random file name, without its folder. The bucket and folder follow from the row, except in `files_to_delete`, which keeps the full path because the row may be gone ([ADR 0012](../../adr/0012-storage-buckets.md)). |
| `updated_at` | On what an Admin or several people can edit, to notice that it changed since it was opened (R-BO-12, R-BO-53) |

## Main tables

This shows only keys, and only the main links. The diagrams below have the rest.

![The main tables and the foreign keys between them.](erd-overview.svg)

## Catalog

![Tables for beers, breweries, families, styles, countries, tags, vessels, barcodes, scores and redirects.](erd-catalog.svg)

## Ratings

![Tables for ratings, reviews, hidden reviews, tags, suggested tags, likes and reports.](erd-ratings.svg)

## People

![Tables for profiles, settings, friendships, requests, invite links, Splitwise accounts, notifications and push.](erd-people.svg)

## Collections

![Tables for collections, their entries, members and invitations.](erd-collections.svg)

## Shelves and members

![Tables for Shelves, their members and invitations.](erd-shelf-members.svg)

## Beer on a Shelf

![Tables for purchases, drinks, the people who drank, Splitwise expenses and the removal log.](erd-shelf-beer.svg)

## Backoffice history

![Tables for history entries and the items in them.](erd-history.svg)

## Sync and clean-up

These aren't in the domain model. ADRs [0011](../../adr/0011-where-server-rules-run.md), [0012](../../adr/0012-storage-buckets.md) and [0020](../../adr/0020-sync-protocol.md) need them.

![Tables for applied changes, deletion markers, the sync state and files to delete.](erd-sync.svg)

### Synced tables

These have the `sync_xid` column (`xid8`, set by a trigger), an index on it and the deletion trigger:

- **Catalog:** `countries`, `families`, `styles`, `vessels`, `tags`, `breweries`, `beers`, `barcodes`, `beer_scores`
- **Ratings:** `ratings`, `reviews`, `hidden_reviews`, `suggested_tags`
- **People:** `profiles`, `profile_details`, `account_settings`, `notifications`
- **Collections:** `collections`, `collection_entries`, `collection_members`
- **Shelves:** `shelves`, `shelf_members`, `purchases`, `drinks`, `splitwise_expenses`, `removal_log_entries`

Some tables only list what belongs to one record, and travel with it. Changing them also changes the record's `sync_xid`:

| Table | Travels with |
|---|---|
| `style_other_families`, `similar_styles` | The style, or both similar styles |
| `beer_collaborators`, `beer_vessels`, `beer_property_tags` | The beer |
| `rating_tags`, `rating_suggested_tags` | The rating |
| `drink_people` | The drink |

## Full diagram

![Every table with its columns and foreign keys.](erd.svg)

This is [`erd.drawio`](erd.drawio): every table once, with all the foreign keys between them. Two things differ from the area diagrams:

- Lines from the same table share a path and branch off to each column that refers to it.
- A small arc means that two lines cross without touching.

It holds the same as the area diagrams above, so change both.

## Kinds and statuses

These are PostgreSQL [enumerated types](https://www.postgresql.org/docs/current/datatype-enum.html).

| Type | Values |
|---|---|
| `tag_kind` | `property`, `review` |
| `submission_status` | `pending`, `verified`, `rejected` |
| `barcode_status` | `pending`, `approved` |
| `report_reason` | `spam`, `offensive`, `not_about_beer` |
| `visibility` | `public`, `friends_only`, `private` |
| `collection_kind` | `rated_beers`, `wishlist`, `favorites`, `custom` |
| `shelf_kind` | `personal`, `group`, `return` |
| `expense_status` | `sending`, `sent` |
| `notification_type` | One for each notification in the specs (R-CAT-20, R-RAT-33, R-RAT-37, R-RAT-44, R-COL-38, R-SOC-35, R-SHF-53) |
| `push_topic` | `friends`, `reviews`, `collections`, `shelves`, `submissions`: the five switches (R-CAT-40). Each `notification_type` belongs to one. |

## Where the tables differ from the domain model

| Domain model | Tables | Why |
|---|---|---|
| User | `profiles`, `profile_details`, `account_settings`, and the email address in `auth.users` | Row Level Security hides whole rows, not columns. Everyone may see the username and avatar, only some the bio and country (R-ACC-35), and nobody else the visibility (R-SOC-04). |
| Admin | No table | The role is in `auth.users` ([ADR 0006](../../adr/0006-admin-role-and-localhost-backoffice.md)). History keeps the email address as text, so an entry outlives the account. |
| Unfinished account | No table | It is a row in `auth.users` without a profile (R-ACC-12). |
| Tags are on the review | `rating_tags` is on the rating | Approved tags stay when an account is deleted and the review isn't kept (R-RAT-46). |
| A review has the reason it is hidden | `hidden_reviews`, on the rating | It stays hidden if the review is removed and written again (R-RAT-43), and only the author and Admins may see the reason. |
| Report has a status | `settled_at` | It is open while this is empty. |
| Beer has average scores | `beer_scores` | A new rating then doesn't change the beer itself, so devices don't download it again. |
| Rated Beers has entries | A `collections` row, but no entries | They are exactly the beers the User rated (R-COL-02), so the server reads them from `ratings`. Android keeps a local copy after reading them. |
| Built-in collections have a name and visibility | Both empty | The app translates the name, and the visibility is the profile's (R-COL-17). |
| Purchase has a price | `price` and `price_units` | €10.00 for 6 cans is `10.00` and `6`, and €1.70 each is `1.70` and `1`. What was entered is kept (R-SHF-08), and the unit price stays right when units are removed. |
| Drink is shared by Users | `drink_people` and `people_count` | The number of people stays the same after an account is deleted (R-SHF-55). |

These are worked out when needed and not stored: units left, unit price, a drink's cost, averages per vessel or among friends, and how many people used a tag.

## Rules in the database

**Keys and unique indexes**
- Names of reference data are unique ignoring case and accents, and tag names across both kinds (R-CAT-04, R-BO-41).
- `beers (style_id, family_id)` refers to `styles (id, main_family_id)` and follows its changes. A beer's family is therefore always its style's main one, and moving a style moves its beers (R-CAT-02, R-BO-43).
- One approved row in `barcodes` for each number, and one pending row for each number and User (R-CAT-27, R-CAT-29).
- One personal Shelf for each User, one of each built-in collection, and one return Shelf for each User and group Shelf (R-SHF-01, R-COL-01, R-SHF-26).
- A custom collection's name is unique for its owner, ignoring case and accents (R-COL-06).
- One friend request between two Users, in either direction (R-SOC-12).
- One invitation for each person and collection or Shelf (R-COL-25, R-SHF-31). An expired one is replaced.
- One report for each review and User (R-RAT-39), and one suggestion of each name for each User.

**Checks on one row**
- Scores go from 0.5 to 5 in half steps (R-RAT-01).
- A rating has either a User, a tasting date and a date added, or only an anonymous key (R-RAT-46, R-RAT-47).
- ABV goes from 0 to 100, IBU from 0, and no range has its lower limit above its upper one.
- A purchase has 0 to 999 units. It is added with at least 1, and reaches 0 when all are removed. `price` is above 0, and is set only together with `price_units`.
- A drink has at least 1 unit and at least 1 person.
- `similar_styles` and `friendships` hold each pair once, with the lower ID first.
- Name, description and visibility are set only on the kinds of collection and Shelf that have them.

**Functions and triggers**, for rules that involve several rows
- Units drunk never exceed a purchase's units. The function locks the purchase first, so two people can't take the last bottle (NFR-23).
- Favorites holds at most 5 beers, all rated by the User (R-COL-04).
- At most 10 pending submissions, 10 suggested tags waiting and 10 tags on a review (R-CAT-22, R-RAT-34).
- Only property tags go on beers, and only review tags on ratings.
- A main brewery isn't also a collaborating one, and a verified beer has only verified breweries (R-CAT-09, R-CAT-13).
- A new account gets its details, settings, invite link, personal Shelf and three built-in collections at once (R-ACC-31).
- `currency_fixed` becomes true with the first price or returned beer, and stays true (R-SHF-04).

A like that was taken back keeps its row, with `taken_back_at` set. That is how Hoppd knows not to notify the author again (R-RAT-37).

Drinks get their `expense_id` before Splitwise is asked, while the expense is `sending`. They can't be changed or sent twice in the meantime (R-SHF-48, R-SHF-50).

## What deleting does

| When this is deleted | This goes too | This stays, without the reference | This prevents it |
|---|---|---|---|
| Reference data | A style's similar styles and other families | | Anything else that uses it (R-CAT-25) |
| Brewery | Its redirects | | Beers |
| Beer | Its collaborators, vessels, property tags, barcodes, scores and redirects | | Ratings, collection entries and purchases |
| Rating | Review, tags, likes, reports and hidden state | | |
| Collection | Entries, members and invitations | | |
| Shelf | Members, invitations, purchases, drinks, expenses and log | Its return Shelves | Members (R-SHF-40) |
| Profile | Details, settings, friendships, requests, likes, suggested tags, notifications, memberships, invitations, change IDs, Splitwise access | Everything whose User column is optional | |

Withdrawing a beer first deletes its ratings, collection entries and purchases, as the rules allow (R-CAT-21, R-SHF-07).

One function deletes an account, in one transaction (R-ACC-54). Before deleting the profile, it:
1. gives shared collections and Shelves their new owners, and deletes the others
2. deletes pending and rejected submissions, except those on a group Shelf
3. deletes reviews and pending barcode links, and replaces the User and dates on ratings with an anonymous key for each beer
4. deletes the notes on purchases the User added

## Assumptions to confirm

1. **A beer's lists travel with the beer** when syncing. ADR 0020 doesn't say how tables that only link two others are synced.
2. **Markers hold the primary key as text**, because some synced tables have a key of two columns. ADR 0020 says only "the record's ID".
3. **A notification doesn't keep the name** of who caused it. If that account is deleted, the notification stays without it.
4. **The version of the privacy policy a User saw** is saved with the account, so the notice appears once and not once per device (R-ACC-46).

## Open points

- **Columns some readers may not see.** Row Level Security can't hide a single column. `submitted_by` and `linked_by` have no `select` grant, and a rule on rows can still use them. These still need a [column privilege](https://supabase.com/docs/guides/database/postgres/column-level-security), a function or a table of their own:
  - `added_by` in a collection, which only its owner and members see (R-COL-13)
  - a pending beer on a group Shelf, where members see only its name, brewery and ABV (R-CAT-24)
- **Limits per hour** (NFR-06) may need a table. The numbers are set with each feature.
- **When an email address was verified** (R-ACC-61) isn't in the diagram. It belongs in `account_settings`.
- **Data from the existing app** isn't covered. The [migration](../../../.scratch/migration/spec.md) needs a record that accounts and ratings were moved (R-MIG-04).

## References

- [Domain model](../domain-model/domain-model.md) and [glossary](../../../GLOSSARY.md)
- Specs: [Accounts](../../requirements/accounts/README.md), [Catalog](../../requirements/catalog/README.md), [Ratings](../../requirements/ratings/README.md), [Collections](../../requirements/collections/README.md), [Social](../../requirements/social/README.md), [Shelves](../../requirements/shelves/README.md), [Backoffice](../../requirements/backoffice/README.md), [AI](../../requirements/ai/README.md)
- [Non-functional requirements](../../requirements/non-functional.md)
- ADRs: [0006](../../adr/0006-admin-role-and-localhost-backoffice.md), [0008](../../adr/0008-documentation-strategy.md), [0011](../../adr/0011-where-server-rules-run.md), [0012](../../adr/0012-storage-buckets.md), [0020](../../adr/0020-sync-protocol.md), [0021](../../adr/0021-push-notifications.md)
- [Crow's foot notation](https://en.wikipedia.org/wiki/Entity%E2%80%93relationship_model#Crow's_foot_notation)
- [draw.io](https://www.drawio.com/)
- PostgreSQL: [constraints](https://www.postgresql.org/docs/current/ddl-constraints.html), [enumerated types](https://www.postgresql.org/docs/current/datatype-enum.html), [generated columns](https://www.postgresql.org/docs/current/ddl-generated-columns.html)
- Supabase: [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security), [column-level security](https://supabase.com/docs/guides/database/postgres/column-level-security), [Vault](https://supabase.com/docs/guides/database/vault)
