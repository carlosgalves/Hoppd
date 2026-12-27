# Issue tracker: GitHub

Issues live in [carlosgalves/Hoppd](https://github.com/carlosgalves/Hoppd/issues) and are planned on the [project board](https://github.com/users/carlosgalves/projects/10). Use the `gh` CLI, signed in as `carlosgalves` (`gh api user --jq .login`).

`.scratch/<feature-slug>/` holds only drafts and working files. A spec is `spec.md` there while it is being written, and moves to `docs/` when accepted ([ADR 0008](../adr/0008-documentation-strategy.md)).

## Templates

The type is a label. Each has a template:

| Label | Template | Use it for |
|---|---|---|
| `feature` | [feature.md](../../.github/ISSUE_TEMPLATE/feature.md) | Something a Visitor, User or Admin can do or see |
| `task` | [task.md](../../.github/ISSUE_TEMPLATE/task.md) | Work without a use case: setup, CI, scripts, refactoring, documentation |
| `bug` | [bug.md](../../.github/ISSUE_TEMPLATE/bug.md) | Something that doesn't do what the spec says |
| `investigation` | [investigation.md](../../.github/ISSUE_TEMPLATE/investigation.md) | A question to answer before something can be decided or built |
| `epic` | [epic.md](../../.github/ISSUE_TEMPLATE/epic.md) | A goal too big for one issue. It has sub-issues and no work of its own. |

- **Link, don't copy.** Rules, flows and criteria stay in the specs. The issue names them by ID, says which ones it covers, and adds only what is missing. If the spec is wrong, change the spec first.
- **Remove what doesn't apply**, and the comments in `<!-- -->` once followed. In a feature, Description, Scope, Rules, Acceptance criteria, Tests and Tasks always stay.
- **Size:** one issue is one pull request ([ADR 0022](../adr/0022-branches-and-pull-requests.md)). If it needs two, split it, usually by flow and not by layer, so that each part works on its own.
- **Filled in late:** an issue starts with its description, scope, use cases, rules, tests, parent and blockers. The rest of the template is written just before starting it, or it would be out of date by then.
- **Tests:** every feature and task lists its tests from the start, as a first list that is checked against the scope and the spec before starting. Those for rules come under **Test first** ([ADR 0024](../adr/0024-testing.md)). An issue without any says that test-driven development doesn't apply, and why. Listing a test doesn't mean writing it: tests are written when the issue is built.
- **Links to documents** are full addresses on `main`.
- **Issues are public.** They never hold personal data or secrets.

## Titles

A title starts with a code, so that it is easy to see what an issue belongs to:

| The issue | Title | Example |
|---|---|---|
| Implements a use case | Its ID and name | `UC-ACC-02: Continue with Google` |
| Implements several | All their IDs | `UC-ACC-05, 06: Link and unlink Google` |
| Implements part of one | Its ID and name, and which part | `UC-ACC-09: Edit my profile (avatar image)` |
| Anything else, such as a task or an epic | The code of its area | `SETUP: Create the workspace with both apps and all packages` |

The areas:

| Code | Area | Main issue |
|---|---|---|
| `SETUP` | The project, its checks and the shared parts of the app | #1 |
| `OPS` | Releasing and running Hoppd | #4 |
| `SYNC` | Working offline on Android | #5 |
| `CAT`, `ACC`, `RAT`, `COL`, `SOC`, `SHF`, `BO`, `AI`, `MIG` | The capability with that code in [ADR 0008](../adr/0008-documentation-strategy.md#structure) | #6 to #14, in this order |
| `LAUNCH` | What has to be true before people use Hoppd | #15 |

- **Without a use case, a sub-issue has the code of its parent**, even if it touches another area. With one, the use case's ID is used, whatever the parent: `UC-SOC-03` is under "User profile".
- **No number of our own:** GitHub's, such as #148, is the ID. `ACC-03` would look like the use case `UC-ACC-03`.

## Relationships

Use GitHub's own, never text in the issue:

- **[Sub-issue](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/adding-sub-issues):** part of one parent, usually an epic.
- **[Blocked by](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/creating-issue-dependencies):** issues that must be closed before this one can start. Only direct and real dependencies, not a preferred order.

| To | Run |
|---|---|
| Add a sub-issue | `gh api -X POST repos/carlosgalves/Hoppd/issues/<parent>/sub_issues -F sub_issue_id=<id>` |
| Add a blocker | `gh api -X POST repos/carlosgalves/Hoppd/issues/<blocked>/dependencies/blocked_by -F issue_id=<id>` |
| Get the `<id>`, which isn't the number | `gh api repos/carlosgalves/Hoppd/issues/<number> --jq .id` |
| List what blocks an issue | `gh api repos/carlosgalves/Hoppd/issues/<number>/dependencies/blocked_by --jq '.[] \| "\(.number) \(.state) \(.title)"'` |

There is no fixed order: any issue that is ready and not blocked can be next.

## Status

- **Labels** say whether an issue can be started: see [triage labels](triage-labels.md). **Ready** means that the template is filled in, the open questions are answered, every criterion can be checked, and each rule listed has a test planned.
- **The board's Status** says where the work is: Backlog, Ready, In progress, In review, Done.
- **Closed as completed** means that it meets the definition of done. An issue that won't be done is closed as not planned, with `wontfix` and the reason. Then check the issues it blocked.

## Definition of done

For every issue, besides its own acceptance criteria. An investigation or epic needs only the first and last points.

- Every acceptance criterion and task is ticked, or has a comment that says why not.
- `tool/check.sh` passes, and each rule in the issue has a test with its ID ([testing strategy](../engineering/testing-strategy.md#writing-tests)).
- Text is in both languages, except in the Backoffice.
- Both changelogs are updated, if Users would notice ([ADR 0016](../adr/0016-versioning-and-changelog.md)).
- The whole diff was read, and the change is on `main` ([CI/CD](../operations/ci-cd.md#from-a-change-to-main)).
- Documents that the change made wrong are corrected, and work left over has its own issue.

## When a skill says "publish to the issue tracker"

Create an issue from the template for its type, with `gh issue create --title … --body-file … --label <type>,needs-triage`, and add it to the board with `gh project item-add 10 --owner carlosgalves --url <url>`.

## When a skill says "fetch the relevant ticket"

`gh issue view <number> --comments`.

## Wayfinding operations

Used by `/wayfinder`, whose tickets have their own labels instead of those above.

- **Map:** an issue labelled `wayfinder:map`.
- **Child ticket:** a sub-issue of the map, labelled `wayfinder:research`, `wayfinder:prototype`, `wayfinder:grilling` or `wayfinder:task`.
- **Blocking:** GitHub's "Blocked by".
- **Frontier:** the map's open sub-issues without an open blocker or an assignee; the lowest number first.
- **Claim:** `gh issue edit <number> --add-assignee @me`, before any work.
- **Resolve:** comment the answer, close the issue, and add a line with a link to the map's Decisions so far.

## References

- GitHub: [sub-issues](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/adding-sub-issues), [dependencies](https://docs.github.com/en/issues/tracking-your-work-with-issues/using-issues/creating-issue-dependencies) and [issue templates](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/about-issue-and-pull-request-templates)
- [ADR 0008: Documentation strategy](../adr/0008-documentation-strategy.md)
