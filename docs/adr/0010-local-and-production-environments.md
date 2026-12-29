# 0010: Local and production environments

- **Status:** Accepted
- **Date:** 2026-12-24
- **Amended:** 2026-12-28 (the repository is on GitHub)
- **Decision owner:** Maintainer
- **Supersedes:** the rest of draft ADR-007 (not published)

## Context

One developer, no budget. The Supabase free plan allows [two active projects](https://supabase.com/docs/guides/platform/billing-faq), and the existing app may use one of them.

## Decision

| | Local | Production |
|---|---|---|
| **Supabase** | [Supabase CLI](https://supabase.com/docs/guides/local-development) in Docker, on the maintainer's computer and in CI | One hosted project in the EU |
| **Data** | Invented seed data, committed to the repository | Real |
| **Outside services** | Fakes by default; real test credentials when needed | Real |
| **Android app** | Separate app ID and name, so both can be installed | The released app |

- **Production data is never copied to local.** The one exception is a trial restore of a backup ([0013](0013-backups.md)), which is deleted afterwards.
- The schema, security rules, storage buckets and Edge Functions change only through files in the repository. The dashboard is for reading, and for the few settings and account tasks that can't be scripted, which [environments](../operations/environments.md#set-up-by-hand) lists.
- Settings such as the Supabase URL are given at build time. Secrets live in GitHub Actions secrets, Supabase secrets and an ignored local `.env`.
- **CI is GitHub Actions.** Until those checks run on GitHub, `tool/check.sh` runs the same checks locally.
- Deploying to production is one workflow, started by the maintainer for a version tag ([0017](0017-release-strategy.md)).

## Consequences

- Google sign-in, push, Turnstile and Splitwise get their last check in production, with test accounts. The steps go in the release checklist.
- Every migration is tried in CI on an empty database and on seed data. A migration that rewrites existing data is also tried on a restored backup first.
- The Backoffice talks to local Supabase while being developed, and to production in real use. It must show clearly which one it is connected to.

## Alternatives considered

- A staging project: uses the second free slot, pauses when idle, and needs its own credentials for every outside service.
- Developing against production: one mistake would affect real people's data.

## References

- [Supabase local development](https://supabase.com/docs/guides/local-development)
- [Supabase billing FAQ](https://supabase.com/docs/guides/platform/billing-faq)
- [Flutter flavors](https://docs.flutter.dev/deployment/flavors)
