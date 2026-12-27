# 0004: Free personal project, open source, not in app stores

- **Status:** Accepted
- **Date:** 2026-12-10
- **Amended:** 2026-12-27 (the licence)
- **Decision owner:** Maintainer

## Context

The draft documents assume an organization: a product owner, a sponsor, release approvals, and app-store distribution.

## Decision

Hoppd is a **free personal project**. Its source code is public on GitHub, under the [AGPL-3.0](../../LICENSE): anyone may use and change it, but whoever runs a changed version for others must share its code. The maintainer runs one hosted instance, and **anyone can sign up**; it is not limited to friends. It will not be published to any app store. There are no ads, subscriptions, or paid tiers.

## Consequences

- **Timing:** the repository stays local, with no remote, while the docs are being defined. It is published to GitHub later, when the maintainer decides.

- No store review, store listing, or store release pipeline.
- Hoppd counts as a non-commercial, non-fee-based app. The [Splitwise Self-Serve API terms](https://dev.splitwise.com/) require this (see [0005](0005-shelves-track-beer-splitwise-handles-money.md)).
- The repository is public, so no secret (Supabase service-role key, Splitwise client secret, AI keys) may be committed.
- Governance artifacts in the drafts, such as sign-off, sponsors, and approval authority, no longer apply. The maintainer decides.
- Open sign-up makes this a public service, not a household one: privacy obligations, abuse controls, and free-tier limits apply.
- Still open: where the web app is hosted, and how the Android build is distributed outside stores.

## Alternatives considered

- Publishing to the Play Store: adds store compliance work a friends-scale app doesn't need.
- Monetization: rejected. It would also put the Splitwise integration in breach of its terms.
- The MIT licence: would allow a closed copy of Hoppd.
- The GPL-3.0: wouldn't cover someone who only runs a changed version as a website.

## References

- [GNU AGPL-3.0](https://www.gnu.org/licenses/agpl-3.0.html)
- [Splitwise API terms of use](https://dev.splitwise.com/)
