# UC-SHF-13: Answer an invitation

- **Primary actor:** User (the invited person)
- **Goal:** Decide whether to join a friend's Shelf.
- **Preconditions:** The User is signed in and has been invited.
- **Trigger:** The User opens the notification, or the invitation in My Shelves.

## Main flow
1. Hoppd shows the Shelf's name, currency, owner and members, who invited the User, what they will be allowed to do, and when the invitation expires. It says that the beer is visible only after joining.
2. The User accepts.
3. Hoppd checks that the invitation is still open.
4. Hoppd makes the User a member and opens the Shelf.

## Alternative flows

**2a. The User declines**
1. Hoppd ends the invitation. The person who sent it isn't notified.

**2b. The User doesn't answer**
1. The invitation stays in My Shelves until it expires, 7 days after it was sent.

## Exception flows

**1a. The invitation has expired, was cancelled or has ended**
1. Hoppd says it has expired, if so. Otherwise it says the invitation is no longer available, without saying why. The use case ends.

**3a. The invitation ended while the User was reading it**
1. Hoppd says so as in 1a. The User doesn't become a member.

## Postconditions
- **Success:** the User is a member with the permissions shown, or the invitation is declined.
- **Failure:** the User isn't a member.

## Links
- **Rules:** R-SHF-30 to R-SHF-33, R-SHF-37, R-SHF-53, R-SHF-54
- **Stories:** US-SHF-10
- [Shelves spec](../README.md)
