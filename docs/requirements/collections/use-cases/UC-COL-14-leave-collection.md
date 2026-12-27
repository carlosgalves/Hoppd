# UC-COL-14: Leave a collection

- **Primary actor:** User (a member)
- **Goal:** Stop taking part in someone else's collection.
- **Preconditions:** The User is signed in and is a member of the collection, not its owner.
- **Trigger:** The User chooses to leave it.

## Main flow
1. Hoppd explains that the beers the User added will stay, and that they need a new invitation to come back, and asks them to confirm.
2. The User confirms.
3. Hoppd ends the membership and the open invitations the User sent, and shows My collections. Nobody is notified.

## Alternative flows

**1a. The User has pending beers in the collection**
1. Hoppd adds that these will appear to the others if they are verified, and that the User can remove them first ([UC-COL-08](UC-COL-08-remove-beer.md)). Continue at step 2.

**2a. The User doesn't confirm**
1. Nothing changes.

## Exception flows

**3a. The User was already removed, or the collection was deleted**
1. Hoppd says the collection isn't available and shows My collections.

**3b. The User became the owner in the meantime**
1. Hoppd says that they now own the collection and offers to hand it over ([UC-COL-15](UC-COL-15-hand-over-collection.md)) or, if no other members are left, to delete it ([UC-COL-06](UC-COL-06-delete-collection.md)).

## Postconditions
- **Success:** the User isn't a member, and sees the collection only if its visibility allows it.
- **Failure:** the User is still in the collection, unless it is gone.

## Links
- **Rules:** R-COL-10, R-COL-19, R-COL-28, R-COL-29, R-COL-35, R-COL-36, R-COL-38
- **Stories:** US-COL-09
- [Collections spec](../README.md)
