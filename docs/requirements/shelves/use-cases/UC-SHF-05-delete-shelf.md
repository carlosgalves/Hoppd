# UC-SHF-05: Delete a group Shelf

- **Primary actor:** User (the owner)
- **Goal:** Get rid of a Shelf that is no longer needed.
- **Preconditions:** The User is signed in and owns the group Shelf.
- **Trigger:** The User chooses to delete it.

## Main flow
1. Hoppd explains that the Shelf, the beer left on it and its history will be deleted for good, and asks the User to confirm.
2. The User confirms.
3. Hoppd checks that the Shelf still has no other members.
4. Hoppd deletes it and shows My Shelves.

## Alternative flows

**1a. The Shelf has members**
1. Hoppd says that the Shelf will stay for them and that the User can only leave it. Continue with [UC-SHF-17](UC-SHF-17-hand-over-shelf.md).

**1b. Something was sent to Splitwise from the Shelf**
1. Hoppd adds that those expenses stay in Splitwise and can't be undone from Hoppd afterwards. Continue at step 2.

**1c. The User has drinks to send to Splitwise, of people who left**
1. Hoppd says so and offers to send them first ([UC-SHF-19](UC-SHF-19-send-to-splitwise.md)). Continue at step 2.

**2a. The User doesn't confirm**
1. Nothing is deleted.

## Exception flows

**3a. Someone joined in the meantime**
1. Hoppd deletes nothing and says so. Continue at 1a.

**3b. The Shelf was already deleted on another device**
1. Hoppd says it is gone and shows My Shelves.

## Postconditions
- **Success:** the Shelf, its purchases, drinks, log and open invitations are gone. Ratings, and other people's return Shelves, are unchanged.
- **Failure:** the Shelf is unchanged.

## Links
- **Rules:** R-SHF-01, R-SHF-27, R-SHF-32, R-SHF-39, R-SHF-40, R-SHF-51
- **Stories:** US-SHF-02, US-SHF-11
- [Shelves spec](../README.md)
