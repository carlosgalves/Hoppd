# UC-COL-08: Remove a beer from a collection

- **Primary actor:** User (the owner, a member with permission to remove beers, or the member who added the beer)
- **Goal:** Take a beer out of a collection where it no longer belongs.
- **Preconditions:** The User is signed in, and may remove the beer from the collection.
- **Trigger:** The User chooses to remove it, from the collection or from the beer's page.

## Main flow
1. The User removes the beer.
2. Hoppd checks that they may.
3. Hoppd takes it out, says so and offers to undo.

## Alternative flows

**1a. The collection is Rated Beers**
1. Hoppd explains that a beer leaves Rated Beers only when all the User's ratings of it are deleted, and offers to show them ([UC-RAT-05](../../ratings/use-cases/UC-RAT-05-view-my-ratings.md)). The use case ends.

**3a. The User undoes it**
1. Hoppd puts the beer back with its original date added and the person who added it.

**3b. The collection has members and the beer isn't pending**
1. Once the removal can no longer be undone, Hoppd notifies the owner and every member, except the User, of the beer, the collection and who removed it.

## Exception flows

**2a. The beer is no longer in the collection**
1. Hoppd says it was already removed and shows the collection as it is now.

**2b. The User may no longer remove it, or the collection was deleted**
1. Hoppd removes nothing and says so.

**3c. The undo is no longer possible, because the collection was deleted, Favourites is full again or the User left the collection**
1. Hoppd says the beer couldn't be put back, and why.

## Postconditions
- **Success:** the beer isn't in that collection. Other collections and the User's ratings are unchanged.
- **Failure:** the collection is unchanged.

## Links
- **Rules:** R-COL-02 to R-COL-04, R-COL-31, R-COL-32, R-COL-34, R-COL-38, R-COL-39
- **Stories:** US-COL-01, US-COL-02, US-COL-05, US-COL-09, US-COL-10
- [Collections spec](../README.md)
