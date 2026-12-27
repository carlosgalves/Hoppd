# Ratings and reviews (`RAT`)

Status: Accepted on 2026-12-24 (on 2026-12-26, photos in reviews were removed, and with them R-RAT-22)

How Users score and review the beers they drink, how averages are calculated, and who sees what. Supports BO-1 in the [vision](../vision-and-scope.md). Terms follow the [glossary](../../../GLOSSARY.md).

**Covered elsewhere:**
- What an Admin does in the Backoffice with suggested tags and reported reviews: [backoffice spec](../backoffice/README.md). The rules those actions must follow are here.
- Finding, filtering and sorting beers by score: [Catalog spec](../catalog/README.md), R-CAT-35 to R-CAT-37.
- Rated Beers, Wishlist and Favourites: [collections spec](../collections/README.md).
- Visibility levels and friendships: [social spec](../social/README.md).
- Recording drinks: [shelves spec](../shelves/README.md).
- Ratings from the existing app: [migration spec](../../../.scratch/migration/spec.md).

## Data

### Rating

| Field | Required | Notes |
|---|:---:|---|
| Beer | ✓ | Can't be changed afterwards |
| Aroma, taste, aftertaste | ✓ | Three scores, each 0.5 to 5 in half steps |
| Overall | | Calculated, never entered |
| Tasted on | ✓ | A date, today by default |
| Vessel | | What it was drunk from, such as bottle or can |
| Review | | At most one |

### Review

A review is optional, but it always has text.

| Field | Required | Notes |
|---|:---:|---|
| Text | ✓ | Up to 1,000 characters |
| Review tags | | Up to 10, approved or suggested by the author |

Not included: photos, venue, price, check-ins and comments.

## Rules

### Scores and averages
- **R-RAT-01** A rating needs an aroma, a taste and an aftertaste score, each from 0.5 to 5 in half steps.
- **R-RAT-02** A rating's overall score is the average of its three scores.
- **R-RAT-03** A User's rating for a beer is the average of all their ratings of it, for each of the four scores.
- **R-RAT-04** A beer's averages are the averages of its raters' own ratings for it (R-RAT-03), so each person counts once however often they rated it. They are shown from the first rating.
- **R-RAT-05** Averages per vessel work the same way, using only the ratings with that vessel. Ratings without a vessel appear under "Not specified". All ratings count in the overall figures.
- **R-RAT-06** A friends' average works the same way, using only the ratings of the User's friends whose profile is not private. The User's own ratings are not part of it.
- **R-RAT-07** Averages are calculated from exact values and shown with two decimals. Filters and sorting use the value shown.
- **R-RAT-08** Next to averages, Hoppd shows how many ratings and how many people they come from, such as "5 ratings from 2 people".

### Rating a beer
- **R-RAT-09** A User can rate the same beer any number of times. Each rating has its own date, vessel and review.
- **R-RAT-10** The tasting date can't be in the future, going by the date on the User's device.
- **R-RAT-11** Any vessel can be chosen. The ones the beer comes in are listed first.
- **R-RAT-12** Only its author can edit or delete a rating, at any time.
- **R-RAT-13** Deleting a rating also deletes its review, with its likes and reports.
- **R-RAT-14** Only the submitter can rate a pending or rejected beer. Those ratings are visible to nobody else and count in no average others see, until the beer is verified.
- **R-RAT-15** When duplicate beers are merged, the ratings of both are kept (R-CAT-26), and a User who rated both counts once. A deleted User's anonymised ratings of the two beers can't be matched, so they count as two people.
- **R-RAT-49** From the Add menu, the User first chooses the beer, by typing part of its name, scanning it (R-CAT-57) or taking a suggestion. Only beers they may rate are listed. Choosing one opens the rating at once, not the beer's page. If the beer is missing, they can add it.
- **R-RAT-50** Until something is typed, Hoppd suggests beers the User hasn't rated: first up to 5 that are left on Shelves where they may record drinks, then up to 5 from their Wishlist. In both, the last added come first. Each beer shows once, and a group without beers isn't shown.

