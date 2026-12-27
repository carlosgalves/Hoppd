# Domain model

Status: Accepted on 2026-12-25

The concepts Hoppd deals with, what is known about each, and how they relate. It is a **conceptual** model: it describes the subject, not the software. It has no data types, IDs, classes or tables. Those come later, in the code and the database schema.

The [specs](../../requirements/) hold the rules and win if the two differ. Terms follow the [glossary](../../../GLOSSARY.md).

## Overview

![Beer and User are linked through ratings, collections and purchases on a Shelf.](overview.svg)

This shows only the main concepts and links. The diagrams below have the rest.

## How to read the diagrams

- The numbers on a line say how many: `1`, `0..1` (none or one), `0..*` (any number).
- A slash, as in "/ overall", marks something Hoppd works out.
- A filled diamond means the part is deleted with the whole. A hollow triangle means "is a kind of".
- A concept can be in several of the smaller diagrams, but its details are in only one: Beer, Vessel, Country and the tags in the Catalog, User in People, and Shelf in Shelves and members.
- The diagrams don't show which details are optional. The Data section of each spec does.
- Many links to a User allow none because the record outlives a deleted account (R-ACC-53).

## Diagrams

### Catalog

![Beers with their breweries, family, style, country, tags, barcodes and vessels.](catalog.svg)

### Ratings

![A rating of a beer, with its review, tags, likes and reports.](ratings.svg)

### Collections

![A collection with its entries, memberships and invitations.](collections.svg)

### People

![A User with friendships, friend requests, invite link, notifications and Splitwise account. An Admin with history entries.](people.svg)

### Shelves and members

![A Shelf with its owner, memberships and invitations.](shelf-members.svg)

### Beer on a Shelf

![Purchases on a Shelf, the drinks taken from them, Splitwise expenses and the removal log.](shelf-beer.svg)

The sources are the `.drawio` files in this folder. Export a diagram again after a change, as described in the [requirements overview](../../requirements/overview.md#changing-a-diagram).

## Full model

![Every concept with its details, and the links between them.](domain-model.svg)

This has every concept, but leaves out 11 minor links to a User to stay readable. The smaller diagrams show them:

- who linked a barcode, suggested a tag or reported a review
- who added a collection entry or a purchase, or recorded a drink
- who sent an invitation to a collection or Shelf, or a Splitwise expense
- who had bought the beer in a removal log entry, and who removed it

When a concept changes, change it both here and in its smaller diagram.

## Kinds and statuses

| Concept | Detail | Can be |
|---|---|---|
| Beer, Brewery | Status | Pending, verified, rejected |
| Barcode | Status | Pending, approved |
| Report | Status | Open, settled |
| Report, hidden Review | Reason | Spam, offensive, not about the beer |
| User, Collection | Visibility | Public, friends only, private |
| Collection | Kind | Rated Beers, Wishlist, Favourites, custom |
| Shelf | Kind | Personal, group, return |
| Collection membership | Permissions | Add beers, remove any beer, edit the name and description, invite friends |
| Shelf membership | Permissions | Record drinks, add beer, remove other people's beer, edit its notes and price, invite friends |

## Choices behind the model

| Choice | Why |
|---|---|
| **User** and **Admin** are separate | An Admin isn't a User ([ADR 0006](../../adr/0006-admin-role-and-localhost-backoffice.md)). An Admin's work on the Catalog is recorded only as history entries. |
| Collections and Shelves each have their own memberships and invitations | Their permissions differ (R-COL-31, R-SHF-36). |
| A **Suggested tag** isn't a Review tag yet | Several Users can suggest the same name (R-RAT-32). |
| A **Barcode** here is one User's or Admin's link from a number to a beer | Several Users can link the same number, even to different beers, until an Admin decides (R-BO-20). |
| A removal log entry has the beer's name, not a link to it | The log outlives the beer (R-SHF-07). |

## Rules the diagrams can't show

**Catalog**
- A beer with a style has that style's main family (R-CAT-02). A style's main family isn't repeated among the others it appears in (R-BO-43).
- A beer's main brewery isn't also a collaborating one (R-CAT-09).
- An approved barcode leads to one beer (R-CAT-27).
- Being similar works in both directions, and a style isn't similar to itself (R-CAT-45).
- Names of reference data need English. Descriptions can be in either language (R-CAT-05, R-CAT-08).

**Ratings**
- A rating without an author is anonymised: its User deleted their account. It keeps its approved tags although its review is gone (R-RAT-46).
- If a hidden review is replaced by a new one on the same rating, the new one is hidden too (R-RAT-43).
- A User likes or reports a review at most once, and never reports their own (R-RAT-35, R-RAT-39).

**Collections and social**
- Every User has exactly one of each built-in collection, and any number of custom ones (R-COL-01, R-COL-05).
- Only custom collections have members, invitations and descriptions. Built-in ones take the profile's visibility (R-COL-17).
- A beer is in a collection at most once (R-COL-08). Favourites holds at most 5 (R-COL-04).
- Two Users have at most one friendship and one open request between them (R-SOC-12, R-SOC-14).
- Closed friend requests aren't kept, and invitations exist only while they are open (R-SOC-13).

**Shelves**
- Every User has exactly one personal Shelf (R-SHF-01). Only group Shelves have members, invitations and a removal log.
- A return Shelf comes from one group Shelf, and a person has at most one for each (R-SHF-26). It stays if the group Shelf is deleted (R-SHF-27).
- The owner of a Shelf or collection has no membership of it: they can do everything, so they need no permissions.
- A purchase's units left are its units minus those drunk. Units that are removed or returned are taken off its units.
- Everything in one Splitwise expense comes from one Shelf and one buyer (R-SHF-44).
- A drink is still split by the same number of people after one of them deletes their account (R-SHF-55).

## References

- Specs: [Accounts](../../requirements/accounts/README.md), [Catalog](../../requirements/catalog/README.md), [Ratings](../../requirements/ratings/README.md), [Collections](../../requirements/collections/README.md), [Social](../../requirements/social/README.md), [Shelves](../../requirements/shelves/README.md), [Backoffice](../../requirements/backoffice/README.md)
- [ADR 0005: Shelves track beer, Splitwise handles money](../../adr/0005-shelves-track-beer-splitwise-handles-money.md)
- Old domain model, the starting point (not published)
- [OMG Unified Modeling Language](https://www.omg.org/spec/UML/)
