# 0016: Versioning and changelog

- **Status:** Accepted
- **Date:** 2026-12-24
- **Amended:** 2026-12-26 (the update screen can install the update from inside the app; the changelog is in two languages, leaves out the Backoffice, and is shown in the app); 2026-12-27 (CI raises the version after each merge, from a label on the pull request)
- **Decision owner:** Maintainer

## Context

The web app updates itself, but an Android app installed from GitHub stays on its version until the User chooses to update it ([0007](0007-public-instance-auth-privacy-hosting.md)). Old versions keep talking to the current database.

## Decision

- **One version number** for the app, the Backoffice and the server, following [Semantic Versioning](https://semver.org/) as `MAJOR.MINOR.PATCH`:
  - **major:** older Android versions stop working
  - **minor:** something new
  - **patch:** fixes, and changes Users don't notice
- **CI raises the version, never a person.** Each pull request has exactly one of these labels, and a check fails without it. After the merge, CI changes the version to match:

  | Label | For | Version | Example |
  |---|---|---|---|
  | `major-version` | Ending support for older Android versions, or opening to the public | First number up, the others back to 0 | `0.8.2` → `1.0.0` |
  | `minor-version` | Something new | Second number up, the last back to 0 | `0.4.3` → `0.5.0` |
  | `patch` | Fixes, and anything else that changes the app, the Backoffice or the server, such as refactoring and package updates | Last number up | `0.4.3` → `0.4.4` |
  | `documentation` | Only documents | Stays | |
  | `internal` | Only tests, CI or development scripts | Stays | |

- **If several changes are merged before CI gets to them**, they share one new version, from the highest label.
- **A version isn't a release.** CI commits the new version to `main` and tags it, such as `v0.4.0`. The maintainer decides which versions go to production ([0017](0017-release-strategy.md)), so Users may go from `0.4.0` to `0.6.1`.
- The first version is `0.1.0`, from the first `minor-version`.
- Versions are `0.x` until Hoppd opens to the public, which is `1.0.0`. Before that, a minor version may also end support for older ones, so until then `major-version` is only for the public launch.
- The Android build number goes up by one with each version and is never reused.
- The app shows its version in Settings.
- **Changelog:** written by hand for Users, in the format of [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
  - **Two languages:** `CHANGELOG.md` in English and `CHANGELOG.pt.md` in `pt-PT`, with the same versions and entries.
  - **Only what Users would notice.** The Backoffice is never mentioned. Refactors, CI, documentation and package updates are left out, unless they fix something Users noticed. A version with nothing for Users has one line saying so, which CI writes.
  - **Written as work is done:** a pull request that Users would notice adds its entry to both files, under `Unreleased`. CI gives them the version and date when it raises the version.
  - **A version that ends support for older ones** says so in its first line.
  - **On GitHub:** the text of a GitHub Release is the entries of every version since the last release, in English, then in `pt-PT`. Both files are also attached to it.
  - **In the Android app:** the changelog appears under the update, both in the "new version available" notice and on the screen that requires updating. The app downloads the file in its own language from the latest release, because an installed app can't contain the text of a later version. It shows every version newer than the installed one, newest first. If the text can't be loaded, the User can still update, and there is a link to the release.
- **Minimum version:** the server publishes the oldest Android version it supports. An older app shows only a screen asking to update, and still allows signing out. Its Update button downloads and installs the new version as in [ADR 0007](0007-public-instance-auth-privacy-hosting.md), with a link to the release if that fails. Unsent changes stay on the device and are sent after the update.

## Consequences

- The label has to be right before merging. A wrong one is corrected by the next version, because a tag is never moved.
- `main` gets a second commit after each change that raises the version. CI needs permission to push it, which nobody else has ([CI/CD](../operations/ci-cd.md#after-a-merge)).
- Every entry is written twice. CI checks that both files have the same versions and number of entries, but not that they say the same.
- The app reads the files, so version headings must keep the same form: `## [0.4.0] - 2027-02-10`. Entries are plain text, without links or images.
- The web app updates itself and has no update screen, so it doesn't show the changelog.
- This adds to ADR 0007, where updating is optional. The blocking screen is for when an old version would break or lose data, and otherwise stays unused.
- Database changes must keep the oldest supported version working ([0017](0017-release-strategy.md)).

## Alternatives considered

- Raising the version by hand in a pull request before each release: easy to forget or get wrong.
- The kind of change in the commit message ([Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/)): a typing mistake can't be corrected after the merge, while a label is chosen from a list and checked before.
- Keeping the version only in the Git tag, so that CI doesn't push to `main`: the changelogs would have no versions in them.
- Separate versions for each part: more to track, with nothing gained by one developer.
- Versions by date: don't show whether an update is required.
- A changelog generated from commits: written for developers, not Users.
- One file with both languages: the app would have to separate them, and each is harder to read.
- Reading the changelog from `main`: it could show changes that aren't released yet.

## References

- [Semantic Versioning](https://semver.org/)
- [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