### Effects on collections and Shelves
- **R-RAT-16** Adding a rating puts the beer in Rated Beers and takes it off the Wishlist. Hoppd offers to undo the Wishlist removal, which leaves the rating in place. Editing a rating doesn't affect the Wishlist.
- **R-RAT-17** When a User deletes their last rating of a beer, the beer leaves their Rated Beers and Favourites.
- **R-RAT-18** After a User adds a rating of a beer that is on a Shelf where they may record drinks, Hoppd offers to record it as drunk there. It doesn't if they came from recording that drink.
- **R-RAT-19** After a User records that they drank a beer they haven't rated, Hoppd offers to rate it, if they may (R-RAT-14).

### Reviews
- **R-RAT-20** A review needs text; spaces alone don't count. Tags are optional and can't be added without text. Removing a review removes both but keeps the rating.
- **R-RAT-21** The author can add, change or remove a rating's review at any time.
- **R-RAT-23** Reviews are shown as written, never translated.

### Visibility
- **R-RAT-24** Every score of a verified beer counts in its averages, whatever the author's visibility. A score that a viewer may not see by name is never listed individually.
- **R-RAT-25** A rating with its author's name, and its review, are shown only to people the author's profile visibility allows, and always to the author. A change of visibility applies at once to existing ratings.
- **R-RAT-26** A beer's page lists friends' ratings first, with or without a review, then other people's ratings that have a review. Each group is ordered by when the rating was added, newest first. The User's own ratings are shown apart, under You (R-RAT-48).
- **R-RAT-27** A beer's page shows how many people used each approved tag, counting each person once per tag. People whose reviews the viewer can't see are counted too, but never named.
- **R-RAT-48** On a beer's page, a signed-in User chooses whose ratings to see. It starts on Everyone each time a beer is opened.
  - **Everyone:** the averages of R-RAT-04, those per vessel, the tag counts and the list of R-RAT-26.
  - **Friends:** the friends' average (R-RAT-06) and the friends' ratings, with or without a review.
  - **You:** the User's own rating (R-RAT-03) and each of their ratings.

  Without an account there is no choice, and everyone's ratings show.

### Review tags
- **R-RAT-28** A User picks from the approved review tags, or suggests a new one of up to 30 characters.
- **R-RAT-29** A suggestion can't have the same name as an existing review tag or property tag, ignoring case and accents. If a review tag has that name, Hoppd offers it instead.
- **R-RAT-30** Until an Admin approves it, a suggested tag is visible only to its suggester and to Admins, and isn't counted. The suggester can use it on any of their reviews.
- **R-RAT-31** An Admin approves a suggested tag, merges it into an existing one or rejects it:
  - Approved: everyone can see and use it.
  - Merged: the existing tag takes its place on the suggester's reviews, without duplicates.
  - Rejected: it comes off the suggester's reviews, which otherwise stay as they are.
- **R-RAT-32** If several Users suggest the same name, one decision settles all of them.
- **R-RAT-33** The suggester is notified when their tag is approved, merged or rejected.
- **R-RAT-34** A User can have at most 10 suggested tags waiting at a time.

### Likes
- **R-RAT-35** A User can like a friend's review that they can see, once, and can take the like back. A hidden review can't be liked.
- **R-RAT-36** Everyone who can see a review sees how many likes it has. Only its author sees who liked it.
- **R-RAT-37** The author is notified the first time each friend likes a review, not if they like it again after taking it back.
- **R-RAT-38** Editing a review or ending a friendship keeps the likes.

### Reports and hidden reviews
- **R-RAT-39** A User can report a review they can see, other than their own, unless it is hidden. The reason is spam, offensive or not about the beer. A User can report each review once.
- **R-RAT-40** An Admin dismisses a report or hides the review's text. The decision settles every open report on that review. Another User's later report opens it again.
- **R-RAT-41** Scores and tags are never hidden.
- **R-RAT-42** Only the author and Admins can see a hidden review's text. The author sees that it is hidden. Other people see the scores and tags. If the review has no tags, it is treated as a rating without a review.
- **R-RAT-43** The author can edit a hidden review, but it stays hidden until an Admin restores it. So does a new review written on the same rating.
- **R-RAT-44** The author is notified when their review is hidden, with the reason, and when it is restored. They are never told who reported it. The reporter isn't told the outcome.
- **R-RAT-45** Admins can see a review only while it has an open report or is hidden, and only its current version.

