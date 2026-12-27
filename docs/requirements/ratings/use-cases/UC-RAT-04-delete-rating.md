# UC-RAT-04: Delete a rating

- **Primary actor:** User (the author)
- **Goal:** Remove a rating they no longer want.
- **Preconditions:** The User is signed in and has rated the beer.
- **Trigger:** The User chooses to delete one of their ratings.

## Main flow
1. Hoppd explains that the rating and its review will be deleted for good, and asks the User to confirm.
2. The User confirms.
3. Hoppd deletes the rating with its review, and confirms.

## Alternative flows

**1a. It is the User's last rating of the beer**
1. Hoppd adds that the beer will leave Rated Beers and, if it is there, Favourites. Continue at step 2.
2. When the User confirms, Hoppd also removes the beer from both.

**2a. The User doesn't confirm**
1. Nothing is deleted.

## Exception flows

**3a. The User already deleted it on another device**
1. Hoppd says it is gone and shows the User's remaining ratings.

## Postconditions
- **Success:** the rating, its review, likes and reports are gone, and the averages no longer include it.
- **Failure:** the rating is unchanged.

## Links
- **Rules:** R-RAT-12, R-RAT-13, R-RAT-17
- **Stories:** US-RAT-04
- [Ratings spec](../README.md)
