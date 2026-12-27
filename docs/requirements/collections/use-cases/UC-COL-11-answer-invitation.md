# UC-COL-11: Answer an invitation

- **Primary actor:** User (the invited person)
- **Goal:** Decide whether to join a friend's collection.
- **Preconditions:** The User is signed in and has been invited.
- **Trigger:** The User opens the notification, or the invitation in My collections.

## Main flow
1. Hoppd shows the collection's name, description, owner and members, who invited the User, what they will be allowed to do, and when the invitation expires.
2. The User accepts.
3. Hoppd checks that the invitation is still open.
4. Hoppd makes the User a member and opens the collection.

## Alternative flows

**1a. The User may already see the collection**
1. Hoppd also offers to look at its beers before answering ([UC-COL-01](UC-COL-01-view-collection.md)).

**2a. The User declines**
1. Hoppd ends the invitation. The person who sent it isn't notified.

**2b. The User doesn't answer**
1. The invitation stays in My collections until it expires, 7 days after it was sent.

## Exception flows

**1b. The invitation has expired, was cancelled or has ended**
1. Hoppd says it has expired, if so. Otherwise it says the invitation is no longer available, without saying why. The use case ends.

**3a. The invitation ended while the User was reading it**
1. Hoppd says so as in 1b. The User doesn't become a member.

## Postconditions
- **Success:** the User is a member with the permissions chosen by the owner, or the invitation is declined.
- **Failure:** the User isn't a member.

## Links
- **Rules:** R-COL-24, R-COL-25, R-COL-27, R-COL-28, R-COL-33, R-COL-38
- **Stories:** US-COL-09
- [Collections spec](../README.md)
