---
name: Feature
about: Something a Visitor, User or Admin can do or see
title: "UC-CODE-NN: "
labels: feature, needs-triage
---

<!-- Title: UC-<CAP>-NN: <name of the use case>. Without a use case: <CODE>: <what the User can do when this is done> -->

## Description

<!-- Two to four sentences: what changes, for whom, and why now. Use the glossary's words. -->

**Story:** US-<CAP>-NN, in the [<capability> spec](https://github.com/carlosgalves/Hoppd/blob/main/docs/requirements/<capability>/README.md)

## Scope

**Included:**
-

**Not included:** <!-- What a reader would expect to find here, and the issue that has it, if there is one. -->
-

## Use cases and flows

<!-- The steps are in the use case. Say here which of its flows this issue builds. Every flow left out needs a reason or an issue. -->

| Use case | Flows built here | Flows left out |
|---|---|---|
| [UC-<CAP>-NN](https://github.com/carlosgalves/Hoppd/blob/main/docs/requirements/<capability>/use-cases/UC-<CAP>-NN-<slug>.md) | Main, 1a, 6c | 4a: <issue or reason> |

## Rules and constraints

<!-- The spec has the full text and wins if the two differ. A few words here are enough to recognise the rule. -->

| ID | In short |
|---|---|
| R-<CAP>-NN | |
| NFR-NN | |

- **Who may do it:** <!-- visitor, User, friend, member, owner, Admin; and who is refused -->
- **Without a connection:** <!-- works, waits to be sent, or is unavailable -->
- **Personal data:** <!-- new data that the export, account deletion or privacy policy must cover, or none -->
- **Decisions to follow:** <!-- ADRs that limit how this is built -->

## Screens

<!-- Remove this section if nothing is visible. States: loading, empty, failed, loaded, and any special one. -->

| Screen | Mockup | States to build |
|---|---|---|
| | [Figma](<link to the frame>) · [image](https://github.com/carlosgalves/Hoppd/blob/main/docs/design/mockups/<file>.png) | |

- **Differs from the mockup:** <!-- the mockups show the complete app; list what to leave out for now -->
- **Wider windows:** <!-- what changes, or "follows responsive and adaptive" -->

## Data and server

<!-- Remove this section if nothing changes on the server or in the device's database. -->

- **Tables and columns:** <!-- from the ERD -->
- **Functions and access rules:**
- **Error codes:** <!-- existing and new -->

## Acceptance criteria

<!-- From the spec: the number and a few words. Add new ones only for what the spec doesn't say, in Given/When/Then. If a new one is really a rule, add it to the spec first. -->

- [ ] **US-<CAP>-NN, NN.N** <in short>
- [ ] Given …, when …, then …

## Tests

<!-- One row for each rule or flow above. Kinds are in docs/engineering/testing-strategy.md. Include what must be refused. -->

**Test first** ([test-driven development](https://github.com/carlosgalves/Hoppd/blob/main/docs/adr/0024-testing.md), [how](https://github.com/carlosgalves/Hoppd/blob/main/docs/engineering/testing-strategy.md#writing-tests)): take one row at a time. Write its test from the spec, see it fail, then write the least code that makes it pass.

<!-- Rules, database and Edge Functions, access and syncing. -->

| Proves | Kind |
|---|---|
| R-<CAP>-NN: <what should happen> | Unit |
| R-<CAP>-NN: <who is refused> | Database |

**In the same pull request, in any order:**

<!-- Blocs, screens, golden and end-to-end tests. -->

| Proves | Kind |
|---|---|
| <each state of the screen> | Widget |

**By hand:** <!-- what no automatic test covers, or none -->

## Tasks

<!-- In the order to do them. Each leaves the project working. -->

- [ ]

## Open questions

<!-- Must be empty before the status becomes ready. List assumptions here too, marked as such. -->
