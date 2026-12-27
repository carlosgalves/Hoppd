# UC-COL-13: Remove a member

- **Primary actor:** User (the owner)
- **Goal:** Stop someone from taking part in the collection.
- **Preconditions:** The User is signed in and owns a collection with at least one member.
- **Trigger:** The User chooses to remove a member.

## Main flow
1. Hoppd explains that the member will lose access to the collection, that the beers they added stay, and asks the User to confirm.
2. The User confirms.
3. Hoppd removes the member, ends the open invitations they sent and confirms. The member isn't notified.

## Alternative flows

**1a. The collection's visibility would still let that person see it**
1. Hoppd adds that they will still be able to see the collection, but not take part. Continue at step 2.

**2a. The User doesn't confirm**
1. Nothing changes.

## Exception flows

**3a. The member already left**
1. Hoppd says so and updates the members.

## Postconditions
- **Success:** the person isn't a member and has no permissions. Their beers stay, with their name, and they can be invited again.
- **Failure:** the person is still a member.

## Links
- **Rules:** R-COL-19, R-COL-25, R-COL-28, R-COL-29, R-COL-31, R-COL-34, R-COL-38
- **Stories:** US-COL-10
- [Collections spec](../README.md)
