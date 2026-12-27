# 0008: Documentation strategy

- **Status:** Accepted
- **Date:** 2026-12-10
- **Amended:** 2026-12-24 (non-functional requirements get their own file and `NFR-` IDs; the pending ADRs are written); 2026-12-25 (draw.io replaces PlantUML for UML-only diagrams); 2026-12-26 (the ERD uses draw.io; the old drafts are deleted; the changelog is also in Portuguese); 2026-12-27 (no story map or release plan; issues are on GitHub)
- **Decision owner:** Maintainer
- **Supersedes:** the SRS outline in docs/old/docs.md (not published)

## Context

Hoppd needs documentation covering requirements, design, architecture, operations and delivery. Many candidate artifacts overlap: an SRS, use cases, user stories and user flows, or the five separate delivery topics.

## Decision

1. **Readers:** the maintainer, AI coding agents, and GitHub visitors. The docs are not written for academic grading. Keep them short, linked, and close to the code.
2. **Language:** English only, except the changelog, which is for Users and is also in `pt-PT` ([0016](0016-versioning-and-changelog.md)).
3. **Code is the source of truth.** Where code or config defines something (RLS in migrations, the schema, lint rules, theme tokens, CI workflows), the doc explains intent and rules and links to the file. It never copies SQL or YAML. The ERD is generated from the real schema.
4. **Decisions are ADRs** in [`docs/adr/`](./) ([ADR practice](https://adr.github.io/)). This includes offline and sync, feature flags, environments, versioning, distribution, app updates, release strategy, and logging and monitoring vendors. A how-to guide links to its ADR rather than repeating it.
5. **There is no monolithic SRS.** Requirements live as **one spec per capability**. Each spec holds:
   - rules
   - user stories with acceptance criteria
   - the capability's state diagrams and user flows
   - **every use case, individually defined with main and alternative flows**

   One overview holds the use-case diagram and what has to be built first. The work itself is in GitHub issues.
6. **Lifecycle:** specs being grilled live in `.scratch/`, and issues on [GitHub](../agents/issue-tracker.md). When a capability spec is accepted, it moves to `docs/`.
7. **Diagrams** use [Mermaid](https://mermaid.js.org/) by default, which [GitHub renders inline](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams). UML-only diagrams (use case, package, deployment) and the ERD use [draw.io](https://www.drawio.com/): the `.drawio` source and its exported SVG are both committed. They are black and white.
8. **Mockups** are made in [Figma](https://www.figma.com/pricing/) (free plan). The repo links to them and stores exported images of key screens. Colours, typography and spacing are defined once as Flutter theme tokens, which are the source of truth.
9. **`docs/old/`**, the old drafts, was deleted on 2026-12-26. The originals aren't published.

## Structure

```
GLOSSARY.md
CHANGELOG.md
CHANGELOG.pt.md
docs/
├── README.md               index
├── adr/                    all decisions
├── requirements/
│   ├── overview.md         use-case diagram, what has to be built first
│   ├── non-functional.md   security, speed, recovery, accessibility and other quality limits
│   └── <capability>/
│       ├── README.md       rules, user stories + acceptance criteria, state diagrams, use-case list
│       └── use-cases/UC-<CAP>-NN-<slug>.md
├── domain/                 domain-model/domain-model.md (conceptual), erd/erd.md (generated), each with its diagrams
├── architecture/           overview.md (C4 context + containers, deployment diagram),
│                           client.md (package and component diagrams, layers, error handling, offline/sync),
│                           project-structure.md (every folder and file),
│                           backend.md (data API, Edge Function API spec, storage buckets, RLS rules, push),
│                           security.md, observability.md
├── design/                 design-system.md, responsive-and-adaptive.md, accessibility.md, i18n.md, mockups.md
├── engineering/            conventions.md, linting.md, testing-strategy.md
└── operations/             environments.md, ci-cd.md, releasing.md
```

- **Use case template:**
  - ID and name
  - primary actor and goal
  - preconditions and trigger
  - main flow: numbered steps, actor and system alternating
  - alternative flows, numbered from the step they branch at (`4a.`)
  - exception flows
  - postconditions on success and on failure
  - linked rules and stories
  - a user-flow diagram, only when the screens are non-obvious
- **IDs:** `UC-`, `US-` and `R-` prefixes, then a capability code, then a number. The codes are `CAT`, `RAT`, `COL`, `SOC`, `SHF`, `ACC`, `BO`, `AI` and `MIG`. Example: `UC-CAT-04`. Non-functional requirements apply to all capabilities, so theirs are only `NFR-` and a number. Links between use cases, rules and stories replace a traceability matrix. The old flat rule IDs C1–C82 are retired.
- **Architecture diagrams:** [C4](https://c4model.com/) system context and containers only, plus a package diagram and a deployment diagram.
- **API spec:** only Edge Functions are specified, in `backend.md`: method, auth, request/response, errors, idempotency. The auto-generated table API is described by its RLS rules.
- **Engineering ADRs:** the decisions this ADR once listed as pending are in ADRs 0009 to 0018.
- **Repository:** local git only while the docs are being defined; publishing follows [ADR 0004](0004-free-personal-project-no-stores.md). Third-party reference clones (`awesome-flutter-ai-skills/`, `RE-Skills/`) are git-ignored.

## Consequences

- There is less to keep in sync, but every use case still needs written flows.
- Agents find requirements by capability.
- draw.io diagrams need an SVG export before committing, and their changes are harder to review in Git than text.

## Alternatives considered

- A formal SRS document plus separate artifacts: rejected, too much duplication for one maintainer.
- Short use-case descriptions for simple CRUD: rejected by the owner, who wants every use case written out with its flows.
- PlantUML for UML-only diagrams: used at first, then replaced on 2026-12-25 by draw.io, where the maintainer can place and edit shapes by hand.
- Specs staying in `.scratch/` permanently: rejected, because `.scratch` reads as temporary.

## References

- [ADR GitHub organization](https://adr.github.io/)
- [Mermaid](https://mermaid.js.org/)
- [GitHub: creating diagrams](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams)
- [draw.io](https://www.drawio.com/)
- [C4 model](https://c4model.com/)
- [Figma pricing](https://www.figma.com/pricing/)
