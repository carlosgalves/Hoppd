# 0009: Offline-first on Android, with realtime updates

- **Status:** Accepted
- **Date:** 2026-12-24
- **Amended:** 2026-12-25 (blocking other Users was removed); 2026-12-26 (discarding a refused change also discards those that depend on it; one size of each image; reviews have no photos)
- **Decision owner:** Maintainer
- **Supersedes:** draft ADR-006 (not published)

## Context

People use Hoppd in bars and cellars, where signal is poor. They also share Shelves and collections, where one person's change should soon reach the others. The capability specs leave what works offline to this ADR.

## Decision

### Web
The web app needs a connection. It reads from and saves to the server directly, stores no data for offline use, and has no unsent changes. If a save fails, it says so, keeps what was entered and offers to try again. Realtime works there too: a signal makes it fetch the data again.

Everything below about the device, unsent changes and syncing is about **Android**, and would apply to iOS if it is ever built.

### The device comes first
- **Screens read only from a database on the device.** Syncing fills it in the background, so a screen never waits for the network to show what is already there.
- **Saving writes to the device first**, together with an entry in a list of unsent changes. The User carries on at once. Unsent changes are marked, and nobody else sees them yet.
- The database is kept between uses, so the app also opens without a connection.
- The server still decides. What the device shows is provisional until the server accepts it.

### What works offline

| | Without a connection |
|---|---|
| **Read** | All verified beers and breweries, with search, filters and known barcodes; the User's own ratings, reviews, submissions, collections, Shelves and notifications |
| **Save** | Ratings and reviews, submissions with their images, beers in collections, creating and editing collections and Shelves, and a Shelf's purchases, drinks and removals |
| **Needs a connection** | Signing up or in, account and privacy settings, friends, invitations, members and permissions, handing over or deleting something shared, other people's profiles and reviews, scores and filters based on friends, likes and reports, Open Food Facts, Splitwise, export and account deletion |

The last group changes who can see or do something, depends on an outside service, or shows what others may have hidden since.

Images are kept once seen, up to 200 MB.

### Sending changes
- Changes are sent in the order they were made. Each has an ID made on the device, so the server applies it **once**, however often it is sent.
- They are sent when the connection returns, when the app opens, and in the background when Android allows it.
- **Permissions and limits are checked when the change arrives**, not when it was made (R-SHF-38, R-COL-34).

| Conflict | What happens |
|---|---|
| Two people add something | Both are kept |
| The same detail was changed twice | The last to arrive wins. Different details of the same record are both kept. |
| A drink or removal needs more units than are left | Refused |
| The record was deleted, or the User may no longer change it | Refused |

- **A refused change is never dropped silently.** It moves to a "Couldn't be saved" list with the reason, where the User can correct it, send it again or discard it. Changes that depend on it wait with it.
- **Discarding a refused change also discards the changes that depend on it**, because they can't be saved without it. Hoppd first lists them and asks the User to confirm. For example, discarding a refused purchase also discards the drinks recorded from it.

### Receiving changes
- The device asks the server for what changed since its last sync. Deletions are remembered on the server for 60 days, by ID only. After a longer gap, the device downloads everything again.
- Each sync also checks which Shelves and collections the User can still see, and removes the others from the device.

### Realtime
- [Supabase Realtime](https://supabase.com/docs/guides/realtime) tells open apps **that** something changed, not **what**. The app then syncs, or on the web fetches again, under the normal security rules.
- It uses [Broadcast](https://supabase.com/docs/guides/realtime/subscribing-to-database-changes) from database triggers, on private channels:

| Channel | Signals a change in |
|---|---|
| One per group Shelf, for its members | Purchases, drinks, removals, details, members and permissions |
| One per collection with members, for its members | Beers, details, members and permissions |
| One per User | Notifications, friendships, submissions, invitations, and what they changed on another device |

- **Not in realtime:** the Catalog, averages, other people's ratings and reviews, and the Backoffice. The Catalog and averages sync when the app opens or is returned to, every 15 minutes while it stays open, when a beer's or brewery's own page opens, and when the User refreshes. The web fetches the latest whenever a page opens.
- Realtime is used only while the app is on screen. Push covers the rest.
- **Hoppd never relies on it.** A missed signal is made up by the next sync.

### Privacy on the device
- The database belongs to one account. It is deleted on sign-out (R-ACC-27), when the server says that the session or account is gone, and after 30 days without a sync, except for unsent changes.
- Signing out with unsent changes warns that they will be lost, and offers to send them first if there is a connection.
- The database and the session are left out of [Android's automatic backup](https://developer.android.com/identity/data/autobackup).

## Consequences

- This is the most complex part of the app. It is built once, as a shared package, before the first Android feature that saves something.
- **Each feature's Data layer has two versions:** one that works through the device's database, for Android, and one that talks to the server, for the web. Domain and screens are shared. Rules such as Catalog search and filters exist on both the device and the server, and the same tests must pass on both.
- Two members offline can both record drinking the last bottle. The second to connect is told that it couldn't be saved.
- A phone that stays offline can show a Shelf the User was removed from for up to 30 days.
- The first sync downloads the whole Catalog, an estimated few MB of text for 2,000 beers.
- The free plan allows [200 connections and 100 messages a second](https://supabase.com/docs/guides/realtime/limits), and [2 million messages a month](https://supabase.com/docs/guides/realtime/pricing), far more than 20 Users need.
- Signing out has to deal with unsent changes ([UC-ACC-08](../requirements/accounts/use-cases/UC-ACC-08-sign-out.md)). The Backoffice stays online only.

How changes are sent and received without missing or repeating any is in [ADR 0020](0020-sync-protocol.md).

## To check while building

- How often Android lets the app sync in the background.

## Alternatives considered

- Reading offline and saving online: simpler, but nothing could be recorded where signal is poor.
- [Listening to tables directly](https://supabase.com/docs/guides/realtime/postgres-changes): less setup, but Supabase recommends Broadcast for scale and security, and can't apply security rules to deletions.
- Sending the changed data in the signal: quicker by one request, but [permission is checked on joining a channel](https://supabase.com/docs/guides/realtime/authorization), so a removed member might still receive content.
- A sync service such as [PowerSync](https://www.powersync.com/): less code to write, but another outside service that holds the data.
- Offline-first on the web too: not needed. It would download the whole Catalog into the browser and leave private data in shared ones.

## References

- [Flutter: offline-first support](https://docs.flutter.dev/app-architecture/design-patterns/offline-first)
- Supabase Realtime: [database changes](https://supabase.com/docs/guides/realtime/subscribing-to-database-changes), [authorization](https://supabase.com/docs/guides/realtime/authorization), [limits](https://supabase.com/docs/guides/realtime/limits) and [pricing](https://supabase.com/docs/guides/realtime/pricing)
- [Android automatic backup](https://developer.android.com/identity/data/autobackup)
- [Accounts spec](../requirements/accounts/README.md), [collections spec](../requirements/collections/README.md) and [shelves spec](../requirements/shelves/README.md)
