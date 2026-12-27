# 0022: Branches and pull requests

- **Status:** Accepted
- **Date:** 2026-12-26
- **Amended:** 2026-12-27 (a label on each pull request sets the version; CI creates the tags)
- **Decision owner:** Maintainer

## Context

[ADR 0017](0017-release-strategy.md) keeps `main` always releasable, with short branches and no release branches. It leaves open how a change gets into `main`. One person merges everything, with help from AI agents, so there is no second reviewer. The checks have to do that work.

## Decision

- **`main` is the only permanent branch.** It always holds a version that could be delivered, which isn't necessarily the one in production.
- **Every change lives in a short branch**, whose name describes it, such as `rate-beer-offline`. There are no required prefixes.
- **Going to production is a separate, manual decision:** the maintainer starts a release of a version that CI has tagged on `main` ([0017](0017-release-strategy.md)). Some tests run only then ([CI/CD](../operations/ci-cd.md#checks)).
- **Every change reaches `main` through a pull request**, documentation included. The maintainer merges it once the checks pass.
- **Pull requests are squashed:** each becomes one commit on `main`. The branch is then deleted.
- **Every pull request has one version label**, such as `minor-version` or `documentation`, from which CI sets the version ([0016](0016-versioning-and-changelog.md)).
- **One pull request is one change** that makes sense alone and can be reverted alone. A migration is in the same one as the code that needs it.
- **GitHub enforces this** with [rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets), which are free for public repositories:
  - `main`: a pull request, passing checks and an up-to-date branch are required. Only squashing is allowed. Force pushes and deletion are blocked. No approval is required, because nobody can approve their own pull request. Only the GitHub App that raises the version may [go around this](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/creating-rulesets-for-a-repository), to push its commit.
  - tags `v*`: can't be moved or deleted.
- **Until the repository is on GitHub** ([0004](0004-free-personal-project-no-stores.md)), there are no pull requests. Code uses a branch, passes `tool/check.sh`, and is squashed into `main` locally. Documentation may still be committed straight to `main`.

How to do it, step by step, is in [CI/CD](../operations/ci-cd.md#from-a-change-to-main).

## Assumptions to confirm

- **Commit messages stay plain sentences**, as they are now. The squashed commit takes the pull request's title.
- **Only the maintainer merges and starts releases.** AI agents may open pull requests and suggest the version label.
- **An urgent fix has no process of its own:** it is a branch from `main` with the label `patch`, then a release.

## Consequences

- `main` reads as a list of finished changes and the versions they made, and each can be reverted with one commit.
- The steps inside a branch are lost from `main`, but stay visible in the pull request.
- A small documentation fix also needs a pull request.
- Unfinished work can be merged only if nobody can reach it ([0018](0018-no-feature-flag-service.md)). Otherwise an urgent fix would release it too.

## Alternatives considered

- Pushing documentation straight to `main`: less work, but GitHub can't enforce the difference well.
- Keeping every commit of a branch: more detail, but half-finished commits on `main` may not pass the checks.
- A `dev` branch before `main`, as in [Git Flow](https://nvie.com/posts/a-successful-git-branching-model/): a second copy of `main` to keep in step. The version tag already separates what is finished from what is in production.
- `staging` and `qa` branches: useful only with an environment for each, and Hoppd has none ([0010](0010-local-and-production-environments.md)).
- [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/): mostly useful for generating changelogs and versions. Hoppd writes changelogs by hand and sets versions from labels ([0016](0016-versioning-and-changelog.md)).

## References

- [GitHub rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets) and [their rules](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)
- [Squashing pull requests](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/configuring-pull-request-merges/configuring-commit-squashing-for-pull-requests)
- [Trunk-based development: short-lived branches](https://trunkbaseddevelopment.com/short-lived-feature-branches/)
