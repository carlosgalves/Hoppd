---
name: Bug
about: Something that doesn't do what the spec says
title: "CODE: "
labels: bug, needs-triage
---

<!-- Title: <CODE>: <What goes wrong, and where> -->

**Severity:** <critical, major or minor>

<!-- critical: loses or exposes data, or nobody can use Hoppd. major: blocks a main flow. minor: the rest. -->

## What happens

<!-- Never paste personal data, tokens or a real User's content. -->

**Steps:**
1.

**Expected:** <!-- with the rule or use case that says so: R-<CAP>-NN, UC-<CAP>-NN step N -->

**Actual:**

**How often:** <!-- always, sometimes, once -->

## Where

- **App and version:**
- **Device, system or browser:**
- **Signed in as:** <!-- visitor, User, member, owner, Admin -->
- **Connection:** <!-- online, offline, changes waiting to be sent -->
- **Evidence:** <!-- Sentry link, screenshot, message -->

## Cause

<!-- Filled in once it is known, before fixing it. Say whether other places have the same mistake. -->

## Acceptance criteria

- [ ] The steps above give the expected result
- [ ] A test failed before the fix and passes after it
- [ ] <!-- data that is already wrong is repaired, or there is none -->

## Tests

**Test first** ([test-driven development](https://github.com/carlosgalves/Hoppd/blob/main/docs/adr/0024-testing.md)): the test that shows the bug fails before the fix.

| Proves | Kind |
|---|---|
| | |

## Tasks

- [ ] Write the test that shows the bug
- [ ] Fix it

## Open questions

<!-- If the spec doesn't say what should happen, settle that first and change the spec. -->
