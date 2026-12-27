# UC-SHF-17: Hand over a Shelf and leave

- **Primary actor:** User (the owner)
- **Goal:** Stop owning a shared Shelf without ending it for everyone.
- **Preconditions:** The User is signed in and owns a group Shelf with at least one member.
- **Trigger:** The User chooses to leave or delete the Shelf, or is deleting their account ([UC-ACC-16](../../accounts/use-cases/UC-ACC-16-delete-account.md)).

## Main flow
1. Hoppd asks who should be the next owner, with the member who has belonged longest already chosen.
2. The User keeps that choice or picks another member.
3. Hoppd explains that the new owner will control the Shelf, that beer the User bought and nobody drank goes to their return Shelf, and that they need an invitation to come back, and asks them to confirm.
4. The User confirms.
5. Hoppd checks that the chosen person is still a member.
6. Hoppd makes them the owner, ends the User's membership and the open invitations the User sent, moves the units left to the User's return Shelf and logs it.
7. Hoppd notifies the new owner and shows the User My Shelves.

## Alternative flows

**2a. The User is deleting their account**
1. Hoppd keeps the choice and returns to the deletion ([UC-ACC-16](../../accounts/use-cases/UC-ACC-16-delete-account.md)). The Shelf changes owner only when the account is deleted, and the User's beer stays on it without their name. The use case ends.

**3a. The User has drinks to send to Splitwise, or sent expenses from this Shelf**
1. Hoppd says that they can't send or undo them after leaving, and offers to send first ([UC-SHF-19](UC-SHF-19-send-to-splitwise.md)). Continue at step 4.

**4a. The User doesn't confirm**
1. Nothing changes.

## Exception flows

**5a. The chosen person is no longer a member**
1. Hoppd says so and changes nothing. Continue at step 1 or, if no members are left, say that the User can delete the Shelf instead ([UC-SHF-05](UC-SHF-05-delete-shelf.md)).

**5b. The Shelf was handed over or deleted on another device**
1. Hoppd says so, changes nothing and shows My Shelves. The use case ends.

## Postconditions
- **Success:** the chosen member owns the Shelf, and the others keep their permissions. The former owner isn't on it.
- **Failure:** the User still owns the Shelf, unless it was already handed over or deleted.

## Links
- **Rules:** R-SHF-26, R-SHF-29, R-SHF-32, R-SHF-35, R-SHF-39, R-SHF-41, R-SHF-42, R-SHF-49, R-SHF-51, R-SHF-53, R-SHF-55
- **Stories:** US-SHF-11
- [Shelves spec](../README.md)
