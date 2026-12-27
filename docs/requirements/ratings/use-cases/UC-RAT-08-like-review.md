# UC-RAT-08: Like a review

- **Primary actor:** User
- **Goal:** Show a friend that they enjoyed their review.
- **Preconditions:** The User is signed in and is looking at a friend's review.
- **Trigger:** The User chooses to like it.

## Main flow
1. The User likes the review.
2. Hoppd checks that they may.
3. Hoppd saves the like and shows the new number of likes.
4. Hoppd notifies the author.

## Alternative flows

**1a. The User has already liked it**
1. The User takes the like back.
2. Hoppd removes it and shows the new number. The author isn't notified.

**4a. The User had liked this review before and taken it back**
1. Hoppd saves the like without notifying the author again.

## Exception flows

**2a. The review was deleted or hidden, or the User may no longer see it**
1. Hoppd saves nothing and says the review isn't available, without saying why.

**2b. The two are no longer friends, but the User can still see the review**
1. Hoppd saves nothing and says that only friends can like a review.

## Postconditions
- **Success:** the like is counted, and the author can see who gave it.
- **Failure:** the number of likes is unchanged.

## Links
- **Rules:** R-RAT-25, R-RAT-35 to R-RAT-38, R-CAT-40
- **Stories:** US-RAT-07
- [Ratings spec](../README.md)
