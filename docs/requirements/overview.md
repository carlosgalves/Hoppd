# Requirements overview

Status: Written. The use case diagrams are done, and the order of work was decided on 2026-12-27.

How the requirements fit together. The details are in the [capability specs](./), the reasons in the [vision](vision-and-scope.md), and the limits on quality in the [non-functional requirements](non-functional.md). Terms follow the [glossary](../../GLOSSARY.md).

## Use case diagram

![Overview of Hoppd's use cases by capability, with Visitor, User and Admin as actors](use-case-diagrams/overview.svg)

Each oval stands for a group of use cases, whose numbers are below its name. "CAT 1-5" means UC-CAT-01 to UC-CAT-05. All 113 use cases are in exactly one group.

| Capability | Use cases | Diagram | Spec |
|---|---:|---|---|
| Accounts and privacy | 19 | [accounts](use-case-diagrams/accounts.svg) | [ACC](accounts/README.md) |
| Catalog | 10 | [catalog](use-case-diagrams/catalog.svg) | [CAT](catalog/README.md) |
| Ratings and reviews | 9 | [ratings](use-case-diagrams/ratings.svg) | [RAT](ratings/README.md) |
| Collections | 15 | [collections](use-case-diagrams/collections.svg) | [COL](collections/README.md) |
| Friendships and visibility | 12 | [social](use-case-diagrams/social.svg) | [SOC](social/README.md) |
| Shelves | 20 | [shelves](use-case-diagrams/shelves.svg) | [SHF](shelves/README.md) |
| Backoffice | 22 | [backoffice](use-case-diagrams/backoffice.svg) | [BO](backoffice/README.md) |
| AI and images | 4 | [ai](use-case-diagrams/ai.svg) | [AI](ai/README.md) |

Migration has no use cases, because the maintainer does it once, with the Backoffice's import and scripts.

### Actors

| Actor | Who |
|---|---|
| **Visitor** | Anyone, with or without an account |
| **User** | A Visitor who is signed in. Can do everything a Visitor can. |
| **Member, owner** | A User's role in one Shelf or collection. An owner can do everything a member can. |
| **Invited User** | A User with an open invitation to a Shelf or collection |
| **Admin** | Uses only the Backoffice, and is never a User ([ADR 0006](../adr/0006-admin-role-and-localhost-backoffice.md)) |
| **Maintainer** | Resets passwords, outside Hoppd |
| **`<<service>>`** | An outside service that takes part in the use case |

### Reading the diagrams
- A line means that the actor takes part. It doesn't show permissions: some lines from a member need the owner's permission, which the use case states.
- **`<<extend>>`** points from an optional use case to the one it can start from. Only the main ones are drawn. The links inside each use case show them all.
- Services that work in the background, such as push and error reporting, aren't actors.

### Changing a diagram
The sources are the `.drawio` files in [`use-case-diagrams/`](use-case-diagrams/), edited with [draw.io](https://www.drawio.com/). Keep them black and white. When a use case is added, renamed or removed, change its capability's diagram and the group in `overview.drawio`. Then export the images again and commit both:

```
for f in docs/requirements/use-case-diagrams/*.drawio; do
  drawio -x -f svg --theme light -b 15 -o "${f%.drawio}.svg" "$f"
done
```

With the [Flatpak version](https://flathub.org/apps/com.jgraph.drawio.desktop), write `flatpak run com.jgraph.drawio.desktop` instead of `drawio`.

## Order of work

There is no fixed order and no release plan (decided 2026-12-27, replacing the story map and the plan of 0.1.0 to 0.12.0). The work is in [issues](https://github.com/carlosgalves/Hoppd/issues), each saying what blocks it, and the maintainer picks any that isn't blocked. A release is whatever is finished when they start one ([ADR 0017](../adr/0017-release-strategy.md)), numbered as in [ADR 0016](../adr/0016-versioning-and-changelog.md). Nothing in the [vision](vision-and-scope.md#21-major-features) is cut.

### What has to be there first

| Before | These exist |
|---|---|
| The first public release | The old app's beers, imported through the Backoffice; updating Android from inside the app and the minimum version, error reports, the uptime alert, the privacy policy and reporting a problem |
| People create accounts | Data export, account deletion, recovering an account, daily backups, one practice restore, and the old app's accounts already moved |
| A User's submissions or reviews can be published | Admins can decide on them. A review can be reported from the first day others can read it. |
| 1.0.0, the public launch | Every [non-functional requirement](non-functional.md) that is a limit holds, a second practice restore and an alert were tested, and the privacy policy matches what was built |

Until the Backoffice has a screen for something urgent, the maintainer uses a script. It calls the same database functions, which also record the history (R-BO-49).

### Features that depend on each other

Some use cases reach into several features. **An option that leads to something not built yet isn't shown.** Whichever feature is built second adds the connection, unless it has an issue of its own.

| What | Grows with |
|---|---|
| Exporting data and deleting an account (UC-ACC-15, 16) | Every feature that stores something about a User |
| Privacy policy (UC-ACC-17) | Every new kind of data or outside service |
| Finding and viewing beers (UC-CAT-01, 03) | Ratings, submissions, friends, Shelves |
| Rating a beer (UC-RAT-01, 06) | Built-in collections, friends, Shelves, reviews |
| Collections (UC-COL-01, 02, 07, 08) | Profiles of others, collections people make |
| Profiles (UC-ACC-09, UC-SOC-02) | Favourites, reviews, collections |
| Merging duplicates (UC-BO-15) | Everything that refers to a beer |

**Accounts that already exist** get what R-ACC-31 gives new ones when it ships: the built-in collections, an invite link and a personal Shelf. When push arrives, they are asked about it as in R-ACC-42.

## References

- [ADR 0008: Documentation strategy](../adr/0008-documentation-strategy.md)
- [ADR 0009: Offline-first and realtime](../adr/0009-offline-first-and-realtime.md), [ADR 0016: Versioning and changelog](../adr/0016-versioning-and-changelog.md) and [ADR 0017: Release strategy](../adr/0017-release-strategy.md)
- [Vision and scope](vision-and-scope.md) and [non-functional requirements](non-functional.md)
- [draw.io](https://www.drawio.com/)
- [draw.io on Flathub](https://flathub.org/apps/com.jgraph.drawio.desktop)
- [UML specification](https://www.omg.org/spec/UML/)
