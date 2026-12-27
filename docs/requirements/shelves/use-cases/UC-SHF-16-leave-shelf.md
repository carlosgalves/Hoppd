# UC-SHF-16: Leave a Shelf

- **Primary actor:** User (a member)
- **Goal:** Stop taking part in someone else's Shelf.
- **Preconditions:** The User is signed in and is a member of the group Shelf, not its owner.
- **Trigger:** The User chooses to leave it.

## Main flow
1. Hoppd explains that beer the User bought and nobody drank goes to their return Shelf, that their drinks stay in the history, and that they need a new invitation to come back, and asks them to confirm.
2. The User confirms.
3. Hoppd ends the membership and the open invitations the User sent, moves the units left to their return Shelf and logs it.
4. Hoppd shows My Shelves. Nobody is notified.

## Alternative flows

**1a. The User bought beer whose drinks weren't sent to Splitwise yet**
1. Hoppd says that they can't send them after leaving, and offers to do it first ([UC-SHF-19](UC-SHF-19-send-to-splitwise.md)). Continue at step 2.

**1b. The User sent expenses from this Shelf**
1. Hoppd adds that they can't be undone from Hoppd after leaving. Continue at step 2.

**2a. The User doesn't confirm**
1. Nothing changes.

## Exception flows

**3a. The User was already removed, or the Shelf was deleted**
1. Hoppd says the Shelf isn't available and shows My Shelves.

**3b. The User became the owner in the meantime**
1. Hoppd says that they now own the Shelf, and offers to hand it over ([UC-SHF-17](UC-SHF-17-hand-over-shelf.md)) or, if no other members are left, to delete it ([UC-SHF-05](UC-SHF-05-delete-shelf.md)).

## Postconditions
- **Success:** the User can't see the Shelf, and has their beer that was left.
- **Failure:** the User is still on the Shelf, unless it is gone.

## Links
- **Rules:** R-SHF-26, R-SHF-29, R-SHF-32, R-SHF-35, R-SHF-39, R-SHF-49, R-SHF-51, R-SHF-54
- **Stories:** US-SHF-11
- [Shelves spec](../README.md)
