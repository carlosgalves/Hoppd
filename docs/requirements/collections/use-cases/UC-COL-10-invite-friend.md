# UC-COL-10: Invite a friend to a collection

- **Primary actor:** User (the owner, or a member with permission to invite)
- **Goal:** Get a friend to join a collection.
- **Preconditions:** The User is signed in and may invite people to the custom collection.
- **Trigger:** The User chooses to invite someone.

## Main flow
1. Hoppd shows the User's friends, marking those who are already members or invited, who can't be chosen.
2. The User chooses one or more friends.
3. If the User is the owner, Hoppd offers the four permissions for them, all off.
4. The User sends the invitations.
5. Hoppd checks them.
6. Hoppd sends each one, notifies the invited friends and shows them as invited, with the date the invitation expires, 7 days later.

## Alternative flows

**1a. The User has no friends to invite**
1. Hoppd says so and offers to find friends ([social spec](../../social/README.md)). The use case ends.

**3a. The User is a member, not the owner**
1. Hoppd says that new members start without permissions, which only the owner can give. Continue at step 4.

**6a. The User or the owner cancels an invitation that is still open**
1. Hoppd withdraws it, and the person can no longer accept it. They aren't notified.

**6b. An invitation isn't answered within 7 days**
1. Hoppd ends it and no longer shows the person as invited. Nobody is notified, and they can be invited again.

## Exception flows

**5a. A chosen person is no longer a friend, or was invited or joined in the meantime**
1. Hoppd sends them nothing, says so and sends the others.

**5b. The User may no longer invite people, or the collection was deleted**
1. Hoppd sends nothing and says so. The use case ends.

## Postconditions
- **Success:** each invited friend has one open invitation. Nobody is a member yet.
- **Failure:** nobody is invited or notified.

## Links
- **Rules:** R-COL-01, R-COL-24, R-COL-25, R-COL-28, R-COL-31, R-COL-33, R-COL-34, R-COL-38, R-CAT-40
- **Stories:** US-COL-08
- [Collections spec](../README.md)
