# UC-COL-06: Delete a collection

- **Primary actor:** User (the owner)
- **Goal:** Get rid of a collection they no longer want.
- **Preconditions:** The User is signed in and owns the custom collection.
- **Trigger:** The User chooses to delete it.

## Main flow
1. Hoppd explains that the collection will be deleted for good, that beers and ratings aren't affected, and asks the User to confirm.
2. The User confirms.
3. Hoppd deletes the collection and confirms.

## Alternative flows

**1a. The collection has members**
1. Hoppd adds how many members will lose it too, and offers to hand it over instead ([UC-COL-15](UC-COL-15-hand-over-collection.md)). Continue at step 2.

**2a. The User doesn't confirm**
1. Nothing is deleted.

## Exception flows

**3a. The User already deleted it on another device**
1. Hoppd says it is gone and shows My collections.

## Postconditions
- **Success:** the collection, its memberships and its open invitations are gone, and its link no longer opens anything. Members aren't notified.
- **Failure:** the collection is unchanged.

## Links
- **Rules:** R-COL-01, R-COL-07, R-COL-28, R-COL-31, R-COL-38
- **Stories:** US-COL-04
- [Collections spec](../README.md)
