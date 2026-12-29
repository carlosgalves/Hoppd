# CI/CD

Status: Draft (2026-12-29). `checks.yml` and `version_label.yml` run on pull requests, and `version.yml` after each merge. Releases and backups are not set up yet.

How a change is checked, merged and released. The decisions are in ADRs [0010](../adr/0010-local-and-production-environments.md) (GitHub Actions), [0017](../adr/0017-release-strategy.md) (releases), [0022](../adr/0022-branches-and-pull-requests.md) (branches) and [0023](../adr/0023-code-analysis.md) (analysis tools).

```mermaid
flowchart LR
    branch["Short branch"] --> pr["Pull request"]
    pr --> checks{"Checks pass?"}
    checks -- No --> branch
    checks -- Yes --> main["Squashed into main"]
    main -- "CI, from the label" --> tag["New version and tag"]
    tag -. "maintainer starts a release" .-> all{"All checks pass?"}
    all -- Yes --> approve{"Maintainer approves?"}
    all -- No --> stop["Nothing is released"]
    approve -- No --> stop
    approve -- Yes --> deploy["Production"]
```

**Merging never deploys.** `main` could be delivered at any time, but only a release, started by hand, sends it to production.

## From a change to `main`

1. Create a branch from `main`, named after the change, such as `rate-beer-offline`.
2. Commit as often as useful. These commits disappear when the branch is squashed.
3. Run `tool/check.sh`.
4. If Users would notice the change, add it to `CHANGELOG.md` and `CHANGELOG.pt.md`, under `Unreleased` ([ADR 0016](../adr/0016-versioning-and-changelog.md)).
5. Open a pull request, as a [draft](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/proposing-changes-to-your-work-with-pull-requests/about-pull-requests#draft-pull-requests) while the work is unfinished. Its title is one plain sentence, because it becomes the commit on `main`. The description follows the [template](../../.github/pull_request_template.md), which GitHub fills in by itself. With `gh`, use `gh pr create --template pull_request_template.md`.
6. To see it working, run the branch against local Supabase. There is no preview website.
7. Read the whole diff once on GitHub, as a reviewer would. This matters most for migrations, security rules and workflows, and for code written by AI.
8. Give it one version label ([which one](../adr/0016-versioning-and-changelog.md#decision)).
9. When the checks pass, squash and merge.

If `main` moved meanwhile, update the branch first. Two migrations written at the same time may each pass alone and fail together.

## After a merge

`version.yml` runs on every push to `main`, one at a time:

1. It finds the pull requests merged since the last version tag, and takes the highest of their labels. If all are `documentation` or `internal`, it stops.
2. `tool/bump_version.dart` raises the version and the Android build number, and moves what is under `Unreleased` in both changelogs to the new version, with its date. If nothing is there, it writes the line that says so.
3. It commits this to `main` as `Version 0.5.0`, and tags that commit `v0.5.0`. Both are pushed together or not at all.

- **If it fails, or `main` moved meanwhile, it can run again.** It always starts from the last tag, so no change is missed or counted twice. Its own commit has no pull request, so it doesn't start another version. If `main` moved, the run of the newer merge takes over.
- **A version commit without its tag** gets the tag, and the version isn't raised again.
- **With no version tag at all**, it records the version already in the apps, without raising it.
- **It stops if a merged pull request has no version label.** Add the label, then run it again.
- **It pushes as a GitHub App**, made only for this and installed only in this repository. `main` accepts changes only through pull requests, and [an app can be allowed around that](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository). It may write contents and read pull requests, nothing else.
- **Its key can change `main` without a check**, so it is in an environment that only `main` can use. The version is raised in a job without it, and a second job only pushes the result.
- Open branches have to be updated afterwards, as after any merge.

## Workflows

| File | Runs on | Does |
|---|---|---|
| `checks.yml` | Every pull request that isn't a draft; called by a release; by hand; every week on `main`, only Security | The checks below |
| `version_label.yml` | Every pull request, and when its labels change | Fails unless there is exactly one version label |
| `version.yml` | Every push to `main` | [Raises the version](#after-a-merge) |
| `release.yml` | By hand, for a tag `v*` | [A release](#a-release) |
| `backup.yml` | Every day | A backup ([ADR 0013](../adr/0013-backups.md)) |

## Checks

| Job | What it checks | Pull request | Release |
|---|---|---|---|
| **Dart** | Formatting, lints, imports, generated files, and translations in both languages | ✓ | ✓ |
| **Dart tests** | All packages and both apps, except tests that need Supabase | ✓ | ✓ |
| **Server** | Every migration on an empty database and on seed data, database linters, pgTAP, Edge Functions, and the Dart tests that need Supabase | ✓ | ✓ |
| **Web** | A release build of the app and the Backoffice. The main flows in Chrome wait for the first `integration_test` | ✓ | ✓ |
| **Security** | Secrets, vulnerable packages, workflows and shell scripts | ✓ | ✓ |
| **Docs** | Links between files in the repository, and that both changelogs have the same versions and number of entries | ✓ | ✓ |
| **Android** | The main flows on emulators with Android 11 and the newest version (NFR-29) | | ✓ |
| **Old version** | The oldest supported Android version's integration tests against the new server | | ✓ |

- **A draft isn't checked.** The checks run when it is marked as ready, and on each push after that. Until then `checks-passed` fails on purpose, because GitHub [counts a skipped job as passed](https://docs.github.com/en/pull-requests/how-tos/merge-and-close-pull-requests/troubleshooting-required-status-checks).
- **A job that a change can't affect is skipped.** A change only to `docs/` runs just Security and Docs.
- **GitHub requires only two jobs:** `version-label`, and `checks-passed`, which runs last. The label has its own workflow so that changing it doesn't repeat the other checks. `checks-passed` fails if any other job failed or was cancelled. Requiring each job would mean changing the ruleset whenever one is added. The workflow itself is never skipped by path, because a required check that never starts [blocks the merge](https://docs.github.com/en/pull-requests/how-tos/merge-and-close-pull-requests/troubleshooting-required-status-checks).
- **Lint warnings don't block a merge.** What does is in [linting](../engineering/linting.md#what-blocks-a-merge).
- **Android runs only for a release**, because emulators are slow. It can be started by hand: on `main` before starting a release, or on a branch that touches syncing, the device's database or native code.
- **Security also runs weekly**, to find vulnerabilities published since the last change.
- No check runs again after a merge, because the branch was up to date when it was checked.
- A new push to a pull request cancels the older run.
- **Rules without a test and code coverage are shown but don't block**, because NFR-33, NFR-39 and NFR-40 are targets. `check_rule_tests.dart` lists the rules.
- **A test that sometimes fails is a bug.** Fix it or remove it with an issue. Don't just run it again.

## A release

The maintainer chooses a version that CI has tagged, normally the newest, and [starts `release.yml` for that tag](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow): `gh workflow run release.yml --ref v0.5.0`. It has two jobs.

**Job 1, checks:** confirms that it was started for a version tag, which is on `main`, is newer than the last release and matches the version in the app, and that both changelogs have an entry for it, then runs all checks. It has no secrets.

**Job 2, production:** waits for the maintainer's approval, then runs in this order and stops at the first failure:

| Step | If it fails |
|---|---|
| 1. Build the web app and the signed APK, and scan both for secrets | Nothing changed |
| 2. Back up the database and images | Nothing changed |
| 3. Apply the migrations | The apps still work, because migrations only add ([ADR 0017](../adr/0017-release-strategy.md)). Correct with a new migration. |
| 4. Deploy the Edge Functions | The old apps still work, because functions keep accepting their requests |
| 5. Deploy the web app to Cloudflare Pages | The old web app stays |
| 6. Publish a GitHub Release with the APK, both changelogs, and the entries since the last release as its text | The web app is new and Android is old, which is supported |

- It is one job because GitHub asks for approval for [each job](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/review-deployments) that uses the environment, not once for the whole release.
- Each secret is given only to the step that needs it.
- Every step can safely run again, so a failure in the middle can be retried. If the code has to change, it is a new pull request with the label `patch`: a tag is never moved.
- Only one release runs at a time, and a running one is never cancelled.
- **Cloudflare Pages isn't connected to the repository.** The workflow [uploads the build](https://developers.cloudflare.com/pages/get-started/direct-upload/), so nothing goes online without a release.

What each kind of test proves is in the [testing strategy](../engineering/testing-strategy.md). What to test by hand before and after belongs in `releasing.md`, still to be written.

## Security of the workflows

The repository is public, so anyone can propose a change to it. Following [GitHub's advice](https://docs.github.com/en/actions/reference/security/secure-use):

- Checks on pull requests get no secrets and can only read the repository. `pull_request_target` is never used.
- Actions are pinned to a full commit hash, not a tag that can be moved. Dependabot proposes updates.
- Each job has only the permissions it needs. Only two may write: the production job, to create the GitHub Release, and `version.yml`, to raise the version.
- Workflows of outside contributors wait for the maintainer's approval to run.
- Logs and artifacts are public. They never hold secrets or real data.

## Versions

CI and the maintainer's computer use the same exact versions. Flutter's is in the root `pubspec.yaml`, where [the action that installs it](https://github.com/subosito/flutter-action) reads it. `tool/check.sh` warns when an installed tool has another version.

## Cost

[Standard runners are free](https://docs.github.com/en/billing/concepts/product-billing/github-actions) for public repositories, which keeps CI within NFR-11.

## What is still missing

`tool/check.sh` runs the same checks as a pull request, and CI calls the same commands, so the two can't drift apart. `release.yml` and `backup.yml` are still to be written. There are no releases, backups or real Users yet. Setting up starts with [what is done by hand](environments.md#set-up-by-hand).

## Assumptions to confirm

- The tests that run only for a release are the Android ones on emulators, and those of the oldest supported version.
- The weekly run covers only security.
- A release is started by hand, and still asks for approval after its checks.
- The labels `internal` and `patch` divide what Users don't notice: `patch` if it changes what is delivered, `internal` if it doesn't.

## References

- GitHub Actions: [events](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows), [environments](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments), [reusing workflows](https://docs.github.com/en/actions/how-tos/reuse-automations/reuse-workflows), [secure use](https://docs.github.com/en/actions/reference/security/secure-use) and [billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions)
- [Cloudflare Pages: direct upload](https://developers.cloudflare.com/pages/get-started/direct-upload/)
- [Flutter integration tests](https://docs.flutter.dev/testing/integration-tests)
- [Non-functional requirements](../requirements/non-functional.md)