### Account deletion
- **R-RAT-46** Deleting an account anonymises the User's ratings. The scores, vessel and approved tags stay; this is the only case where tags remain without a review text. The author, every date and the review text are deleted, along with likes given and received and suggested tags still waiting. Ratings of beers that are deleted with the account (R-CAT-23) are deleted too.
- **R-RAT-47** One person's anonymised ratings of one beer share a random key, so they still count as one person. The key is different for each beer. It must not identify the User or link their ratings of different beers.

Notifications follow R-CAT-40 and R-CAT-41. Their types here are: a like, a hidden or restored review, and a decision on a suggested tag.

### Worked example

Ana rates a beer twice, and Rui once.

| Rating | Aroma | Taste | Aftertaste | Overall | Vessel |
|---|---:|---:|---:|---:|---|
| Ana, first | 4 | 4.5 | 4 | 4.17 | Bottle |
| Ana, second | 3 | 3.5 | 3 | 3.17 | Can |
| Rui | 5 | 4 | 4.5 | 4.50 | Bottle |

- Ana's own rating for the beer is 3.50 aroma, 4.00 taste, 3.50 aftertaste and 3.67 overall.
- The beer's overall average is (3.67 + 4.50) ÷ 2 = **4.08**, "3 ratings from 2 people". Averaging the three ratings directly would give 3.94, counting Ana twice.
- For bottles it is (4.17 + 4.50) ÷ 2 = **4.33**, "2 ratings from 2 people".
- For cans it is **3.17**, "1 rating from 1 person".

Results use exact values, so they can differ slightly from sums of the rounded ones.

## State diagrams

### Moderation of a review

```mermaid
stateDiagram-v2
    [*] --> Visible: Author adds a review
    Visible --> Reported: A User reports it
    Reported --> Reported: Another User reports it
    Reported --> Visible: Admin dismisses the reports
    Reported --> Hidden: Admin hides the text
    Hidden --> Hidden: Author edits
    Hidden --> Visible: Admin restores it
    Visible --> [*]: Author removes the review
    Reported --> [*]: Author removes the review
```

"Visible" means not hidden by an Admin; R-RAT-25 still decides who sees it. A reported review stays visible until an Admin decides. Removing a hidden review doesn't end the hidden state for that rating (R-RAT-43); deleting the rating does.

### Suggested tag

```mermaid
stateDiagram-v2
    [*] --> Suggested: User suggests
    Suggested --> Approved: Admin approves
    Suggested --> [*]: Admin merges it into an existing tag
    Suggested --> [*]: Admin rejects
    Suggested --> [*]: Suggester deletes their account
    [*] --> Approved: Admin adds a tag
```

An approved tag can be deleted only when nothing uses it (R-CAT-25). An Admin can also merge it into another approved review tag, which takes its place on every review (R-BO-45).

## User stories

"Visitor" means anyone, with or without an account.

### US-RAT-01: Rate a beer
As a User, I want to score a beer I drank, so that I remember what I thought of it.

- **01.1** Given I leave out the aftertaste score, when I save, then nothing is saved and the missing score is pointed out.
- **01.2** Given I score aroma 4, taste 4.5 and aftertaste 4, when I save, then the overall score shows as 4.17.
- **01.3** Given I'm choosing a score, when I pick one, then only half steps from 0.5 to 5 are available.
- **01.4** Given I don't change the date, when I save, then the rating is dated today; and I can't choose a later date.
- **01.5** Given a beer comes only in bottles, when I choose a vessel, then the bottle is listed first and I can still choose another, or none.
- **01.6** Given a beer is on my Wishlist, when I rate it, then it leaves the Wishlist; and when I undo that, then it is back there and my rating stays.
- **01.7** Given a beer is on a Shelf where I may record drinks, when I rate it, then I'm offered to record it as drunk there.
- **01.8** Given I chose Rate a beer in the Add menu, when I type "bock", then I see matching beers and no breweries; and when I choose one, then its rating opens.
- **01.9** Given a beer I haven't rated is on one of my Shelves and on my Wishlist, when I choose Rate a beer, then it is suggested once, under my Shelves; and when I have rated it, then it is no longer suggested.
- **01.10** Given I chose Rate a beer on a phone, when I scan the barcode of a known beer, then its rating opens, not its page.

Rules: R-RAT-01, 02, 10, 11, 14, 16, 18, 19, 49, 50 · Use case: [UC-RAT-01](use-cases/UC-RAT-01-rate-beer.md)

