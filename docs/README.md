# Hoppd documentation

How these docs are organized and why: [ADR 0008](adr/0008-documentation-strategy.md). Domain terms: [GLOSSARY.md](../GLOSSARY.md).

Status: ✅ written · 🟡 in progress (in `.scratch/`) · ⬜ not yet

## Decisions
| Doc | Status |
|---|---|
| [ADRs](adr/) | ✅ 0001–0024 accepted · ⬜ AI provider, after trying it on real beers |

## Requirements
| Doc | Status |
|---|---|
| [requirements/vision-and-scope.md](requirements/vision-and-scope.md): objectives, scope, exclusions, priorities | ✅ accepted 2026-12-24 |
| [requirements/overview.md](requirements/overview.md): use-case diagram, and what has to be built first | ✅ written |
| [requirements/catalog/](requirements/catalog/README.md): rules, user stories, use cases | ✅ accepted 2026-12-24 |
| [requirements/catalog/beer-styles.md](requirements/catalog/beer-styles.md): the families and styles Hoppd starts with | ✅ accepted 2026-12-25 |
| [requirements/ratings/](requirements/ratings/README.md): rules, user stories, use cases | ✅ accepted 2026-12-24 |
| [requirements/collections/](requirements/collections/README.md): rules, user stories, use cases | ✅ accepted 2026-12-24 |
| [requirements/social/](requirements/social/README.md): rules, user stories, use cases | ✅ accepted 2026-12-24 |
| [requirements/shelves/](requirements/shelves/README.md): rules, user stories, use cases | ✅ accepted 2026-12-24 |
| [requirements/accounts/](requirements/accounts/README.md): rules, user stories, use cases | ✅ accepted 2026-12-24 |
| [requirements/backoffice/](requirements/backoffice/README.md): rules, user stories, use cases | ✅ accepted 2026-12-24 |
| [requirements/ai/](requirements/ai/README.md): rules, user stories, use cases | ✅ accepted 2026-12-24 |
| [requirements/non-functional.md](requirements/non-functional.md): security, speed, recovery, accessibility and other quality limits | ✅ accepted 2026-12-24 |
| requirements/migration/ | 🟡 [.scratch/migration/spec.md](../.scratch/migration/spec.md), draft; the beers need families |

## Domain
| Doc | Status |
|---|---|
| [domain/domain-model.md](domain/domain-model/domain-model.md): conceptual model of what Hoppd deals with | ✅ accepted 2026-12-25 |
| [domain/erd.md](domain/erd/erd.md): tables, columns and foreign keys | 🟡 draft; Catalog and profiles exist in migrations |

## Architecture
| Doc | Status |
|---|---|
| [architecture/overview.md](architecture/overview.md): C4 context and containers, deployment | 🟡 draft; deployment to be checked against the real setup |
| [architecture/client.md](architecture/client.md): packages, layers, state management | 🟡 draft; error handling and most offline details not yet |
| [architecture/project-structure.md](architecture/project-structure.md): every folder and file | 🟡 draft |
| [architecture/backend.md](architecture/backend.md): API spec, buckets, RLS rules, push | 🟡 draft; profiles and Catalog tables exist; two tables still missing from the ERD |
| [architecture/security.md](architecture/security.md): basic protections, accepted risks, and what OWASP asks that Hoppd doesn't do | 🟡 draft; nothing built yet |
| architecture/observability.md | ⬜ |

## Design
| Doc | Status |
|---|---|
| [design/design-system.md](design/design-system.md): colours, themes, type, shapes and first widgets | 🟡 draft; no code yet |
| [design/responsive-and-adaptive.md](design/responsive-and-adaptive.md): layouts by window size, touch, mouse and keyboard | 🟡 draft; no code yet |
| design/accessibility.md | ⬜ |
| design/i18n.md | ⬜ |
| [design/mockups.md](design/mockups.md): drawn screens, in Figma | 🟡 sign-in, sign-up, and finding, viewing and rating beers, and viewing breweries drawn |

## Engineering
| Doc | Status |
|---|---|
| [engineering/conventions.md](engineering/conventions.md): how code is named and written | 🟡 draft; no code yet |
| [engineering/linting.md](engineering/linting.md): lint rules and code analysis | 🟡 draft; `tool/check.sh` runs the checks |
| [engineering/testing-strategy.md](engineering/testing-strategy.md): kinds of test, what each proves, and when it runs | 🟡 draft; database tests for accounts and the Catalog exist |

## Operations
| Doc | Status |
|---|---|
| [operations/environments.md](operations/environments.md): local and production, settings and secrets | 🟡 draft; local Supabase runs; production is not finished |
| [operations/ci-cd.md](operations/ci-cd.md): from a change to a release | 🟡 draft; pull request checks run; releases are not set up |
| operations/releasing.md | ⬜ |

## Legacy
The old drafts (`docs/old/`) were removed on 2026-12-26 and aren't published.

## References
- [ADR 0008: Documentation strategy](adr/0008-documentation-strategy.md)
