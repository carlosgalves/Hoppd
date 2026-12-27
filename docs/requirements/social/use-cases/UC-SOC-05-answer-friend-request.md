# UC-SOC-05: Answer a friend request

- **Primary actor:** User (the receiver)
- **Goal:** Decide whether to become friends with someone who asked.
- **Preconditions:** The User is signed in and has received a friend request.
- **Trigger:** The User opens the request from its notification, their friends or the sender's profile.

## Main flow
1. Hoppd shows the sender's username and avatar, and when they asked.
2. The User accepts.
3. Hoppd checks that the request is still open.
4. Hoppd makes the two friends, notifies the sender and confirms.

## Alternative flows

**2a. The User declines**
1. Hoppd checks that the request is still open and closes it. The sender isn't told. The use case ends.

**2b. The User looks at the sender's profile first**
1. Hoppd opens it with what the User may already see ([UC-SOC-02](UC-SOC-02-view-profile.md)). Continue at step 2.

**2c. The User leaves without answering**
1. The request stays open.

## Exception flows

**3a. The request is no longer open**
1. Hoppd says that it is no longer available, without saying why, and changes nothing. If the two are already friends, it says that instead.

## Postconditions
- **Success:** the request is closed. If it was accepted, each sees the other's profile as a friend.
- **Failure:** the two aren't made friends, and nobody is notified.

## Links
- **Rules:** R-SOC-02, R-SOC-13, R-SOC-14, R-SOC-16, R-SOC-35 to R-SOC-37, R-CAT-40
- **Stories:** US-SOC-05
- [Social spec](../README.md)
