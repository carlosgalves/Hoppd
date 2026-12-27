# 0020: Sync protocol

- **Status:** Accepted
- **Date:** 2026-12-25
- **Amended:** 2026-12-26 (reviews have no photos; two changes at once are tested outside pgTAP)
- **Decision owner:** Maintainer
- **Amends:** [ADR 0011](0011-where-server-rules-run.md), on which saves go straight to a table

## Context

[ADR 0009](0009-offline-first-and-realtime.md) decides what works offline and who wins a conflict. It leaves two problems to solve, and both shape the database:

- **Sending:** a change must be applied once, however often it is sent. ADR 0011 originally let a client write any single row straight to its table. There, an old edit sent again after a lost answer could overwrite a newer one.
- **Receiving:** asking for "everything since 14:05" can miss a change that began before 14:05 and was still being saved at that moment.

## Decision

### Sending
- **Every save that works offline goes through a database function**, one for each kind of action, such as recording a drink. The web uses the same functions. Saves that always need a connection follow the other rules of ADR 0011.
- Each call carries a **change ID** made on the device. The function stores that ID in the same transaction as the change. If the ID is already there, it changes nothing and answers that the change was accepted.
- A refusal isn't stored, so a repeat is checked again. A change that the User corrects gets a new ID.
- On the web, trying again after a failure uses the same change ID (NFR-24).
- **New records get their ID on the device**, so later changes can refer to them before they are sent.
- **An edit sends only the details that changed**, so different details of one record are both kept.
- Changes are sent one at a time, in order. A lost connection stops the list. A refusal holds back only the changes that depend on it.
- Images are uploaded first, under a name chosen once. If the file is missing when its change arrives, the device uploads it again.

### Receiving
- Every synced table has a column with the **ID of the last transaction that changed the row**, set by a trigger. It is Postgres's 64-bit [transaction ID](https://www.postgresql.org/docs/current/functions-info.html), which never starts again from zero within one database.
- The device keeps a **position**. It asks one database function for everything changed at or after it, and gets the records, the deletions and a new position.
- The new position is the lowest transaction ID still in progress, read **before** the records. Everything below it had finished, so nothing is missed. Some records may arrive twice, which is harmless.
- The device saves the new position only once everything before it is stored. A download that was cut off is asked for again.
- **Deletions** are markers with the record's ID, the Shelf, collection or User it belonged to, and the transaction ID. A record that stops being visible, such as a verified beer that is rejected, also gets one. The device applies deletions before records, so whoever may still see it keeps it.
- **Shelves and collections:** the device sends the IDs of those it holds. The server answers with which ones to remove, and sends any new one in full, because joining a Shelf doesn't change the rows already on it.
- The function runs with the caller's rights, so Row Level Security decides what is sent.

### Downloading everything again
The device does this, **keeping its unsent changes**, when:
- its position is older than the newest marker already cleaned up (after 60 days, ADR 0009)
- the server's **database ID** isn't the one it knows. This random ID is replaced whenever a backup is restored.

Transaction IDs mean nothing in another database, so a restore also sets that column again on every row.

### On the device
- A sync sends first, then receives. Only one runs at a time, whether the app or a background task started it.
- Unsent changes stay on top of what is received. Once a change is refused, the server's version shows.

## Consequences

- Each synced table needs the column, an index on it and two triggers, one for changes and one for deletions. CI checks that none is missing.
- The triggers also catch changes made by the Backoffice, scheduled jobs and migrations. A migration that rewrites a whole table makes every device download it again.
- Each offline action needs its own function and [pgTAP](https://supabase.com/docs/guides/local-development/testing/overview) tests, including the same change sent twice. Two at once are tested from outside the database, because pgTAP uses a single connection ([testing strategy](../engineering/testing-strategy.md)).
- Change IDs are kept until the account is deleted, because a phone can hold unsent changes for any length of time. At this scale they take little space.
- The restore steps ([0013](0013-backups.md)) gain two: a new database ID, and setting the transaction column again.
- Functions must keep accepting calls from the oldest supported Android version ([0016](0016-versioning-and-changelog.md)).

## To check while building

- Whether transaction IDs continue after Supabase pauses and resumes a free project, or upgrades Postgres. If not, both need the same two steps as a restore.
- How long the first download takes with 2,000 beers, and whether it has to be split into parts.

## Alternatives considered

- **Time of last change:** simple, but misses changes that were being saved during a sync. Asking again for the last few minutes makes that rarer, not impossible.
- **A counter that goes up with each change:** has the same gap, because a lower number can be saved after a higher one.
- **One function that accepts any change:** fewer functions, but it would have to repeat every rule and permission inside itself.
- **Direct table writes with a change ID column:** remembers only the last change to each row, so an older repeat isn't recognised.
- **[PowerSync](https://www.powersync.com/):** already rejected in ADR 0009.

## References

- [PostgreSQL: transaction ID and snapshot functions](https://www.postgresql.org/docs/current/functions-info.html)
- [Supabase: database functions](https://supabase.com/docs/guides/database/functions) and [testing](https://supabase.com/docs/guides/local-development/testing/overview)
- [Flutter: offline-first support](https://docs.flutter.dev/app-architecture/design-patterns/offline-first)
- [Non-functional requirements](../requirements/non-functional.md): NFR-22 to NFR-24, NFR-36 and NFR-37
