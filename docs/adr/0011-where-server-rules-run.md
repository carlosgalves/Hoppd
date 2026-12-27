# 0011: Where server-side rules run

- **Status:** Accepted
- **Date:** 2026-12-24
- **Amended:** 2026-12-25 (blocking other Users was removed; saves that work offline go through database functions; PostgREST is named; text limits)
- **Decision owner:** Maintainer
- **Supersedes:** drafts ADR-004 and ADR-005 (not published)

## Context

Clients are untrusted ([0003](0003-supabase-backend.md)), so every rule in the specs that protects data has to hold on the server. Supabase offers three places to put one. Without a rule for choosing, the same check ends up in several.

## Decision

**Hoppd has no API server of its own.** The apps call tables and database functions through [PostgREST](https://supabase.com/docs/guides/api), the API that Supabase generates from the database. Edge Functions are the only endpoints written by hand.

For each rule, use the first place that fits:

1. **Tables with Row Level Security and constraints:** reads, and writes to a single row that always need a connection.
2. **[Database functions](https://supabase.com/docs/guides/database/functions):** anything that must happen completely or not at all across rows, or that depends on what others are doing at the same time. Also **every save that works offline**, even to a single row, so that it is applied only once ([0020](0020-sync-protocol.md)). Examples: recording a drink, rating a beer that is on the Wishlist, handing over a Shelf, merging duplicates.
3. **[Edge Functions](https://supabase.com/docs/guides/functions):** only what needs a secret or an outside service. Examples: Splitwise, push, the Turnstile check, AI, and deleting an account.

Also:
- New tables have Row Level Security on and grant nothing until a policy allows it. CI fails if an exposed table has none.
- Database functions run with the caller's rights. One that needs more checks the caller itself, sets a fixed `search_path`, and has its own tests.
- **Text limits:** the app applies the exact limit in the specs. The database's limit is looser and only stops abuse, because Postgres counts some emoji as several characters and would refuse text that the app allowed.
- An Edge Function uses the caller's session by default. Only a function that can't work otherwise uses the secret key, after checking who is calling.
- Admin actions check the Admin role on the server and write the History in the same transaction.
- Work that must happen later, such as deleting files or sending push, is a row in a table written with the change itself. A [scheduled job](https://supabase.com/docs/guides/cron) picks up whatever wasn't done at once.

## Consequences

- Business rules live in two places: SQL enforces them, and the Domain layer repeats those needed to guide the User. The server decides when they differ.
- Security rules are tested with [pgTAP](https://supabase.com/docs/guides/local-development/testing/overview) for a visitor, User, friend, member, owner and Admin.
- "Undo" windows, such as in R-SHF-25 and R-COL-39, need no special server state. The app sends the change only once the time to undo has passed. Android keeps it as an unsent change, so it is sent even if the app was closed in between ([0009](0009-offline-first-and-realtime.md)). On the web, closing the tab before then cancels the change.

## Alternatives considered

- Every request through Edge Functions: slower, and loses the protection of Row Level Security.
- Rules only in the client: anyone can call the API directly.

## References

- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Supabase database functions](https://supabase.com/docs/guides/database/functions)
- [Supabase Edge Functions](https://supabase.com/docs/guides/functions) and [their limits](https://supabase.com/docs/guides/functions/limits)
- [Supabase Cron](https://supabase.com/docs/guides/cron)
- [Supabase testing](https://supabase.com/docs/guides/local-development/testing/overview)
