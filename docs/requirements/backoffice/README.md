# Backoffice (`BO`)

Status: Accepted on 2026-12-24 (details of families and styles added on 2026-12-25; IDs in the import file, R-BO-54, on 2026-12-27)

How Admins review what Users submit, suggest and report, build and maintain the Catalog, and remove accounts. Supports BO-3 in the [vision](../vision-and-scope.md). Terms follow the [glossary](../../../GLOSSARY.md).

In this spec, IDs such as `R-BO-01` belong to the Backoffice. `BO-1` to `BO-5` alone are the vision's business objectives.

**Covered elsewhere:**
- What each status means, and the rules for verifying, rejecting, merging and deleting: [Catalog spec](../catalog/README.md).
- What a decision does to suggested tags, reports and reviews: [ratings spec](../ratings/README.md), R-RAT-28 to R-RAT-45.
- What removing an account deletes and keeps: [accounts spec](../accounts/README.md), R-ACC-53 to R-ACC-57.
- AI help and image clean-up while adding or reviewing: [AI spec](../ai/README.md).
- Moving data from the existing app: [migration spec](../../../.scratch/migration/spec.md).
- Why the Backoffice is separate and runs only on localhost: [ADR 0006](../../adr/0006-admin-role-and-localhost-backoffice.md).

## Data

