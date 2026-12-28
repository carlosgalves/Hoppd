# 0013: Daily encrypted backups in Cloudflare R2

- **Status:** Accepted
- **Date:** 2026-12-24
- **Amended:** 2026-12-28 (the repository is on GitHub)
- **Decision owner:** Maintainer

## Context

The Supabase free plan has [no automatic backups](https://supabase.com/pricing). Even paid ones [don't include stored images](https://supabase.com/docs/guides/platform/backups). The repository is public, so nothing personal can be kept in it or in its workflow files.

## Decision

- A GitHub Actions job runs **every day**, and before each production migration.
- It copies the database, **including the accounts in the `auth` schema**, and any images added since the last run.
- Everything is encrypted with [`age`](https://github.com/FiloSottile/age) before it leaves the job. The job has only the public key. The maintainer keeps the private key in their password manager and in one offline copy.
- Backups go to a private [Cloudflare R2](https://developers.cloudflare.com/r2/pricing/) bucket in the [EU jurisdiction](https://developers.cloudflare.com/r2/reference/data-location/). The free allowance is 10 GB.
- Database copies are deleted after **30 days** by a [lifecycle rule](https://developers.cloudflare.com/r2/buckets/object-lifecycles/). An image's copy is deleted 30 days after the image itself.
- **Deleted accounts stay deleted.** The ID of a deleted account is added to a list stored beside the backups, for 30 days. Every restore deletes the accounts on that list before Hoppd reopens.
- A restore also gives the database a new ID and sets the transaction column again, so that devices sync correctly ([0020](0020-sync-protocol.md)).
- A [Sentry cron monitor](https://docs.sentry.io/product/crons/) emails the maintainer when a backup fails or doesn't run.
- The maintainer practises a restore on their own computer before launch and every six months, then deletes the copy.

## Consequences

- At most one day of data is lost.
- **The privacy policy must say** that deleted data can remain in encrypted backups for up to 30 days, that the ID of a deleted account is kept as long, and that Cloudflare stores the backups.
- Losing the private key makes every backup useless.
- Each copy of the database counts towards Supabase's traffic allowance. If the database passes 100 MB, thirty copies would use over half of it, so the schedule is reviewed then.
- GitHub [stops scheduled jobs](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows) in a public repository after 60 days without activity. The monitor catches that.
- The backup job is not set up yet. Backups must work before the first real User signs up.

## To check while building

- `supabase db dump` [leaves out the `auth` and `storage` schemas](https://supabase.com/docs/reference/cli/supabase-db-dump) by default. Check that accounts, passwords and Google links come back in a restore to a new project.

## Alternatives considered

- Weekly: up to a week of ratings and Shelf history lost.
- By hand: forgotten sooner or later.
- Supabase Pro: daily backups, but costs money and still leaves out images.
- GitHub Actions artifacts: people outside the project could download them from a public repository.

## References

- [Supabase database backups](https://supabase.com/docs/guides/platform/backups)
- [Cloudflare R2 pricing](https://developers.cloudflare.com/r2/pricing/), [data location](https://developers.cloudflare.com/r2/reference/data-location/) and [lifecycle rules](https://developers.cloudflare.com/r2/buckets/object-lifecycles/)
- [`age`](https://github.com/FiloSottile/age)
- [Sentry cron monitoring](https://docs.sentry.io/product/crons/)
- [GitHub Actions schedule event](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows)
