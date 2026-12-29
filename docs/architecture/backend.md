# Backend

Status: Draft (2026-12-29). Local Supabase has profiles, the Catalog, the History tables, ratings and the applied changes. Other tables, most functions and most Edge Functions are still to be written. Once they exist, the code in `supabase/` is right, and this explains what it is meant to do.

How the apps use the server, who can read and change what, and what each Edge Function does. The server is one [Supabase](https://supabase.com/docs) project, shown in the [overview](overview.md). The tables are in the [ERD](../domain/erd/erd.md), and the [specs](../requirements/) win if they differ from this. Terms follow the [glossary](../../GLOSSARY.md).

## Which way in

[ADR 0011](../adr/0011-where-server-rules-run.md) decides where a rule goes. In practice:

| What the app does | How | Example |
|---|---|---|
| Reads | Tables through the Data API, or a database function when the reader may see only part of it | A beer; a pending beer on a group Shelf |
| Changes one row of its own, with a connection | The table | Bio, profile visibility |
| Changes anything else | A database function | Recording a drink, verifying a beer |
| Needs a secret or an outside service | An Edge Function | Send to Splitwise |
| Uploads or opens an image | Storage | Avatar |
| Hears that something changed | Realtime | Another member recorded a drink |
| Signs in, links Google, changes a password | Supabase Auth | |

## Who is calling

Supabase has only two [roles](https://supabase.com/docs/guides/api/securing-your-api) for the apps: `anon` without a session and `authenticated` with one. Hoppd needs more, so the security rules tell them apart:

| Caller | How it is recognised | Can do |
|---|---|---|
| **Visitor** | `anon` | Read what is public |
| **Unfinished account** | `authenticated`, without a profile | The same as a visitor, and finish or cancel signing up (R-ACC-12) |
| **User** | `authenticated`, with a profile | What the tables below say |
| **Admin** | The role in `app_metadata`, which only the server can change ([ADR 0006](../adr/0006-admin-role-and-localhost-backoffice.md)) | Backoffice only, never what a User does |
| **Server** | The secret key, held by Edge Functions and scheduled jobs | Everything, so the function has to check the caller |

Being signed in is therefore never enough by itself: every rule for Users also asks for a profile.

## Tables

- Every table has Row Level Security on. An app gets only the [grants](https://supabase.com/docs/guides/api/securing-your-api) listed here, and CI fails if a table has no policy ([ADR 0011](../adr/0011-where-server-rules-run.md)).
- Travelling tables, such as `beer_vessels` or `drink_people`, follow the record they belong to ([list](../domain/erd/erd.md#synced-tables)). The exception is `rating_suggested_tags`: only the person who suggested the tag reads it (R-RAT-30).
- "Visible" profiles, reviews and collections are those that [R-SOC-02](../requirements/social/README.md), [R-RAT-25](../requirements/ratings/README.md) and [R-COL-19](../requirements/collections/README.md) allow the caller to see.

### Who can read

| Tables | Who reads which rows |
|---|---|
| `countries`, `families`, `styles`, `vessels`, `tags`, `beer_scores`, `beer_redirects`, `brewery_redirects` | Everyone. Scores exist only for verified beers. |
| `beers`, `breweries` | Verified: everyone. Pending and rejected: the submitter and Admins. |
| `barcodes` | Approved: everyone. Pending: who linked it, and Admins. |
| `ratings` | The author. For verified beers, also whoever may see the author's full profile. Anonymised ones: nobody. |
| `reviews` | As the rating. A hidden one: only its author. |
| `hidden_reviews` | The author |
| `suggested_tags` | Who suggested it |
| `review_likes` | The person who liked, and the review's author |
| `profiles` | Any User. Visitors: only public profiles; others through a function, by ID (R-SOC-04). |
| `profile_details` | Whoever may see the full profile |
| `account_settings`, `push_opt_outs`, `invite_links`, `notifications` | Their User |
| `friendships`, `friend_requests` | The two people in them |
| `collections`, `collection_entries` | Whoever may see the collection. A pending beer's entry: only its submitter (R-COL-10). |
| `collection_members` | The owner and members (R-COL-13) |
| `collection_invitations`, `shelf_invitations` | The invited person, the sender and the owner |
| `shelves`, `shelf_members`, `purchases`, `drinks`, `splitwise_expenses`, `removal_log_entries` | The owner and members |
| `history_entries`, `history_items` | Admins |
| `review_reports`, `splitwise_accounts`, `push_registrations`, `push_queue`, `applied_changes`, `deletion_markers`, `sync_state`, `files_to_delete` | Nobody. Only functions use them. |

Admins read reported and hidden reviews, and what waits in the queues, through functions. These give only what R-BO-06 allows, and never say who reported a review.

### What a rule on rows can't hide

Row Level Security hides rows, not columns. These columns get no grant, and a function answers instead:

| Hidden | Function gives |
|---|---|
| `submitted_by`, `linked_by` | Whether it is the caller's own. To Admins, the username while it is pending. |
| `added_by` in a collection | The name, to the owner and members only (R-COL-13) |
| A pending or rejected beer on a Shelf | Its name, brewery and ABV, to the Shelf's members (R-CAT-24) |

Functions also give the numbers that count people the caller can't see: averages per vessel, how many people used a tag, and how many likes a review has (R-RAT-24, R-RAT-27, R-RAT-36). They return totals, never names.

### What apps change directly

Only these, and only the caller's own rows:

| Table | What |
|---|---|
| `profiles` | Username and avatar. The database refuses reserved names (R-ACC-32). |
| `profile_details` | Bio and country |
| `account_settings` | Profile visibility, and the privacy policy version seen |
| `push_opt_outs` | Turn one of the five push switches (R-CAT-40) off or on |
| `notifications` | `read_at` |

Everything else is written by functions.

## Database functions

They are called as `POST /rest/v1/rpc/<name>`. These are the groups; the exact list is in the migrations.

| Group | Does | Who |
|---|---|---|
| **Offline saves** | One for each kind of change that works offline ([ADR 0009](../adr/0009-offline-first-and-realtime.md)). Each takes a change ID and is applied once. | User |
| **Sync** | Gives what changed since a position ([ADR 0020](../adr/0020-sync-protocol.md)) | User |
| **Online actions** | Friends, invitations, members, permissions, handing over, likes, reports, push registrations, unlinking Splitwise | User |
| **Reading** | Search, filters, averages, and what the section above lists | Everyone, or as the spec says |
| **Account** | Whether a username is free; finishing an account started with Google; the data for an export | Visitor, unfinished account, User |
| **Backoffice** | Queues, totals, decisions, edits, merges, import and reference data. Each change [writes its History entry](#recording-the-history) in the same transaction. | Admin |

- **Rights:** functions that only read run with the caller's rights where they can. Functions that write run with the owner's rights, because apps have no grant to write those tables. They check the caller first and set a fixed `search_path`.
- **Permission to call** is taken away from everyone by default and given function by function. Postgres [gives it to everyone](https://supabase.com/docs/guides/api/securing-your-api) otherwise.
- **Changed by someone else:** Backoffice changes send the `updated_at` the Admin saw. If it no longer matches, nothing is saved (R-BO-12, R-BO-53).
- **The export** is a function and not an Edge Function. It returns the JSON, and the app adds the images and makes the ZIP file. An Edge Function has only [2 seconds of processor time](https://supabase.com/docs/guides/functions/limits), too little to compress many images.

### Recording the History

A Backoffice function that changes something calls `record_history` in the same transaction, so the change and its entry are saved together or not at all (R-BO-49, NFR-22):

```sql
perform public.record_history(
  'edited',
  jsonb_build_array(jsonb_build_object(
    'item_type', 'beer',
    'item_id', p_beer_id,
    'item_name', v_name,
    'changes', jsonb_build_object(
      'abv', jsonb_build_object('before', v_abv_before, 'after', p_abv)
    )
  )),
  p_reason
);
```

- **The function that calls it runs with the owner's rights**, and checks the Admin role itself before changing anything. Nobody can call `record_history` through the API, not even an Admin.
- **Action:** a code in `snake_case`, such as `added`, `edited` or `merged`. The Backoffice turns it into words.
- **Items:** one call for each action, with everything it affected, in the order to show (R-BO-52). Without items, the list is `[]`. `null` is refused, because `jsonb_agg` gives it when it finds no rows.
- **Kinds of item:** `beer`, `brewery`, `family`, `style`, `property_tag`, `review_tag`, `vessel`, `country`, `barcode` and `review`. The name of a review is its beer's.
- **`changes`** is optional and has only the details that changed, each with `before` and `after`. For something added, `before` is null; for something deleted, `after` is null.
- **Reason:** optional. A blank one is saved as none.
- **The email address and the time** can't be passed in. They come from the caller's account and the transaction.
- **Refused, and the change with it:** a caller who isn't an Admin (`not_found`), and changes in another format, or with a detail named `submitted_by`, `linked_by`, `username`, `body`, `text` or `review_text` at any depth (`invalid_request`, R-BO-51). This is only a safety net: it can't recognise a username inside a name or a reason.
- **If nothing changed**, don't call it. Only the function that makes the change knows.

## Errors

The server sends codes, never text for the User ([ADR 0015](../adr/0015-error-handling.md)). Edge Functions answer with JSON like this, and database functions put the same code in the `message` of [PostgREST's error](https://docs.postgrest.org/en/stable/references/errors.html):

```json
{ "code": "limit_reached", "details": { "limit": 10 } }
```

| Status | Code | Failure in the app |
|---|---|---|
| 400 | `invalid_request` | Unexpected: the app sent something it shouldn't |
| 401 | `signed_out` | Signed out |
| 404 | `not_found` | Not found **or** not allowed. The server never says which. |
| 409 | `changed` | Changed by someone else |
| 422 | A code for the rule, such as `username_taken`. `rate_beer` has `score_not_allowed`, `tasted_on_in_future` and `vessel_not_found`. | Breaks a rule |
| 429 | `too_many_attempts`, `limit_reached` | Limit reached |
| 502 | `service_failed` | Outside service failed |
| 503 | `turned_off` | Temporarily unavailable, by a switch ([ADR 0018](../adr/0018-no-feature-flag-service.md)) |
| 500 | `unexpected` | Unexpected, with a `reference` that is also in Sentry |

Any function can answer with 400, 429 or 500, so the sections below don't repeat them.

## Edge Functions

They are called as `POST /functions/v1/<name>` with JSON, unless stated otherwise. They run on [Deno](https://supabase.com/docs/guides/functions).

| Function | Called by | Needs |
|---|---|---|
| [`sign_up`](#sign_up) | Visitor | Turnstile secret |
| [`delete_account`](#delete_account) | User, unfinished account, Admin | |
| [`send_push`](#send_push) | Server | FCM key |
| [`splitwise`](#splitwise) | User | Splitwise client ID and secret, and a key to sign `state` |
| [`look_up_barcode`](#look_up_barcode) | Everyone | |
| [`ai_suggest`](#ai_suggest) | Admin | AI provider key |
| [`delete_files`](#delete_files) | Server | |
| [`health`](#health) | Uptime monitor | |

**For all of them:**
- "User" and "Admin" mean that the function checks the session, and then the profile or the Admin role. "Server" means the [secret key](https://supabase.com/docs/guides/functions/auth), which no app has.
- Secrets are [Supabase secrets](https://supabase.com/docs/guides/functions/secrets). They are never in the database or in an answer.
- Browsers may call them only from the web app's address and the Backoffice's `localhost`. That protects nothing by itself, because other programs ignore it.
- Requests are limited per hour for each account, or for each address without one (NFR-06).
- Logs follow the "never sent" list of [ADR 0014](../adr/0014-error-monitoring-with-sentry.md).

### `sign_up`

Creates an account with email (UC-ACC-01).

| | |
|---|---|
| **Request** | `email`, `password`, `username`, `is_adult`, `platform` (`web` or `android`), and `turnstile_token` on the web |
| **Answer** | 201, empty. The app then signs in with the same email address and password. |
| **Errors** | 422 `email_taken`, `username_taken`, `username_not_allowed`, `password_not_allowed`, `not_adult`, `captcha_failed`; 502 if Turnstile doesn't answer |

1. On the web, it [checks the token with Turnstile](https://developers.cloudflare.com/turnstile/get-started/server-side-validation/). A token works once and for 5 minutes, so another try needs a new one.
2. It creates the account in Supabase Auth. A trigger creates the profile and everything in R-ACC-31 in the same transaction, so there is never an account without them.
3. It sends the code that verifies the address (R-ACC-61). If that fails, the account stays and the answer is still 201.

**Repeating it** answers `email_taken`. After a lost answer, the app first tries to sign in, in case the account was made.

**Going around it:** Supabase Auth has its own sign-up address, which anyone can call. A [hook before a user is created](https://supabase.com/docs/guides/auth/auth-hooks/before-user-created-hook) refuses email accounts that didn't come through this function. A bot that says it is the Android app still avoids the CAPTCHA, a risk [already accepted](../requirements/accounts/README.md#to-check-while-building).

### `delete_account`

Deletes an account at once (UC-ACC-16, UC-BO-21), or cancels an unfinished one.

| | |
|---|---|
| **Request, User** | `username`, and `new_owners`: a list of `shelf_id` and `user_id` |
| **Request, unfinished account** | Empty |
| **Request, Admin** | `user_id`, `username` and `reason` |
| **Answer** | 204 |
| **Errors** | 401; 404 for an Admin, if there is no such User; 422 `username_mismatch`, `reason_has_username` |

- The account comes from the session. Only an Admin can name another one.
- One database function does everything in one transaction, [in this order](../domain/erd/erd.md#what-deleting-does), including the row in `auth.users` and the Splitwise token. If anything fails, nothing is deleted (R-ACC-54).
- A chosen owner who has left is replaced by the longest-standing member, without an error.
- Images are only listed for deletion, and [`delete_files`](#delete_files) removes them.
- **Repeating it** as the User answers 401, because the account is gone. The app treats that as done.

### `send_push`

Sends push for notifications that are waiting. See [Push](#push).

| | |
|---|---|
| **Request** | `notification_id`, or empty for all that are waiting |
| **Answer** | 200 with `sent`, `failed` and `given_up`, as numbers |

**Repeating it** can send a push twice. The device shows it once, because both have the same notification ID.

### `splitwise`

Links Splitwise, and sends or undoes an expense. One function with an `action`, because all of them share the token and the error handling. Unlinking needs nothing from Splitwise, so it is a database function.

| `action` | Request | Answer |
|---|---|---|
| `start_link` | | `url` to open at Splitwise |
| `finish_link` | `code`, `state` | 204 |
| `preview` | `shelf_id`, `language` | `drinks`, `shares`, `by_hand`, `total`, `currency`, `name`, `notes`, `fingerprint` |
| `send` | `expense_id`, `shelf_id`, `language`, `fingerprint`, `shares` | `status`: `sent` or `unknown`, and the amounts |
| `check` | `expense_id` | `status`: `sent`, `not_sent` or `unknown` |
| `undo` | `expense_id` | 204 |

| Error | When |
|---|---|
| 404 `not_found` | The Shelf or expense isn't there, or the caller can't use it |
| 409 `changed` | The fingerprint no longer matches: a drink, price or link changed (UC-SHF-19, 5a) |
| 422 `not_linked` | Splitwise isn't linked, or access no longer works |
| 422 `link_failed` | The code or `state` isn't valid |
| 422 `nothing_to_send`, `invalid_shares` | Nobody to charge; or shares that don't fit R-SHF-47 |
| 429 `splitwise_daily_limit` | Splitwise's own daily limit |
| 502 `service_failed` | Splitwise refused or doesn't answer. For `send`, only when it is certain that nothing was made. |
| 503 `turned_off` | The switch is off |

**Linking** uses [OAuth 2](https://dev.splitwise.com/) with an authorization code. Splitwise returns the person to a page of the app, which calls `finish_link` with their session. `state` is signed, holds the User's ID and expires after 10 minutes, so nobody can link their Splitwise to someone else's account. The token goes to [Supabase Vault](https://supabase.com/docs/guides/database/vault), and no app ever receives it.

**Sending** must never make two expenses (R-SHF-50), and Splitwise has no way to repeat a request safely:

```mermaid
sequenceDiagram
    participant App
    participant F as splitwise
    participant DB as Postgres
    participant S as Splitwise
    App->>F: send, with an expense ID made on the device
    F->>DB: Check fingerprint, reserve the drinks (sending)
    F->>S: Create the expense, with that ID in its notes
    alt Confirmed
        S-->>F: Expense
        F->>DB: Mark as sent
        F-->>App: sent
    else Refused
        S-->>F: Error
        F->>DB: Release the drinks
        F-->>App: Error
    else No answer
        F->>S: Look for that ID among recent expenses
        F-->>App: sent, an error, or unknown
    end
```

- While the state is `unknown`, the drinks stay reserved, and the app offers only `check`.
- **Repeating `send`** with the same `expense_id` never makes another expense. If it was sent, the answer is `sent`. If it isn't certain, it does the same as `check`.
- Splitwise can answer 200 and still have failed, so `errors` and `success` are always read.
- The expense's name and notes are written here, by the same code for `preview` and `send`, so the User sends exactly what they saw. This is the one text the server writes in the User's language, because it is read outside Hoppd.
- `undo` deletes the expense at Splitwise and then reopens the drinks. An expense that is already deleted counts as success (R-SHF-49).

### `look_up_barcode`

Asks [Open Food Facts](https://openfoodfacts.github.io/openfoodfacts-server/api/) for the name of a product (R-CAT-31).

| | |
|---|---|
| **Request** | `number`: an EAN-13, EAN-8, UPC-A or UPC-E barcode with a valid check digit |
| **Answer** | `name`, or `null` if it isn't known |
| **Errors** | 422 `invalid_barcode`; 502; 503 `turned_off` |

Only the digits are sent on, and nothing is stored. It can be repeated freely.

### `ai_suggest`

Suggests details to an Admin ([AI spec](../requirements/ai/README.md)). The provider isn't chosen, so this describes only what the Backoffice sees.

| `task` | Request | Answer |
|---|---|---|
| `find` | `kind` (`beer` or `brewery`), `name`, `brewery_name` | `matches` to choose from (R-AI-13) |
| `fill_in` | The same, and the chosen `match` | `suggestions`, `not_found`, `image_pages` |
| `read_label` | `image`, without hidden data | `suggestions`, `not_found` |
| `draft_description` | `text`, `from`, `to` | `suggestions` |

- A suggestion has a `field`, a `value` and its `source`. Values from the Catalog are IDs.
- **The answer is checked before it is passed on.** A value the Catalog doesn't allow, or one without a source, is dropped (R-AI-08, R-AI-11). What AI read is never treated as an instruction (R-AI-16).
- **Errors:** 404 if the caller isn't an Admin; 429 `allowance_used`, with `renews_on` if known; 502. Without a key, 503 `turned_off`.
- Nothing is stored or logged. Repeating it asks the provider again and uses more of the allowance.

### `delete_files`

Deletes the images listed in `files_to_delete`, and any file that no row uses ([ADR 0012](../adr/0012-storage-buckets.md)). It is an Edge Function because files have to be deleted [through the Storage API](https://supabase.com/docs/guides/storage/management/delete-objects): deleting them with SQL leaves them behind.

| | |
|---|---|
| **Request** | Empty |
| **Answer** | 200 with `deleted` and `failed`, as numbers |

A file that no row uses is deleted only once it is a day old, because images are uploaded before the change that needs them. Repeating it is harmless.

### `health`

`GET`, for the uptime monitor. It reads one row from the database and answers 200, or 503 if it can't. It says nothing else.

## Storage

[ADR 0012](../adr/0012-storage-buckets.md) decides the buckets, folders, size and names. The [policies](https://supabase.com/docs/guides/storage/security/access-control) are:

| Bucket | Folders | Upload | Open |
|---|---|---|---|
| `catalog` (public) | `beers/`, `breweries/` | Admins | Everyone |
| `submissions` | `<user_id>/beers/`, `<user_id>/breweries/` | Users, to their own folder; Admins, to any | The submitter and Admins |
| `avatars` | `<user_id>/` | Users, to their own folder | Everyone |

- **Names** are `<random>.webp`. The row stores only `<random>`: its table, status and User give the bucket and folder.
- **An Admin who changes a submission's image** uploads the new one to the submitter's folder, not their own.
- **Deleting an account** also deletes the images of its unverified beers and breweries that stay because of a group Shelf (R-CAT-23). Otherwise they would remain in a folder with the deleted account's ID.
- **Nobody can list files**, change one or delete one. A new image gets a new name, and the old one goes to `files_to_delete`.
- **An uploaded file does nothing by itself.** The function that saves the change checks that the file exists, and that it is in the caller's folder. For an Admin, it checks that it is in the folder the row gives.
- **Verifying a submission:** a database function can't move files. The Backoffice first copies the image from `submissions/<user_id>/beers/` or `breweries/` to the same folder in `catalog`, under the same name. It then calls the function that verifies. That function refuses if the copy is missing, and lists the old file for deletion. If verifying fails, the copy is a file no row uses, and is cleaned up.

## Realtime

What each channel signals is in [ADR 0009](../adr/0009-offline-first-and-realtime.md#realtime).

| Channel | Who can join |
|---|---|
| `shelf:<id>` | The group Shelf's owner and members |
| `collection:<id>` | The collection's owner and members |
| `user:<id>` | That User |

- Channels are private and only the database sends on them. "Allow public access" is off.
- A message holds only which kind of thing changed.
- **[Access is checked when joining](https://supabase.com/docs/guides/realtime/authorization)**, not for each message. Someone removed from a Shelf can go on hearing that something changed until they reconnect or their session renews. They can't read what.

## Push

The decision, and what a device does with a push, are in [ADR 0021](../adr/0021-push-notifications.md). On the server:

```mermaid
flowchart TD
    Change[A change notifies someone] --> Row[Notification and queue row,<br>in the same transaction]
    Row --> Now[send_push is called at once]
    Job[Every 5 minutes] --> Waiting[All that are waiting]
    Now --> Check{Its switch on,<br>and a device registered?}
    Waiting --> Check
    Check -->|No| Done[Leaves the queue]
    Check -->|Yes| FCM[Sent to each device]
    FCM -->|Accepted| Done
    FCM -->|Token no longer valid| Gone[Registration deleted]
    Gone --> Done
    FCM -->|Failed| Wait{Older than 24 hours?}
    Wait -->|No| Waiting
    Wait -->|Yes| Done
```

- The trigger calls `send_push` with [`pg_net`](https://supabase.com/docs/guides/database/extensions/pg_net), which sends only after the transaction is saved. A slow or failing push never delays or undoes the change.
- A message to [FCM](https://firebase.google.com/docs/cloud-messaging/send/v1-api) holds `type`, `notification_id` and `registration_id`, and nothing else.
- If one of several devices fails, the next try goes to all of them. The others replace the push they already have.

## Scheduled jobs

[Supabase Cron](https://supabase.com/docs/guides/cron) runs them inside Postgres:

| Job | When | Does |
|---|---|---|
| Push | Every 5 minutes | Calls `send_push` for what is waiting |
| Files | Daily | Calls `delete_files` |
| Unfinished accounts | Daily | Deletes those older than 30 days (R-ACC-12) |
| Clean-up | Daily | Deletes expired invitations, markers older than 60 days, registrations not confirmed for 60 days, and old rate-limit counts |

The backup is not here: it runs in GitHub Actions ([ADR 0013](../adr/0013-backups.md)).

## Assumptions to confirm

1. **Most writes go through functions with the owner's rights.** ADR 0011 says that functions run with the caller's rights, except when one needs more. With the caller's rights, apps would also need permission to write those tables directly, and could skip the function.
2. **The app makes the export's ZIP file**, not the server.
3. **`delete_files` is a new Edge Function.** ADR 0012 has only "a daily job".
4. **The Backoffice copies the image** when a submission is verified.
5. **Splitwise preview, sending and the expense's text are on the server**, so that what is sent is what was shown.
6. **Rate limits without an account count a scrambled IP address**, deleted within a day. The privacy policy has to say so.
7. **Visitors can't list profiles that aren't public**, even by calling the API directly. They get the username and avatar only with the profile's link.

## Open points

- **Two tables are missing from the [ERD](../domain/erd/erd.md):** one for the switches and the minimum version ([ADR 0016](../adr/0016-versioning-and-changelog.md), [0018](../adr/0018-no-feature-flag-service.md)), and one that counts requests for the limits per hour.
- **The limits per hour** are set with each feature (NFR-06).
- **The AI provider**, and with it what `ai_suggest` needs.

## To check while building

- Whether the hook before a user is created also runs for accounts that `sign_up` makes, and how it recognises them.
- Whether a database function may delete from `auth.users`. If not, deleting an account can't be one transaction, and R-ACC-54 needs another way.
- Row Level Security rules can use a column that the caller has no grant for, such as `submitted_by`. The Catalog tables grant `select` column by column, without that column.
- Whether Splitwise tokens expire, and what `delete_expense` answers for an expense that is already deleted.
- What the [Splitwise checks in the Shelves spec](../requirements/shelves/README.md#to-check-while-building) show.

## References

- ADRs [0003](../adr/0003-supabase-backend.md), [0006](../adr/0006-admin-role-and-localhost-backoffice.md), [0009](../adr/0009-offline-first-and-realtime.md), [0011](../adr/0011-where-server-rules-run.md), [0012](../adr/0012-storage-buckets.md), [0015](../adr/0015-error-handling.md), [0018](../adr/0018-no-feature-flag-service.md), [0020](../adr/0020-sync-protocol.md) and [0021](../adr/0021-push-notifications.md)
- Supabase: [securing the Data API](https://supabase.com/docs/guides/api/securing-your-api), [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security), [database functions](https://supabase.com/docs/guides/database/functions), [securing Edge Functions](https://supabase.com/docs/guides/functions/auth) and their [limits](https://supabase.com/docs/guides/functions/limits), [Storage access](https://supabase.com/docs/guides/storage/security/access-control), [Realtime authorization](https://supabase.com/docs/guides/realtime/authorization), [Vault](https://supabase.com/docs/guides/database/vault), [Cron](https://supabase.com/docs/guides/cron)
- [PostgREST errors](https://docs.postgrest.org/en/stable/references/errors.html)
- [Cloudflare Turnstile: checking on the server](https://developers.cloudflare.com/turnstile/get-started/server-side-validation/)
- [Firebase Cloud Messaging HTTP v1](https://firebase.google.com/docs/cloud-messaging/send/v1-api)
- [Splitwise API](https://dev.splitwise.com/)
- [Open Food Facts API](https://openfoodfacts.github.io/openfoodfacts-server/api/)
