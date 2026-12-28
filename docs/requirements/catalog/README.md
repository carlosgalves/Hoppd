# Catalog (`CAT`)

Status: Accepted on 2026-12-24 (R-CAT-41 changed the same day: permission for push is asked by default; on 2026-12-25 fermentation types were removed, a style can appear in several families, and families and styles got descriptions; on 2026-12-26 Home got its rules, R-CAT-46 to R-CAT-51, and search began to find breweries, R-CAT-52 to R-CAT-56, and scanning was left out on computers, R-CAT-57, some of them [to confirm](../../design/mockups.md#assumptions-to-confirm); on 2026-12-27 the filters were listed, R-CAT-58, sorting by ABV and brewery was added, and push got its five switches, R-CAT-40; on 2026-12-28 Draught became Draft, because the app's English is American, R-CAT-59)

How people find, view and submit beers and breweries, and the rules that keep the Catalog trustworthy. Supports BO-1 and BO-3 in the [vision](../vision-and-scope.md). Terms follow the [glossary](../../../GLOSSARY.md).

**Covered elsewhere:**
- What an Admin does in the Backoffice (verify, reject, merge, import, edit reference data): [backoffice spec](../backoffice/README.md). The rules those actions must follow are here.
- Scores, reviews and averages: [ratings spec](../ratings/README.md).
- Sharing a beer outside Hoppd: [social spec](../social/README.md), R-SOC-31 to R-SOC-34.
- AI help and image clean-up: [AI spec](../ai/README.md).

## Data

### Beer

| Field | Required | Notes |
|---|:---:|---|
| Display name | ✓ | Latin script, up to 50 characters |
| Original name | | Any script, up to 50 characters |
| Aliases | | Used only by search |
| Brewery | ✓ | One main brewery |
| Collaborating breweries | | Any number |
| Family | ✓ | Such as Pale Lager |
| Style | | Such as Pilsner. Its main family is the beer's family. |
| ABV | ✓ | 0 to 100 %. 0 means alcohol-free. |
| IBU | | 0 or more |
| Country of origin | ✓ | |
| Description | | English, `pt-PT` or both, up to 2,000 characters each |
| Image | | One |
| Vessels | | What the beer comes in, such as bottle or can (R-CAT-59). Any number |
| Property tags | | Such as barrel-aged or gluten-free |
| Barcodes | | Any number |

### Brewery

| Field | Required | Notes |
|---|:---:|---|
| Display name | ✓ | Same rules as for a beer |
| Original name, aliases | | Same rules as for a beer |
| Country | ✓ | |
| City | | |
| Website | | |
| Description | | Same rules as for a beer |
| Image | | One |

### Family and style

| Field | Required | Notes |
|---|:---:|---|
| Name | ✓ | See R-CAT-04 and R-CAT-05 |
| Description | | Same rules as for a beer |
| Main family | ✓ | Styles only. Can also appear in others (R-CAT-43). |
| Typical ABV, IBU and colour | | Styles only. Each is a range. Colour is in EBC, the European scale. |
| Similar styles | | Styles only. Any number. |

Not included: a beer's own colour, and seasonal or discontinued flags.

## Rules

### Classification
- **R-CAT-01** Beers are classified in two levels: family → style, such as Pale Lager → Pilsner. Whether a beer is an ale or a lager isn't recorded. [Families and styles](beer-styles.md) lists those Hoppd starts with.
- **R-CAT-02** A beer has exactly one family and at most one style. The family is always the style's main family, so choosing a style also sets the family.
- **R-CAT-43** Each style has one **main family** and can also **appear in** others. Berliner Weisse belongs to Sour & Wild and also appears in Wheat Beer. Browsing or filtering by a family includes the styles that appear in it, and no beer is listed twice. A beer's page, beer card and share card show only its main family.
- **R-CAT-44** The family **Other** holds drinks that aren't strictly beer, such as cider and kvass, and beers defined by an ingredient rather than a style, such as honey beer. A drink that isn't beer is accepted only if it is fermented or made from malt, and usually sold or made alongside beer. Everything Hoppd says about beers applies to them too. Other is listed last.
- **R-CAT-03** Traits that cut across styles, such as barrel-aged or smoked, are property tags. They are never families or styles, except for the ingredients in Other (R-CAT-44). A stout with fruit is a Stout with a tag, not a Fruit Beer.
- **R-CAT-04** Family names are unique, and so are style names. Tag names are unique across property tags and review tags. Country codes are unique.
- **R-CAT-05** Families, styles, tags, vessels and countries have an English name and an optional `pt-PT` name. If there is no `pt-PT` name, the English one is shown.
- **R-CAT-59** Hoppd starts with three vessels: Bottle (`pt-PT`: Garrafa), Can (Lata) and Draft (Pressão). Admins can add others (R-BO-41).
- **R-CAT-45** A family's page shows its description. A style's page also shows its typical ABV, IBU and colour, and similar styles. Whatever is missing is left out. The ranges only inform: a beer can be outside them. If one style is similar to another, the reverse is also true.

### Names and descriptions
- **R-CAT-06** The display name is shown everywhere. The original name is shown only on the beer's or brewery's page. Aliases are never shown.
- **R-CAT-07** Beer and brewery names are never translated.
- **R-CAT-08** A description is shown in the reader's language if it exists, otherwise in English, otherwise in whichever language exists.

### Beers and breweries
- **R-CAT-09** A beer's main brewery can't also be one of its collaborating breweries.
- **R-CAT-10** Uploaded images are shrunk before upload, and their location data is removed.

### Status and visibility
- **R-CAT-11** A beer or brewery submitted by a User starts as pending. One added by an Admin starts as verified and has no submitter.
- **R-CAT-12** Status changes only as shown in the [diagram](#beer-and-brewery-status). Verified is final.
- **R-CAT-13** A beer can be verified only when its main brewery and all its collaborating breweries are verified.
- **R-CAT-14** Verified beers and breweries are visible to everyone, including people without an account.
- **R-CAT-15** A pending beer or brewery is visible only to its submitter and to Admins, except as stated in R-CAT-24.
- **R-CAT-16** A rejected beer or brewery is visible only to its submitter and to Admins, except as stated in R-CAT-24. The submitter sees it in My submissions and, if they rated it, in Rated Beers. It never appears in search.
- **R-CAT-17** A rejected brewery can't be chosen for a beer.
- **R-CAT-18** The submitter can edit a beer or brewery only while it is pending. After that, only Admins can.
- **R-CAT-19** An Admin can give a reason when rejecting. The reason is cleared if the item is verified later.
- **R-CAT-20** The submitter is notified when their beer or brewery is verified, rejected (with the reason, if any) or merged into another.
- **R-CAT-21** The submitter can withdraw a pending beer or brewery, which deletes it. Withdrawing a beer also deletes their ratings of it. A brewery can't be withdrawn while a beer uses it, nor a beer while it is on a group Shelf (R-SHF-07).
- **R-CAT-22** A User can have at most 10 pending beers and breweries at a time.
- **R-CAT-23** Deleting an account deletes the User's pending and rejected beers and breweries. Verified ones stay, without a submitter. So do pending and rejected beers that are on a group Shelf, together with their breweries. The images of those not verified are deleted.
- **R-CAT-24** A pending beer can be put on a group Shelf. The Shelf's members then see its name, brewery and ABV there, but can't open or rate it until it is verified. If it is rejected, it stays on the Shelf in the same way.

### Deleting and merging
- **R-CAT-25** A beer, brewery, family, style, tag, vessel or country can't be deleted while anything refers to it. The Admin is told that it is in use, but not by whom.
- **R-CAT-26** Merging moves a duplicate beer's ratings, collection entries, Shelf entries and barcodes to the surviving beer, then deletes the duplicate. All ratings are kept. Old links to the duplicate open the surviving beer. Breweries can be merged too, which moves their beers (R-BO-31 to R-BO-34).

### Barcodes
- **R-CAT-27** A beer can have any number of barcodes. A barcode leads to one beer only.
- **R-CAT-28** EAN-13, EAN-8, UPC-A and UPC-E barcodes are accepted.
- **R-CAT-29** When a User links a barcode to a beer, the link is pending until an Admin approves it. Until then it works only for that User.
- **R-CAT-30** A link to a pending beer, whether made while submitting it or later, is decided with the beer. Verifying the beer approves the link, and rejecting or withdrawing the beer deletes it. Merging the beer approves the link for the surviving one, unless the barcode already leads to another beer (R-BO-34).
- **R-CAT-31** Open Food Facts is asked only for the product name of an unknown barcode. The answer fills in the search box and is never stored.
- **R-CAT-57** Scanning is offered on phones and tablets, in the Android app and in the browser. It is not offered on computers.

### Search, filters and sorting
- **R-CAT-32** Search finds beers and breweries. A beer matches by any part of its display name, original name or aliases, or its breweries' names. A brewery matches by any part of its own display name, original name or aliases. Case and accents are ignored.
- **R-CAT-33** Search, filters and browsing return verified beers and breweries, plus the signed-in User's own pending ones, which are marked as pending.
- **R-CAT-34** Different filters combine with "and". Several choices within one filter combine with "or", except property tags, where a beer must have all of them.
- **R-CAT-58** Beers can be filtered by family, style, ABV, country and brewery, by what they come in and by property tag, by rating (R-CAT-35), and by friends and Shelves (R-CAT-36, R-CAT-42).
- **R-CAT-35** The rating filter combines *whose* score (everyone's average, friends' average or mine), *which* score (overall, aroma, taste or aftertaste) and a *comparison* (above X, below X, or from X to Y inclusive) on the 0.5–5 scale. Beers without that score are left out. In any range, such as ABV or score, the lower limit can never be set above the upper one.
- **R-CAT-36** Filters and sorting based on friends, my ratings or my Shelves are shown only to signed-in Users. Friends whose profile is private are ignored.
- **R-CAT-37** Results can be sorted by name, ABV, brewery, number of ratings, or any combination of *whose* and *which* score. Beers without that score come last, and ties are sorted by name.
- **R-CAT-38** The default order is best match when there is search text, and name otherwise.
- **R-CAT-51** A button switches the beers on Home and in search between a list and a grid. Both use the same choice. The choice is saved only on the device, like the theme (R-ACC-41). Until someone chooses, narrow windows show a list and wide ones a grid. Switching keeps the search, filters and order.
- **R-CAT-42** Signed-in Users can also filter by "rated by friends" (at least one friend rated the beer) and "friends' favorites" (it is in at least one friend's Favorites). R-CAT-36 applies to both.
- **R-CAT-52** Search is a screen of its own, opened from the navigation. Results show while typing. Going from Home to search and back keeps both as they were.
- **R-CAT-53** The results can be narrowed to **All**, **Beers** or **Breweries**. Search starts with All. Beers and Breweries each show how many match.
- **R-CAT-54** All shows up to 3 breweries, with a link to the rest, and then the beers. A kind without matches isn't shown.
- **R-CAT-55** In search, filters and order are offered only under Beers. They start empty, whatever is chosen on Home. Breweries are always in order of best match.
- **R-CAT-56** A brewery in the results shows its number of beers, counting those it brews and not its collaborations. Only beers the visitor may see are counted.
- **R-CAT-39** While a User types the name of a new beer or brewery, up to 5 close matches are suggested. They never block the submission.

### Home
Decided on 2026-12-26: Home is the list of all beers, with highlights above it.

- **R-CAT-46** Home shows up to three highlights, in this order, and then all beers:

  | Highlight | Beers | Order |
  |---|---|---|
  | **Newly added** | Verified beers | Newest first, by when they were verified |
  | **Recently rated** | Verified beers that anyone rated | By when their latest rating was added, newest first |
  | **Rated by friends** | Verified beers that at least one friend rated | By when a friend's latest rating was added, newest first |

- **R-CAT-47** A highlight has at most 10 beers, each once. One without beers isn't shown.
- **R-CAT-48** Rated by friends is shown only to signed-in Users who have friends. Friends whose profile is private are ignored (R-CAT-36).
- **R-CAT-49** Highlights never say who rated a beer or when. Editing a rating doesn't move a beer.
- **R-CAT-50** Highlights are hidden while a filter is chosen, so that the results come first.

### Notifications (apply to the whole app)
- **R-CAT-40** In-app notifications are always on. Push is on by default, with five switches: friends, the User's reviews, collections, Shelves, and what the User submitted, which includes suggested tags. Each type of notification belongs to one of them. Notifications are never sent by email.
- **R-CAT-41** Hoppd asks for permission to send push notifications by default, the first time a User signs up or in on a device. If they refuse, push is off on that device until they turn it on in Settings.

## State diagrams

### Beer and brewery status

```mermaid
stateDiagram-v2
    [*] --> Pending: User submits
    [*] --> Verified: Admin adds
    Pending --> Pending: Submitter or Admin edits
    Pending --> Verified: Admin verifies
    Pending --> Rejected: Admin rejects
    Rejected --> Verified: Admin verifies
    Pending --> [*]: Submitter withdraws
    Pending --> [*]: Admin merges
    Verified --> [*]: Admin merges or deletes
```

Deleting the submitter's account also ends the pending and rejected states, except for beers on a group Shelf (R-CAT-23).

### Barcode link

```mermaid
stateDiagram-v2
    [*] --> Pending: User links a barcode
    [*] --> Approved: Admin adds a barcode
    Pending --> Approved: Admin approves the link, or verifies or merges its new beer
    Pending --> [*]: Admin rejects the link or its new beer
    Pending --> [*]: Submitter withdraws the new beer
    Approved --> [*]: Admin removes it
```

## User stories

"Visitor" means anyone, with or without an account.

### US-CAT-01: Find a beer
As a visitor, I want to search and filter beers, so that I can quickly find the one I'm looking for or something that suits me.

- **01.1** Given a verified beer with the original name "Žatecký Gus", when I search for "zatecky", then it is in the results.
- **01.2** Given a beer pending for another User, when I search for its exact name, then it is not in the results.
- **01.3** Given I choose the families Stout and Porter and a minimum ABV of 6 %, when results show, then every beer is a Stout or a Porter and has an ABV of at least 6 %.
- **01.4** Given I'm not signed in, when I open the filters and sorting options, then none based on friends, my ratings or my Shelves are shown.
- **01.5** Given I filter by "friends' average, taste, above 4", when results show, then no beer has a friends' taste average of 4 or less, and none is without one.
- **01.6** Given I set the lowest ABV to 5 %, when I set the highest, then I can't choose a value below 5 %.
- **01.7** Given nothing matches, when results show, then I'm offered to clear the filters or submit the beer.
- **01.8** Given a beer is a favorite only of a friend whose profile is private, when I filter by "friends' favorites", then it is not in the results.
- **01.9** Given a Berliner Weisse, when I filter by the families Sour & Wild and Wheat Beer together, then it is in the results once.
- **01.10** Given I searched for "bock" and see a list, when I press the button for the grid, then the same beers show as a grid, in the same order.
- **01.11** Given I chose the grid, when I close Hoppd and open it again on the same device, then beers show as a grid.
- **01.12** Given I filter by two breweries, when results show, then every beer is from one of them.
- **01.13** Given I sort by ABV, when two beers have the same one, then they are in order of name.

Rules: R-CAT-32 to R-CAT-38, 42, 43, 51 to 53, 55, 58 · Use case: [UC-CAT-01](use-cases/UC-CAT-01-find-beers.md)

### US-CAT-02: Explore by style
As a visitor, I want to browse beers by how they are classified, so that I can discover styles I don't know by name.

- **02.1** Given I open a family, when it shows, then I see its styles and all its beers, including those without a style.
- **02.2** Given my language is Portuguese and a style has no `pt-PT` name, when I browse, then I see its English name.
- **02.3** Given a style has no visible beers, when I open it, then I'm told so and can go back to its family.
- **02.4** Given Berliner Weisse belongs to Sour & Wild and also appears in Wheat Beer, when I open either family, then I see the style and its beers.
- **02.5** Given a cider is in the Catalog, when I open the family Other, then I find it there.
- **02.6** Given Pilsner has a description and a typical ABV but no typical IBU, when I open it, then I see the first two and nothing about IBU.
- **02.7** Given Helles is similar to Pilsner, when I open either, then I can go to the other.

Rules: R-CAT-01, 02, 05, 08, 33, 43, 44, 45 · Use case: [UC-CAT-02](use-cases/UC-CAT-02-browse-by-style.md)

### US-CAT-03: Learn about a beer
As a visitor, I want to see a beer's details and what people think of it, so that I can decide whether to try it.

- **03.1** Given a beer brewed in collaboration, when I open it, then I see the main brewery and each collaborator, and can open each one.
- **03.2** Given a description only in Portuguese, when I read in English, then I see the Portuguese text.
- **03.3** Given a beer without ratings, when I open it, then I see "no ratings yet" and no average of 0.
- **03.4** Given I don't have access to a pending beer, when I open its link, then I'm told the beer isn't available, without learning that it exists.

Rules: R-CAT-06, 08, 14 to 16 · Use case: [UC-CAT-03](use-cases/UC-CAT-03-view-beer.md)

### US-CAT-04: Learn about a brewery
As a visitor, I want to see a brewery and its beers, so that I can explore more from a brewery I like.

- **04.1** Given a brewery that brews some beers and collaborates on others, when I open it, then I see both kinds, told apart.
- **04.2** Given a brewery has another User's pending beer, when I open it, then that beer is neither listed nor counted.
- **04.3** Given a brewery has a website, when I follow it, then it opens outside Hoppd.

Rules: R-CAT-06, 08, 14 to 16, 33 · Use case: [UC-CAT-04](use-cases/UC-CAT-04-view-brewery.md)

### US-CAT-05: Scan a beer
As a visitor holding a beer, I want to scan its barcode, so that I can open it without typing.

- **05.1** Given an approved barcode, when I scan it, then its beer opens.
- **05.2** Given an unknown barcode that Open Food Facts recognises, when I scan it, then the search is filled in with the product's name.
- **05.3** Given I linked a barcode that is still pending, when I scan it again, then its beer opens; when another User scans it, it is treated as unknown.
- **05.4** Given Open Food Facts doesn't answer, when I scan an unknown barcode, then I can still search or type the name.
- **05.5** Given I refuse camera access, when I choose to scan, then I can type the barcode's digits instead.
- **05.6** Given I'm on a computer, when I open the Add menu or search, then scanning isn't offered.

Rules: R-CAT-27 to R-CAT-31, R-CAT-57 · Use case: [UC-CAT-05](use-cases/UC-CAT-05-scan-barcode.md)

### US-CAT-06: Add a missing beer
As a User, I want to submit a beer that isn't in the Catalog, so that I can rate it now and others can find it later.

- **06.1** Given I type a name close to an existing beer's, when I pause, then that beer is suggested and I can open it instead.
- **06.2** Given I leave out the name, brewery, family, ABV or country, when I submit, then nothing is submitted and each missing field is pointed out.
- **06.3** Given I submit a valid beer, when it is saved, then it is pending, I can rate it at once, and nobody else finds it in search.
- **06.4** Given the beer's brewery isn't in the Catalog, when I submit the beer, then I can add the brewery without losing what I entered.
- **06.5** Given I already have 10 pending submissions, when I try to submit another, then I'm told the limit and what is still waiting.
- **06.6** Given I choose a style and then a family it doesn't belong to, when the family changes, then the style is cleared.
- **06.7** Given I chose Wheat Beer, when I choose Berliner Weisse from its styles, then the family becomes Sour & Wild and I'm shown the change.

Rules: R-CAT-02, 43, 09 to 11, 17, 22, 39 · Use cases: [UC-CAT-06](use-cases/UC-CAT-06-submit-beer.md), [UC-CAT-07](use-cases/UC-CAT-07-submit-brewery.md)

### US-CAT-07: Fix my submission
As a User, I want to correct a beer or brewery while it's pending, so that a mistake doesn't get it rejected.

- **07.1** Given my beer is pending, when I change its ABV and save, then the new value shows and the beer stays pending.
- **07.2** Given an Admin verified my beer while I was editing, when I save, then my changes are not saved and I'm told why.
- **07.3** Given my beer is verified or rejected, when I open it, then I have no option to edit it.

Rules: R-CAT-18 · Use case: [UC-CAT-08](use-cases/UC-CAT-08-edit-submission.md)

### US-CAT-08: Follow my submissions
As a User, I want to see what happened to what I submitted, so that I know whether others can see it, and why if not.

- **08.1** Given I have submissions, when I open My submissions, then I see each one's status, newest first.
- **08.2** Given a beer was rejected with a reason, when I open it, then I see the reason.
- **08.3** Given an Admin verifies my beer, when that happens, then I get an in-app notification that opens the beer, and a push notification if I have it on.
- **08.4** Given my submission was merged into another beer, when I open the notification, then the surviving beer opens.
- **08.5** Given I withdraw a pending beer and confirm, when it is done, then the beer and my ratings of it are gone.

Rules: R-CAT-16, 19 to 21, 40 · Use cases: [UC-CAT-09](use-cases/UC-CAT-09-view-my-submissions.md), [UC-CAT-10](use-cases/UC-CAT-10-withdraw-submission.md)

### US-CAT-09: See what's new
As a visitor, I want to see new and recently rated beers when I open Hoppd, so that I discover beers without searching.

- **09.1** Given I'm not signed in, when I open Home, then I see Newly added and Recently rated, then all beers, but not Rated by friends.
- **09.2** Given I'm signed in and have no friends, when I open Home, then Rated by friends isn't there.
- **09.3** Given a friend whose profile isn't private rates a beer, when I open Home, then it is the first beer in Rated by friends.
- **09.4** Given only a friend whose profile is private rated a beer, when I open Home, then it isn't in Rated by friends.
- **09.5** Given a beer was submitted a month ago and verified today, when I open Home, then it is in Newly added before those verified yesterday.
- **09.6** Given I choose a filter on Home, when results show, then the highlights are hidden. When I clear it, then they return.

Rules: R-CAT-46 to R-CAT-50 · Use case: [UC-CAT-01](use-cases/UC-CAT-01-find-beers.md)

### US-CAT-10: Find a brewery
As a visitor, I want to search for a brewery by name, so that I can see its beers without finding one of them first.

- **10.1** Given the brewery "Super Bock Group", when I search for "bock", then I see it, and also the beers that match.
- **10.2** Given I searched for "bock", when I choose Breweries, then I see only breweries. When I choose Beers, then I see only beers.
- **10.3** Given 14 breweries match, when I see All, then 3 of them show, with a link to all 14.
- **10.4** Given a brewery pending for another User, when I search for its exact name, then it is not in the results.
- **10.5** Given I scrolled down Home and searched for "bock", when I return to Home, then it is where I left it. When I go to search again, then "bock" and its results are still there.

Rules: R-CAT-32, 33, 52 to 56 · Use case: [UC-CAT-01](use-cases/UC-CAT-01-find-beers.md)

## Use cases

![Catalog use case diagram](../use-case-diagrams/catalog.svg)

How to read it: [requirements overview](../overview.md#reading-the-diagrams).

| ID | Name | Primary actor |
|---|---|---|
| [UC-CAT-01](use-cases/UC-CAT-01-find-beers.md) | Find beers and breweries | Visitor |
| [UC-CAT-02](use-cases/UC-CAT-02-browse-by-style.md) | Browse beers by style | Visitor |
| [UC-CAT-03](use-cases/UC-CAT-03-view-beer.md) | View a beer | Visitor |
| [UC-CAT-04](use-cases/UC-CAT-04-view-brewery.md) | View a brewery | Visitor |
| [UC-CAT-05](use-cases/UC-CAT-05-scan-barcode.md) | Scan a barcode | Visitor |
| [UC-CAT-06](use-cases/UC-CAT-06-submit-beer.md) | Submit a beer | User |
| [UC-CAT-07](use-cases/UC-CAT-07-submit-brewery.md) | Submit a brewery | User |
| [UC-CAT-08](use-cases/UC-CAT-08-edit-submission.md) | Edit a pending submission | User |
| [UC-CAT-09](use-cases/UC-CAT-09-view-my-submissions.md) | View my submissions | User |
| [UC-CAT-10](use-cases/UC-CAT-10-withdraw-submission.md) | Withdraw a pending submission | User |

**In every use case,** if something that needs a connection fails, Hoppd says so, keeps what the person entered and offers to try again. What works offline on Android, and how changes made there are sent later, is in [ADR 0009](../../adr/0009-offline-first-and-realtime.md).

## Privacy
- **Export:** the beers, breweries and barcode links the User submitted, with their status.
- **Account deletion:** see R-CAT-23. Pending barcode links are deleted; approved ones stay without a name.
- **Outside services:** an unknown barcode's digits are sent to Open Food Facts, with nothing about the User.

## References
- [ADR 0003: Supabase backend](../../adr/0003-supabase-backend.md), [ADR 0006: Admin and Backoffice](../../adr/0006-admin-role-and-localhost-backoffice.md), [ADR 0007: public instance](../../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0008: documentation strategy](../../adr/0008-documentation-strategy.md)
- [Families and styles](beer-styles.md)
- Old beer styles, the starting point for the classification (not published)
- Old use cases and domain constraints (not published)
- [Open Food Facts API](https://openfoodfacts.github.io/openfoodfacts-server/api/) and [Open Database License](https://opendatacommons.org/licenses/odbl/1-0/)
- [`mobile_scanner`](https://pub.dev/packages/mobile_scanner), the planned barcode scanner for Android and web