Beers and breweries have the fields in the [Catalog spec](../catalog/README.md#data).

### Reference data

| Kind | Fields | Belongs to |
|---|---|---|
| Family | Name, description | |
| Style | Name, description, typical ABV, IBU and colour, similar styles | One main family. Can also appear in others (R-CAT-43). |
| Property tag, review tag | Name, up to 30 characters | |
| Vessel | Name | |
| Country | Name, two-letter [ISO 3166-1](https://www.iso.org/iso-3166-country-codes.html) code. The flag comes from the code. | |

Every name is required in English and optional in `pt-PT` (R-CAT-05). Except for tags, names have up to 50 characters.

### History entry

| Field | Required | Notes |
|---|:---:|---|
| Date and time | ✓ | |
| Admin | ✓ | The email address of the Admin account |
| Action | ✓ | Such as verified, merged or hidden |
| Item | | What it was done to, by name, with a link while it exists |
| Changes | | Each changed field, before and after |
| Reason | | If one was given |

### Import file

A CSV file of either breweries or beers, in UTF-8, with a header row and up to 1,000 rows. The columns are the fields in the Catalog spec, and the Backoffice offers an empty template for each kind.

- A column that takes several values, such as aliases or tags, separates them with `|`.
- Countries are given by code. Breweries, families, styles, vessels and tags are given by their English or display name.
- An image is given by its file name, and the image files are chosen together with the CSV. The Backoffice converts them as it does when a beer is added ([ADR 0012](../../adr/0012-storage-buckets.md)).
- An optional `id` column gives a beer or brewery the ID it had elsewhere (R-BO-54).

Not included: resetting passwords (Users do it by email, R-ACC-24), appointing Admins, levels of Admin, suspending or warning a User, browsing Users, messages to Users, email or push alerts for Admins, scheduled imports, changing existing beers by import, undoing an import or a merge, a Portuguese version, and a phone layout.

## Rules

### Access
- **R-BO-01** The Backoffice is an app of its own that runs only on `localhost` ([ADR 0006](../../adr/0006-admin-role-and-localhost-backoffice.md)).
- **R-BO-02** Only an Admin account can sign in, with its email address and password. Google isn't offered. Anyone else is refused, and is told that the account can't use the Backoffice only after entering the right password.
- **R-BO-03** All Admin accounts have the same powers. Admin accounts and their passwords are managed directly in Supabase Auth, not in the Backoffice.
- **R-BO-04** An Admin stays signed in until they sign out. An account that stops being an Admin loses access within an hour.
- **R-BO-05** The Backoffice is in English only and designed for desktop screens.
- **R-BO-06** Admins see only this about Users:
  - the username of whoever submitted a beer or brewery, linked a barcode or suggested a tag that is waiting
  - reviews as R-RAT-45 allows, with their author's username
  - the username and avatar of an account they are about to remove (R-BO-46)

  They never see who reported a review, email addresses, individual ratings, collections, friendships or Shelves.

### Overview
- **R-BO-07** The overview shows how many entries wait in each queue and how long the oldest has waited.
- **R-BO-08** It also shows totals: Users, verified beers, ratings, personal Shelves and group Shelves. Unfinished accounts and Admin accounts don't count as Users. Nothing there is about an individual User.
- **R-BO-09** The figures are those at the time the page was opened or refreshed. Admins get no notifications.

### Queues
- **R-BO-10** There are four queues, each with the oldest entry first:

  | Queue | One entry for | Dated by |
  |---|---|---|
  | Beers and breweries | Each pending beer or brewery | When it was submitted |
  | Suggested tags | Each suggested name (R-RAT-32) | Its first suggestion |
  | Barcode links | Each barcode with pending links | Its first link |
  | Reported reviews | Each review with open reports | Its first open report |

- **R-BO-11** Editing an entry doesn't change its place in the queue. It leaves when an Admin decides on it, or when what it is about no longer exists.
- **R-BO-12** A decision applies only to the version the Admin was looking at. If the entry changed in the meantime, nothing is decided, and the Admin sees the new version first.

### Reviewing beers and breweries
- **R-BO-13** An Admin can correct any detail of a pending beer or brewery. It stays pending, and the submitter isn't notified of the correction.
- **R-BO-14** When a pending beer has pending breweries, main or collaborating, the Admin can verify them all in one step. Either all are verified or none is. A rejected brewery has to be verified by itself.
- **R-BO-15** Next to a submission, and while adding a beer or brewery, the Backoffice shows possible duplicates of any status: those with a similar name, comparing original names and aliases too, or the same barcode. Beers of the same brewery come first. Duplicates never block anything.
- **R-BO-16** Rejecting a brewery doesn't reject the pending beers that use it. Before confirming, the Admin sees those beers and can reject them in the same step, with the same reason. Any that stay are marked in the queue, because they can't be verified (R-CAT-13) until they have another brewery or this one is verified.
- **R-BO-17** The reason for a rejection is optional, up to 500 characters, and shown to the submitter as the Admin wrote it.
- **R-BO-18** An Admin can reject all of a User's pending beers and breweries at once, with one optional reason. The User is notified of each one (R-CAT-20). Their barcode links to other beers and their suggested tags stay in their queues.

### Barcode links
- **R-BO-19** The queue holds links to verified beers. A link to a pending beer is decided together with the beer (R-CAT-30).
- **R-BO-20** Approving a link settles the whole entry: the barcode leads to that beer for everyone, and every other pending link for it is deleted. If the links point to different beers, the Admin chooses one or rejects them all.
- **R-BO-21** Users aren't notified of decisions on barcode links.
- **R-BO-22** A beer can't be verified with a barcode that already leads to another beer. The Admin first merges the two beers, moves the barcode to this beer or takes it off.

### Suggested tags
- **R-BO-23** Before approving a suggested tag, the Admin can correct its name and add a `pt-PT` name. If the name is already taken (R-CAT-04), the tag can only be merged or rejected.
- **R-BO-24** A suggested tag can be merged only into an approved review tag.

### Reported and hidden reviews
- **R-BO-25** For a reported review, the Admin sees the beer, the text and tags, its author's username, and how many people gave each reason.
- **R-BO-26** Hiding a review needs a reason: spam, offensive or not about the beer. The one reported most is chosen already. The author sees it in their own language.
- **R-BO-27** Hidden reviews are listed apart from the queues, and can be restored from there. Those that changed since they were hidden are marked and come first.

### Maintaining the Catalog
- **R-BO-28** An Admin can find any beer or brewery, whatever its status. Search works as in R-CAT-32. Filters include status and what is missing: image, description, or a description in English or `pt-PT`.
- **R-BO-29** An Admin can add beers and breweries, which start as verified (R-CAT-11), with the same required fields as a submission. A brewery can be added in the middle of adding a beer.
- **R-BO-30** An Admin can edit any detail of a beer or brewery in any status. Editing never changes the status. A verified beer can only be given verified breweries. The submitter isn't notified.
- **R-BO-31** A pending or verified beer can be merged into a verified beer, and a brewery into a verified brewery. The Admin chooses which one survives. A merge can't be undone.
- **R-BO-32** After a merge, the surviving item keeps its own details. The other's display name, original name and aliases become aliases of it.
- **R-BO-33** Merging breweries moves all beers of the duplicate, brewed or in collaboration, to the surviving one. If that gives a beer the same brewery twice, it is kept once, as the main brewery if it was that. Old links to the duplicate open the surviving brewery.
- **R-BO-34** When a pending beer is merged, the barcodes submitted with it are approved for the surviving beer, except any that already lead to another beer.
- **R-BO-35** Only verified beers and breweries can be deleted, and only while nothing refers to them (R-CAT-25). Pending ones are rejected or merged instead.

### Importing
- **R-BO-36** An import only adds. It never changes or deletes what is in the Catalog.
- **R-BO-37** Nothing is saved until the Admin has seen a preview, where each row is ready, has errors or is a possible duplicate (R-BO-15). Repeats within the file count as duplicates.
- **R-BO-38** Rows with errors are never imported. Possible duplicates are left out unless the Admin includes them one by one. The other rows can be imported without them.
- **R-BO-39** A beer's breweries must be verified in the Catalog, so breweries are imported first. If two have the same name, the Admin chooses one in the preview. Families, styles, tags, vessels and countries must exist too; an import never creates them.
- **R-BO-40** The chosen rows are all imported or none is. Imported beers and breweries start as verified.
- **R-BO-54** A row can give its beer or brewery an ID, which has to be a UUID. Without one, Hoppd makes it. A row has an error if its ID isn't valid, is already in the Catalog or is repeated in the file.

### Reference data
- **R-BO-41** An Admin can add, edit and delete families, styles, property tags, review tags, vessels and countries. Names follow R-CAT-04, comparing English names without case or accents. Vessels have unique names too.
- **R-BO-42** A new name appears everywhere at once. A tag can't change from one kind to the other.
- **R-BO-43** An Admin chooses a style's main family and the others it appears in. The main one can't be repeated among the others. Changing where else it appears changes no beer. Moving a style to another main family moves its beers to that family too. The Admin is told how many before confirming.
- **R-BO-44** Something in use can't be deleted (R-CAT-25). For a family that includes having styles, or styles that appear in it. Being similar to another style doesn't count as being in use.
- **R-BO-45** A tag can be merged into another of the same kind, which takes its place wherever it was used, without duplicates. Nobody is notified, and it can't be undone. Other reference data can't be merged.

### Removing an account
- **R-BO-46** The Admin finds an account by typing its whole username, ignoring case. There is no list of Users and no partial search. Admin accounts and unfinished accounts are never found.
- **R-BO-47** Removing an account needs a reason of up to 500 characters, which can't contain the username, and typing the username to confirm. It has the same effects as the User deleting it (R-ACC-53, R-ACC-57), at once and for good.
- **R-BO-48** The User isn't told in advance, and the reason isn't shown to them. They can sign up again.

### History
- **R-BO-49** Every change an Admin makes in the Backoffice adds an entry to the history. Viewing, searching, and signing in or out don't.
- **R-BO-50** Nobody can edit or delete entries in the Backoffice. They are kept for good, even if the item is deleted.
- **R-BO-51** Entries never hold a username, or a review's text. Removing an account records only the date, the Admin and the reason.
- **R-BO-52** One action makes one entry, even if it affects several items, such as an import or rejecting all of a User's submissions. The entry lists them.

### Two people changing the same thing
- **R-BO-53** If something was changed by someone else since the Admin opened it, saving is stopped. The Admin sees both versions and chooses again. Nothing is overwritten silently.

## State diagrams

The Backoffice adds no statuses of its own. See the diagrams for [beers and breweries](../catalog/README.md#beer-and-brewery-status), [barcode links](../catalog/README.md#barcode-link), [reviews](../ratings/README.md#moderation-of-a-review) and [suggested tags](../ratings/README.md#suggested-tag).

## User stories

### US-BO-01: Keep the Backoffice to Admins
As an Admin, I want only Admin accounts to get in, so that nobody else can change the Catalog or see what I see.

- **01.1** Given a User's email address and right password, when they sign in to the Backoffice, then they are refused and told the account can't use it.
- **01.2** Given a wrong password for an Admin account, when someone signs in, then the message doesn't say that the account exists or is an Admin.
- **01.3** Given a User's session, when it is used to call a Backoffice action directly, then nothing is changed or returned.

Rules: R-BO-01 to R-BO-05 · Use cases: [UC-BO-01](use-cases/UC-BO-01-sign-in.md), [UC-BO-02](use-cases/UC-BO-02-sign-out.md)

### US-BO-02: See what needs me
As an Admin, I want to see what is waiting, so that I know where to start and nothing is forgotten.

- **02.1** Given 3 pending beers and 1 pending brewery, when I open the overview, then the beers and breweries queue shows 4.
- **02.2** Given a review with 3 open reports, when I open the overview, then it counts once.
- **02.3** Given someone hasn't finished signing up with Google, when I see the total of Users, then they aren't in it.
- **02.4** Given every queue is empty, when I open the overview, then I'm told nothing is waiting.

Rules: R-BO-06 to R-BO-11 · Use case: [UC-BO-03](use-cases/UC-BO-03-view-overview.md)

### US-BO-03: Review a submission
As an Admin, I want to check, correct and decide on a submitted beer or brewery, so that the Catalog grows without mistakes.

- **03.1** Given a pending beer with a wrong ABV, when I correct it and verify the beer, then everyone sees the right ABV and the submitter is notified only that it was verified.
- **03.2** Given a pending beer with a pending brewery, when I verify both in one step, then both are visible to everyone.
- **03.3** Given a pending beer with a rejected collaborating brewery, when I look at it, then I can't verify it and I see why.
- **03.4** Given the submitter changed the beer after I opened it, when I verify it, then it isn't verified and I see the new version.
- **03.5** Given I reject a brewery with the reason "Closed in 1990", when its submitter opens it, then they see that reason.
- **03.6** Given a verified beer with a similar name, when I open the submission, then I see that beer and can merge the two.
- **03.7** Given a submitted beer has a barcode that leads to another beer, when I try to verify it, then I first have to settle the barcode.

Rules: R-BO-12 to R-BO-17, 22 · Use cases: [UC-BO-04](use-cases/UC-BO-04-review-beer.md), [UC-BO-05](use-cases/UC-BO-05-review-brewery.md)

### US-BO-04: Clear out bad submissions
As an Admin, I want to reject everything a User has pending, so that spam doesn't cost me one decision each.

- **04.1** Given a User has 8 pending submissions, when I reject them all, then all 8 are rejected with the same reason and leave the queue.
- **04.2** Given the same User also has verified beers, when I reject all their pending ones, then the verified beers don't change.

Rules: R-BO-18 · Use case: [UC-BO-06](use-cases/UC-BO-06-reject-all-from-user.md)

### US-BO-05: Decide on suggested tags
As an Admin, I want to approve, merge or reject suggested tags, so that the list stays useful and free of repeats.

- **05.1** Given three Users suggested "Smokey", when I approve it as "Smoky", then all three reviews show "Smoky" to everyone who can see them.
- **05.2** Given the tag "Citrus" exists, when I correct a suggestion to "Cítrus", then I can't approve it and am offered to merge it.
- **05.3** Given I reject a tag, when the suggester opens their review, then the tag is gone and the text is still there.

Rules: R-BO-23, 24, R-RAT-31 to R-RAT-33 · Use case: [UC-BO-07](use-cases/UC-BO-07-decide-suggested-tag.md)

### US-BO-06: Decide on barcode links
As an Admin, I want to check the barcodes Users link, so that a scan opens the right beer.

- **06.1** Given two Users linked a barcode to different beers, when I approve one, then the barcode opens that beer for both of them.
- **06.2** Given I reject a link, when its User scans the barcode again, then it is treated as unknown.

Rules: R-BO-19 to R-BO-21 · Use case: [UC-BO-08](use-cases/UC-BO-08-decide-barcode-link.md)

### US-BO-07: Settle reported reviews
As an Admin, I want to hide reviews that don't belong and restore them if they are fixed, so that Hoppd stays pleasant without losing honest reviews.

- **07.1** Given a review reported twice as spam and once as offensive, when I open it, then I see those numbers but not who reported it.
- **07.2** Given I hide a review, when others open the beer, then its scores still count but its text is gone.
- **07.3** Given I dismiss the reports, when another User reports the review later, then it is back in the queue.
- **07.4** Given the author edited a hidden review, when I open the hidden reviews, then it is marked as changed and comes first.
- **07.5** Given I hide a review as "offensive", when its author reads in Portuguese, then the reason is in Portuguese.

Rules: R-BO-25 to R-BO-27, R-RAT-40 to R-RAT-45 · Use cases: [UC-BO-09](use-cases/UC-BO-09-settle-reported-review.md), [UC-BO-10](use-cases/UC-BO-10-restore-review.md)

### US-BO-08: Maintain beers and breweries
As an Admin, I want to add, correct and delete beers and breweries, so that the Catalog is complete and right.

- **08.1** Given I add a beer, when I save it, then everyone can find it at once and it has no submitter.
- **08.2** Given I filter by "no image", when results show, then every beer lacks an image.
- **08.3** Given another Admin saved the same beer after I opened it, when I save, then theirs isn't overwritten and I see both versions.
- **08.4** Given a beer has a rating, when I try to delete it, then I'm told it is in use, but not by whom.
- **08.5** Given I edit a verified beer, when I choose its brewery, then only verified breweries are offered.

Rules: R-BO-28 to R-BO-30, 35, 53 · Use cases: [UC-BO-11](use-cases/UC-BO-11-find-beer-or-brewery.md) to [UC-BO-14](use-cases/UC-BO-14-edit-beer-or-brewery.md), [UC-BO-16](use-cases/UC-BO-16-delete-beer-or-brewery.md)

### US-BO-09: Merge duplicates
As an Admin, I want to merge two entries for the same beer or brewery, so that its ratings are in one place.

- **09.1** Given beer A has 3 ratings and beer B has 2, all from different people, when I merge B into A, then A has 5 ratings and an old link to B opens A.
- **09.2** Given a beer brewed by X with X-duplicate as collaborator, when I merge X-duplicate into X, then X is the main brewery and no longer a collaborator.
- **09.3** Given I merged "Super Bock Stout Preta" into "Super Bock Stout", when someone searches for "preta", then the surviving beer is in the results.
- **09.4** Given a rejected beer, when I choose what to merge, then it isn't offered.

Rules: R-BO-31 to R-BO-34, R-CAT-26 · Use case: [UC-BO-15](use-cases/UC-BO-15-merge-duplicates.md)

### US-BO-10: Fill the Catalog from a file
As an Admin, I want to import beers and breweries from a CSV file, so that Hoppd is useful from its first day.

- **10.1** Given a file with 100 rows, 4 of them with errors, when I open the preview, then I see what is wrong in each of the 4 and can import the other 96.
- **10.2** Given I imported a file whose rows have no IDs, when I import it again, then every row is a possible duplicate and nothing is added unless I include it.
- **10.3** Given a beer's brewery isn't in the Catalog, when I open the preview, then that row has an error naming the brewery.
- **10.4** Given saving fails halfway, when I look at the Catalog, then no row was added.
- **10.5** Given a row names an image that I didn't choose, when I open the preview, then that row has an error.
- **10.6** Given a row has an ID, when it is imported, then the beer has that ID; and when I import the same file again, then that row has an error.

Rules: R-BO-36 to R-BO-40, 54 · Use case: [UC-BO-17](use-cases/UC-BO-17-import-csv.md)

### US-BO-11: Maintain the reference data
As an Admin, I want to manage families, styles, tags, vessels and countries, so that beers are classified consistently.

- **11.1** Given the family Stout exists, when I add a family "stout", then I'm told the name is taken.
- **11.2** Given a style with 12 beers, when I move it to another family, then I'm told 12 beers will move, and they do.
- **11.3** Given a vessel is used in a rating, when I try to delete it, then I'm told it is in use.
- **11.4** Given a tag without a `pt-PT` name, when I add one, then people reading in Portuguese see it.
- **11.5** Given a review has both "Hoppy" and "Hops", when I merge "Hops" into "Hoppy", then the review has "Hoppy" once.
- **11.6** Given Berliner Weisse belongs to Sour & Wild, when I make it also appear in Wheat Beer, then its beers are found in both families, and their family is still Sour & Wild.
- **11.7** Given a style appears in a family, when I try to delete that family, then I'm told it is in use.
- **11.8** Given I make Helles similar to Pilsner, when I open Pilsner, then Helles is among its similar styles.

Rules: R-BO-41 to R-BO-45 · Use cases: [UC-BO-18](use-cases/UC-BO-18-add-or-edit-reference-data.md), [UC-BO-19](use-cases/UC-BO-19-delete-reference-data.md), [UC-BO-20](use-cases/UC-BO-20-merge-tags.md)

### US-BO-12: Remove an account
As an Admin, I want to remove an account that abuses Hoppd, so that other people aren't bothered by it.

- **12.1** Given I type part of a username, when I search, then nothing is found.
- **12.2** Given the reason contains the username, when I try to continue, then I'm asked to take it out.
- **12.3** Given I removed an account, when I open the history, then I see the date and the reason, but not the username.
- **12.4** Given the User owned a group Shelf with members, when I remove their account, then the longest-standing member owns it.
- **12.5** Given the User renamed themself after I found them, when I confirm, then nothing is removed and I have to find them again.

Rules: R-BO-46 to R-BO-48 · Use case: [UC-BO-21](use-cases/UC-BO-21-remove-account.md)

### US-BO-13: Look back at what was done
As an Admin, I want a history of every change, so that I can explain or correct a past decision.

- **13.1** Given I changed a beer's ABV from 5 % to 6 %, when I open the history, then I see both values, the date and my account.
- **13.2** Given I imported 96 beers, when I open the history, then there is one entry, listing them.
- **13.3** Given any entry, when I open it, then I have no option to edit or delete it.
- **13.4** Given I hid a review, when I open that entry, then I see the beer and the reason, but not the text or its author.

Rules: R-BO-49 to R-BO-52 · Use case: [UC-BO-22](use-cases/UC-BO-22-view-history.md)

## Use cases

![Backoffice use case diagram](../use-case-diagrams/backoffice.svg)

How to read it: [requirements overview](../overview.md#reading-the-diagrams).

| ID | Name | Primary actor |
|---|---|---|
| [UC-BO-01](use-cases/UC-BO-01-sign-in.md) | Sign in to the Backoffice | Admin |
| [UC-BO-02](use-cases/UC-BO-02-sign-out.md) | Sign out of the Backoffice | Admin |
| [UC-BO-03](use-cases/UC-BO-03-view-overview.md) | View the overview | Admin |
| [UC-BO-04](use-cases/UC-BO-04-review-beer.md) | Review a submitted beer | Admin |
| [UC-BO-05](use-cases/UC-BO-05-review-brewery.md) | Review a submitted brewery | Admin |
| [UC-BO-06](use-cases/UC-BO-06-reject-all-from-user.md) | Reject all of a User's submissions | Admin |
| [UC-BO-07](use-cases/UC-BO-07-decide-suggested-tag.md) | Decide on a suggested tag | Admin |
| [UC-BO-08](use-cases/UC-BO-08-decide-barcode-link.md) | Decide on a barcode link | Admin |
| [UC-BO-09](use-cases/UC-BO-09-settle-reported-review.md) | Settle a reported review | Admin |
| [UC-BO-10](use-cases/UC-BO-10-restore-review.md) | Restore a hidden review | Admin |
| [UC-BO-11](use-cases/UC-BO-11-find-beer-or-brewery.md) | Find a beer or brewery | Admin |
| [UC-BO-12](use-cases/UC-BO-12-add-beer.md) | Add a beer | Admin |
| [UC-BO-13](use-cases/UC-BO-13-add-brewery.md) | Add a brewery | Admin |
| [UC-BO-14](use-cases/UC-BO-14-edit-beer-or-brewery.md) | Edit a beer or brewery | Admin |
| [UC-BO-15](use-cases/UC-BO-15-merge-duplicates.md) | Merge duplicates | Admin |
| [UC-BO-16](use-cases/UC-BO-16-delete-beer-or-brewery.md) | Delete a beer or brewery | Admin |
| [UC-BO-17](use-cases/UC-BO-17-import-csv.md) | Import from a CSV file | Admin |
| [UC-BO-18](use-cases/UC-BO-18-add-or-edit-reference-data.md) | Add or edit reference data | Admin |
| [UC-BO-19](use-cases/UC-BO-19-delete-reference-data.md) | Delete reference data | Admin |
| [UC-BO-20](use-cases/UC-BO-20-merge-tags.md) | Merge tags | Admin |
| [UC-BO-21](use-cases/UC-BO-21-remove-account.md) | Remove an account | Admin |
| [UC-BO-22](use-cases/UC-BO-22-view-history.md) | View the history | Admin |

**In every use case,**
- if the connection fails, the Backoffice says so, keeps what the Admin entered and offers to try again. It doesn't work offline.
- if the Admin account has lost its access, the Backoffice changes nothing and returns to signing in.
- a change is recorded in the history together with the change itself, or neither is saved.

## Privacy
- **What Admins see:** R-BO-06. The privacy policy must say so.
- **Export:** nothing here belongs to a User. What they submitted, suggested or wrote is in the other specs' exports.
- **Account deletion:** history entries stay. They hold no username, but do hold the names and details of beers and breweries the User submitted, even ones deleted with the account. The privacy policy must say this too.
- **Outside services:** none, apart from those in the [AI spec](../ai/README.md).

## To check while building
- Removing an account needs the [admin functions of Supabase Auth](https://supabase.com/docs/reference/javascript/admin-api), which take a secret key. The Backoffice never holds that key (ADR 0006), so this has to run in an Edge Function that checks the Admin role.
- The Admin role is read from the session's token, which [stays valid until it expires](https://supabase.com/docs/guides/auth/sessions), hence "within an hour" in R-BO-04.
- That an import of 1,000 rows fits in one database transaction within the free plan's limits.

## References
- [ADR 0006: Admin and Backoffice](../../adr/0006-admin-role-and-localhost-backoffice.md), [ADR 0007: public instance](../../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0008: documentation strategy](../../adr/0008-documentation-strategy.md)
- [Catalog spec](../catalog/README.md), [ratings spec](../ratings/README.md), [accounts spec](../accounts/README.md), [collections spec](../collections/README.md) and [shelves spec](../shelves/README.md)
- Old use cases, old backoffice draft and domain constraints (C75 to C82), not published
- Supabase: [Auth admin functions](https://supabase.com/docs/reference/javascript/admin-api), [sessions](https://supabase.com/docs/guides/auth/sessions), [user data and `app_metadata`](https://supabase.com/docs/guides/auth/managing-user-data)
- [ISO 3166 country codes](https://www.iso.org/iso-3166-country-codes.html)
- [RFC 4180: CSV files](https://www.rfc-editor.org/rfc/rfc4180)
