# UC-RAT-05: View my ratings of a beer

- **Primary actor:** User
- **Goal:** See what they thought of a beer each time they drank it.
- **Preconditions:** The User is signed in.
- **Trigger:** The User opens a beer they have rated, from Rated Beers or anywhere else.

## Main flow
1. The User chooses to see their own ratings (R-RAT-48).
2. Hoppd shows the User's rating for the beer: the average of each of the four scores, and how many ratings it comes from.
3. Hoppd lists their ratings, latest tasting first, each with its scores, date, vessel and review.
4. The User chooses one.
5. Hoppd shows it in full, with the number of likes and who gave them, and offers to edit it ([UC-RAT-03](UC-RAT-03-edit-rating.md)) or delete it ([UC-RAT-04](UC-RAT-04-delete-rating.md)).

## Alternative flows

**2a. The User has one rating of the beer**
1. Hoppd shows that rating, without an average.

**2b. The User hasn't rated the beer**
1. Hoppd offers to rate it ([UC-RAT-01](UC-RAT-01-rate-beer.md)), if they may.

**3a. A review is hidden**
1. Hoppd marks it as hidden by an Admin and shows the reason.

**3b. A review has a suggested tag that is still waiting**
1. Hoppd marks the tag as visible only to the User.

## Exception flows

**5a. The rating was deleted on another device**
1. Hoppd says it is gone and shows the remaining ones.

## Postconditions
- **Success:** the User sees all their ratings of the beer.
- **Failure:** nothing changes.

## Links
- **Rules:** R-RAT-03, R-RAT-09, R-RAT-14, R-RAT-30, R-RAT-36, R-RAT-42, R-RAT-44, R-RAT-48
- **Stories:** US-RAT-02
- [Ratings spec](../README.md)
