<!--
Title: one plain sentence, because it becomes the commit on `main`. Example: Users can rate a beer
Remove the parts that don't apply, and these comments.
This is public: no personal data, secrets or real Users' content, in screenshots too.
-->

Closes #

**Covers:** <!-- UC-<CAP>-NN and R-<CAP>-NN, or none -->

## What changes

<!-- What is different after merging, and why if the issue doesn't say. Don't copy the issue.
     A small diagram, tree or diff if it explains it faster than words. -->

**Differs from the issue or spec:** <!-- what and why, with the comment or document that records it; or nothing -->

**Look closely at:** <!-- the riskiest or least certain part, such as an access rule, migration or workflow -->

## Evidence

<!-- What was run or seen, and its result. Say what wasn't tested.
     Bug: the test that failed before the fix. Server: the database tests, including who is refused.
     Documents only: remove this part. -->

| | Before | After |
|---|---|---|
| | | |

## Screens

<!-- Required if a screen or shared widget was added or changed, in the app or the Backoffice. Otherwise remove this part.
     Drag the images into the table. One row for each screen, and for each state that changed: loading, empty, failed.
     New screen: write "New" under Before. Add dark, wide or large text where the change looks different there.
     Movement, such as a transition: a short video. Use invented data only. -->

| Screen | Before | After |
|---|---|---|
| | | |

## Risk

- **Could break:** <!-- who or what, or nothing -->
- **To undo it:** <!-- revert this pull request; or what reverting doesn't bring back, such as deleted data or a production setting -->
- **Older Android versions:** <!-- only if the server changes: why they go on working -->
- **By hand, before or after the release:** <!-- settings, secrets, accounts; or nothing -->

## Before merging

<!-- Only what the checks on GitHub can't tell. -->

- [ ] The issue meets the [definition of done](https://github.com/carlosgalves/Hoppd/blob/main/docs/agents/issue-tracker.md#definition-of-done)
- [ ] It has the [version label](https://github.com/carlosgalves/Hoppd/blob/main/docs/adr/0016-versioning-and-changelog.md#decision) that fits: `major-version`, `minor-version`, `patch`, `documentation` or `internal`
- [ ] Every screen that was added or changed has an image above, and matches the mockup or says why not
- [ ] Both changelogs say what Users will notice, or they won't notice anything
- [ ] The maintainer read the whole diff
