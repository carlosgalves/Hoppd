# UC-RAT-06: View a beer's ratings and reviews

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Learn what other people think of a beer.
- **Preconditions:** The visitor has opened a beer they may see ([UC-CAT-03](../../catalog/use-cases/UC-CAT-03-view-beer.md)).
- **Trigger:** The visitor looks at the beer's ratings.

## Main flow
1. Hoppd shows the beer's average overall, aroma, taste and aftertaste scores, and how many ratings and people they come from.
2. Hoppd shows how many people used each review tag.
3. Hoppd lists the ratings and reviews the visitor may see, friends' first, then newest, each with its author, scores, date, vessel and number of likes.
4. The visitor chooses to see the averages per vessel.
5. Hoppd shows the four averages and both counts for each vessel, with "Not specified" last.

## Alternative flows

**1a. The visitor is signed in and chooses to see their friends' ratings**
1. Hoppd shows the friends' average, its counts and the friends' ratings instead. Friends whose profile is private are left out.
2. If there are none to show, Hoppd says there are no ratings from friends yet.
3. The visitor can go back to everyone's, or choose their own ([UC-RAT-05](UC-RAT-05-view-my-ratings.md)).

**1b. The beer has no ratings**
1. Hoppd shows "no ratings yet" and, to a User who may rate it, offers to do so ([UC-RAT-01](UC-RAT-01-rate-beer.md)).

**3a. There are ratings, but none the visitor may see by name**
1. Hoppd shows the averages and says there are no reviews to show, without saying that others exist.

**3b. The visitor opens an author's profile**
1. Hoppd opens it, as set out in the [social spec](../../social/README.md).

**3c. A User likes or reports a review**
1. Continue with [UC-RAT-08](UC-RAT-08-like-review.md) or [UC-RAT-09](UC-RAT-09-report-review.md).

## Exception flows

**3d. The reviews can't be loaded**
1. Hoppd keeps showing the averages, if it has them, and offers to try again.

## Postconditions
- **Success:** the visitor sees the averages, and every rating and review they are allowed to see.
- **Failure:** nothing about a hidden author or review is revealed.

## Links
- **Rules:** R-RAT-04 to R-RAT-08, R-RAT-24 to R-RAT-27, R-RAT-36, R-RAT-42, R-RAT-48
- **Stories:** US-RAT-05
- [Ratings spec](../README.md)