### US-RAT-02: Rate a beer again
As a User, I want to rate a beer each time I drink it, so that I can see how my opinion changes and compare vessels.

- **02.1** Given I already rated a beer, when I choose to rate it, then I can add a new rating or update an existing one.
- **02.2** Given I rated a beer 4 and then 2 on all three scores, when I look at my rating for it, then every score is 3.00 and I see both ratings, latest tasting first.
- **02.3** Given I add a second rating, when I save it, then the first one and its review are unchanged.

Rules: R-RAT-03, 09 · Use cases: [UC-RAT-01](use-cases/UC-RAT-01-rate-beer.md), [UC-RAT-05](use-cases/UC-RAT-05-view-my-ratings.md)

### US-RAT-03: Review a beer
As a User, I want to add words and tags to a rating, so that my friends and I know why I scored it that way.

- **03.1** Given I add a tag but no text, when I save, then nothing is saved and I'm asked to write some text or remove the review.
- **03.2** Given my text has 1,000 characters, when I keep typing, then nothing more is added.
- **03.4** Given a rating has a review, when I remove the review and save, then its text and tags are gone and the rating stays.

Rules: R-RAT-20, 21, 23, 28 · Use case: [UC-RAT-02](use-cases/UC-RAT-02-write-review.md)

### US-RAT-04: Correct or delete a rating
As a User, I want to change or delete my ratings, so that my history stays right.

- **04.1** Given I change a rating's scores, when I save, then its overall score and the beer's averages change to match.
- **04.2** Given a beer is in my Favourites and I have one rating of it, when I choose to delete the rating, then I'm told the beer will leave Rated Beers and Favourites; and when I confirm, it does.
- **04.3** Given I have two ratings of a beer, when I delete one, then the beer stays in Rated Beers and Favourites.
- **04.4** Given a rating isn't mine, when I look at it, then I have no option to edit or delete it.

Rules: R-RAT-12, 13, 17 · Use cases: [UC-RAT-03](use-cases/UC-RAT-03-edit-rating.md), [UC-RAT-04](use-cases/UC-RAT-04-delete-rating.md)

### US-RAT-05: See what people think of a beer
As a visitor, I want to see a beer's scores and reviews, so that I can decide whether to try it.

