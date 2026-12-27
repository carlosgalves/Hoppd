# UC-SHF-15: Remove a member

- **Primary actor:** User (the owner)
- **Goal:** Stop someone from taking part in the Shelf.
- **Preconditions:** The User is signed in and owns a group Shelf with at least one member.
- **Trigger:** The User chooses to remove a member.

## Main flow
1. Hoppd explains that the member will lose access, that beer they bought and nobody drank goes back to them, that their drinks stay in the history, and asks the User to confirm.
2. The User confirms.
3. Hoppd removes the member, ends the open invitations they sent, moves the units left of what they bought to their return Shelf and logs it.
4. Hoppd confirms.

## Alternative flows

**1a. The member bought beer whose drinks weren't sent to Splitwise yet**
1. Hoppd adds that the member will no longer be able to send them. Continue at step 2.

**2a. The User doesn't confirm**
1. Nothing changes.

**3a. Beer went back to the member**
1. Hoppd notifies them that they were removed and where their beer is. Without such beer, they aren't notified.

## Exception flows

**3b. The member already left**
1. Hoppd says so and updates the members.

## Postconditions
- **Success:** the person isn't a member. Their beer left is on their return Shelf, and they can be invited again.
- **Failure:** the person is still a member, and the beer is unchanged.

## Links
- **Rules:** R-SHF-26, R-SHF-29, R-SHF-31, R-SHF-32, R-SHF-35 to R-SHF-38, R-SHF-51, R-SHF-53
- **Stories:** US-SHF-11
- [Shelves spec](../README.md)
