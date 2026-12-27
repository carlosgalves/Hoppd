# UC-SHF-12: Invite a friend to a Shelf

- **Primary actor:** User (the owner, or a member with permission to invite)
- **Goal:** Get a friend to join a group Shelf.
- **Preconditions:** The User is signed in and may invite people to the group Shelf.
- **Trigger:** The User chooses to invite someone.

## Main flow
1. Hoppd shows the User's friends, marking those who are already members or invited, who can't be chosen.
2. The User chooses one or more friends.
3. If the User is the owner, Hoppd offers the five permissions for them, with only recording drinks on.
4. The User sends the invitations.
5. Hoppd checks them.
6. Hoppd sends each one, notifies the invited friends and shows them as invited, with the date the invitation expires, 7 days later.

## Alternative flows

**1a. The User has no friends to invite**
1. Hoppd says so and offers to find friends ([UC-SOC-01](../../social/use-cases/UC-SOC-01-find-user.md)). The use case ends.

**3a. The User is a member, not the owner**
1. Hoppd says that new members can only record drinks until the owner decides otherwise. Continue at step 4.

**6a. The User or the owner cancels an invitation that is still open**
1. Hoppd withdraws it, and the person can no longer accept it. They aren't notified.

**6b. An invitation isn't answered within 7 days**
1. Hoppd ends it and no longer shows the person as invited. Nobody is notified, and they can be invited again.

## Exception flows

**5a. A chosen person is no longer a friend, or was invited or joined in the meantime**
1. Hoppd sends them nothing, says so and sends the others.

**5b. The User may no longer invite people, or the Shelf is gone**
1. Hoppd sends nothing and says so. The use case ends.

## Postconditions
- **Success:** each invited friend has one open invitation. Nobody is a member yet.
- **Failure:** nobody is invited or notified.

## Links
- **Rules:** R-SHF-30 to R-SHF-32, R-SHF-36 to R-SHF-38, R-SHF-53, R-SHF-54
- **Stories:** US-SHF-10
- [Shelves spec](../README.md)
