# UC-COL-15: Hand over a collection and leave

- **Primary actor:** User (the owner)
- **Goal:** Stop owning a shared collection without deleting it for everyone.
- **Preconditions:** The User is signed in and owns a collection with at least one member.
- **Trigger:** The User chooses to leave the collection.

## Main flow
1. Hoppd asks who should be the next owner, with the member who has belonged longest already chosen.
2. The User keeps that choice or picks another member.
3. Hoppd explains that the new owner will control the collection, that the beers the User added stay, and that the User needs an invitation to come back, and asks them to confirm.
4. The User confirms.
5. Hoppd checks that the chosen person is still a member.
6. Hoppd makes them the owner, ends the User's part in the collection and the open invitations the User sent, notifies the new owner and shows the User My collections.

## Alternative flows

**3a. The collection is friends only**
1. Hoppd adds that it will become private, until the new owner decides otherwise. Continue at step 4.

**4a. The User doesn't confirm**
1. Nothing changes.

**6a. The new owner already owns a collection with that name**
1. Hoppd adds a number to the name of the one they receive.

## Exception flows

**5a. The chosen person is no longer a member**
1. Hoppd says so and changes nothing. Continue at step 1 or, if no members are left, say that the User can delete the collection instead ([UC-COL-06](UC-COL-06-delete-collection.md)).

**5b. The collection was deleted, or handed over on another device**
1. Hoppd says so, changes nothing and shows My collections. The use case ends.

## Postconditions
- **Success:** the chosen member owns the collection. The former owner isn't a member, and sees it only if its visibility allows it.
- **Failure:** the User still owns the collection, unless it was deleted or handed over already.

## Links
- **Rules:** R-COL-28, R-COL-29, R-COL-31, R-COL-35, R-COL-37, R-COL-38
- **Stories:** US-COL-11
- [Collections spec](../README.md)
