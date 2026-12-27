# UC-RAT-03: Edit a rating

- **Primary actor:** User (the author)
- **Goal:** Correct or complete a rating.
- **Preconditions:** The User is signed in and has rated the beer.
- **Trigger:** The User chooses to edit one of their ratings.

## Main flow
1. Hoppd shows the rating's scores, date, vessel and review.
2. The User changes any of them. For the review, see [UC-RAT-02](UC-RAT-02-write-review.md).
3. The User saves.
4. Hoppd checks the rating.
5. Hoppd saves the changes and shows the updated rating and the User's rating for the beer.

## Alternative flows

**2a. The User wants to delete the rating**
1. Continue with [UC-RAT-04](UC-RAT-04-delete-rating.md).

**3a. The User cancels**
1. Hoppd discards the changes.

## Exception flows

**4a. The User deleted the rating on another device in the meantime**
1. Hoppd says so and offers to save it as a new rating.

## Postconditions
- **Success:** the rating has the new values, and the averages reflect them. The review's likes are kept, unless the review was removed.
- **Failure:** the rating is unchanged.

## Links
- **Rules:** R-RAT-01, R-RAT-02, R-RAT-10 to R-RAT-12, R-RAT-16, R-RAT-38
- **Stories:** US-RAT-04
- [Ratings spec](../README.md)