- **05.1** Given the ratings in the [worked example](#worked-example), when I open the beer, then its overall average is 4.08, from "3 ratings from 2 people".
- **05.2** Given the same ratings, when I look at the averages per vessel, then bottles show 4.33 and cans 3.17.
- **05.3** Given a User with a private profile rated the beer, when I open it, then their scores count in the averages, and their name, review and individual scores are not shown.
- **05.4** Given a friend and a stranger with a public profile both reviewed the beer, when I read the reviews, then my friend's comes first, even if it is older.
- **05.5** Given I'm not signed in, when I open the beer, then I see no friends' average, and only reviews by Users with a public profile.
- **05.6** Given one person used the tag "citrus" on two reviews of the beer, when I see the tag counts, then "citrus" counts 1.
- **05.7** Given the same ratings, and I'm Ana and a friend of Rui, when I choose Friends, then the overall average is 4.50, from "1 rating from 1 friend"; and when I choose You, then it is 3.67 and I see my two ratings.
- **05.8** Given none of my friends' ratings of the beer can be shown to me, when I choose Friends, then I'm told there are none yet, and I can still choose Everyone or You.
- **05.9** Given I'm not signed in, when I open the beer, then I see everyone's ratings and no choice of whose.

Rules: R-RAT-04 to R-RAT-08, 24 to 27, 48 · Use case: [UC-RAT-06](use-cases/UC-RAT-06-view-ratings.md)

### US-RAT-06: Suggest a tag
As a User, I want to suggest a tag that's missing, so that I can describe a beer in the words that fit.

- **06.1** Given the tag "Citrus" exists, when I type "cítrus", then I'm offered the existing tag and can't suggest a new one.
- **06.2** Given I suggest a tag and use it, when others read my review before it is approved, then they don't see that tag.
- **06.3** Given my suggested tag is merged into one already on my review, when I open the review, then the existing tag is there once.
- **06.4** Given my review has a suggested tag, when an Admin rejects the tag, then I'm notified, the tag is gone, and the review's text stays.
- **06.5** Given I have 10 suggested tags waiting, when I try to suggest another, then I'm told the limit and can still use approved tags.

Rules: R-RAT-28 to R-RAT-34 · Use case: [UC-RAT-07](use-cases/UC-RAT-07-suggest-tag.md)

### US-RAT-07: Like a review
As a User, I want to like a friend's review, so that they know I enjoyed it.

- **07.1** Given a friend's review, when I like it, then its number of likes goes up by one and my friend is notified.
- **07.2** Given I liked a review, when I take it back and like it again, then my friend isn't notified a second time.
- **07.3** Given a review by someone who isn't my friend, when I read it, then I see its number of likes but can't like it.
- **07.4** Given friends liked my review, when I open it, then I see who they are; other readers see only the number.

Rules: R-RAT-35 to R-RAT-38 · Use case: [UC-RAT-08](use-cases/UC-RAT-08-like-review.md)

### US-RAT-08: Report a review
As a User, I want to report a review that doesn't belong, so that Hoppd stays pleasant to use.

- **08.1** Given a review with text, when I report it and choose a reason, then I'm told it was sent, and the review stays visible until an Admin decides.
- **08.2** Given I already reported a review, when I look at it, then I can't report it again.
- **08.3** Given a rating without a review, or a review that is hidden, when I look at it, then I have no option to report it.
- **08.4** Given an Admin hides my review, when that happens, then I'm notified with the reason, but not told who reported it.
- **08.5** Given my review is hidden, when I edit it, then others still can't see its text.
- **08.6** Given a hidden review, when others open the beer, then its scores still count in the averages.

Rules: R-RAT-39 to R-RAT-45 · Use case: [UC-RAT-09](use-cases/UC-RAT-09-report-review.md)

## Use cases

![Ratings use case diagram](../use-case-diagrams/ratings.svg)

How to read it: [requirements overview](../overview.md#reading-the-diagrams).

| ID | Name | Primary actor |
|---|---|---|
| [UC-RAT-01](use-cases/UC-RAT-01-rate-beer.md) | Rate a beer | User |
| [UC-RAT-02](use-cases/UC-RAT-02-write-review.md) | Write a review | User |
| [UC-RAT-03](use-cases/UC-RAT-03-edit-rating.md) | Edit a rating | User |
| [UC-RAT-04](use-cases/UC-RAT-04-delete-rating.md) | Delete a rating | User |
| [UC-RAT-05](use-cases/UC-RAT-05-view-my-ratings.md) | View my ratings of a beer | User |
| [UC-RAT-06](use-cases/UC-RAT-06-view-ratings.md) | View a beer's ratings and reviews | Visitor |
| [UC-RAT-07](use-cases/UC-RAT-07-suggest-tag.md) | Suggest a review tag | User |
| [UC-RAT-08](use-cases/UC-RAT-08-like-review.md) | Like a review | User |
| [UC-RAT-09](use-cases/UC-RAT-09-report-review.md) | Report a review | User |

**In every use case,** if something that needs a connection fails, Hoppd says so, keeps what the person entered and offers to try again. What works offline on Android, and how changes made there are sent later, is in [ADR 0009](../../adr/0009-offline-first-and-realtime.md).

## Privacy
- **Export:** the User's ratings, reviews, suggested tags and likes given.
- **Account deletion:** see R-RAT-46 and R-RAT-47. Reports the User made stay, without their name, until an Admin settles them.
- **Re-identification:** with few raters, someone may guess whose an unnamed score is. [ADR 0007](../../adr/0007-public-instance-auth-privacy-hosting.md) accepts this risk, and the privacy policy must say what is kept. See also [GDPR recital 26](https://eur-lex.europa.eu/eli/reg/2016/679/oj) on anonymous information.

## References
- [ADR 0005: Shelves and Splitwise](../../adr/0005-shelves-track-beer-splitwise-handles-money.md), [ADR 0006: Admin and Backoffice](../../adr/0006-admin-role-and-localhost-backoffice.md), [ADR 0007: public instance](../../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0008: documentation strategy](../../adr/0008-documentation-strategy.md)
- [Catalog spec](../catalog/README.md)
- Old use cases and domain constraints (not published)
- [GDPR, Regulation (EU) 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj)
