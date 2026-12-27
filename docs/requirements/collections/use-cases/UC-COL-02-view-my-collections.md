# UC-COL-02: View my collections

- **Primary actor:** User
- **Goal:** Find one of their collections, or one they share with friends.
- **Preconditions:** The User is signed in.
- **Trigger:** The User opens My collections.

## Main flow
1. Hoppd shows Rated Beers and the Wishlist, then the User's custom collections by name, each with its number of beers and visibility.
2. Hoppd shows the collections the User is a member of, each with its owner's name.
3. The User chooses a collection.
4. Hoppd opens it ([UC-COL-01](UC-COL-01-view-collection.md)).

## Alternative flows

**1a. The User has no custom collections**
1. Hoppd offers to create one ([UC-COL-03](UC-COL-03-create-collection.md)).

**1b. The User has open invitations**
1. Hoppd shows them first. The User can open one ([UC-COL-11](UC-COL-11-answer-invitation.md)).

**2a. The User isn't a member of any collection**
1. Hoppd leaves this part out.

## Exception flows

**4a. The collection was deleted, or the User was removed from it, in the meantime**
1. Hoppd says it isn't available and updates My collections.

## Postconditions
- **Success:** the User has found the collection they were looking for.
- **Failure:** nothing changes.

## Links
- **Rules:** R-COL-01, R-COL-05, R-COL-10, R-COL-17 to R-COL-19, R-COL-27, R-COL-40
- **Stories:** US-COL-01, US-COL-09
- [Collections spec](../README.md)
