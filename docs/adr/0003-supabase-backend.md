# 0003: Supabase backend, Postgres as system of record

- **Status:** Accepted
- **Date:** 2026-12-10
- **Decision owner:** Maintainer
- **Supersedes:** draft ADR-003 (not published)

## Context

One developer needs managed auth, a relational database, file storage, and server-side functions without running servers.

## Decision

Use [Supabase](https://supabase.com/docs) as the backend. Postgres is the system of record. Auth, Storage, and Edge Functions are used where a later ADR justifies them.

## Consequences

- Clients are untrusted. Every table and storage bucket they can reach is protected by [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security), and the publishable key is not treated as authorization.
- Service-role keys never ship in any client.
- Schema changes are made as versioned migrations.
- Still open: plan, region, environments, and auth providers.

## Alternatives considered

- Firebase: its document model fits the relational catalog poorly.
- A custom backend: too much to operate alone.

## References

- [Supabase docs](https://supabase.com/docs)
- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
