# UC-SOC-07: View my friends and requests

- **Primary actor:** User
- **Goal:** See who their friends are and which requests are waiting.
- **Preconditions:** The User is signed in.
- **Trigger:** The User opens their friends.

## Main flow
1. Hoppd shows the requests received, the requests sent, both newest first, and the User's friends by username.
2. The User chooses a friend.
3. Hoppd opens their profile ([UC-SOC-02](UC-SOC-02-view-profile.md)).

## Alternative flows

**1a. The User has no friends yet**
1. Hoppd says so, and offers to find people ([UC-SOC-01](UC-SOC-01-find-user.md)) or share an invite link ([UC-SOC-09](UC-SOC-09-share-invite-link.md)).

**2a. The User chooses a request**
1. Continue with [UC-SOC-05](UC-SOC-05-answer-friend-request.md) if they received it, or [UC-SOC-06](UC-SOC-06-cancel-friend-request.md) if they sent it.

**2b. The User removes a friend**
1. Continue with [UC-SOC-08](UC-SOC-08-remove-friend.md).

## Exception flows

**3a. The friend deleted their account in the meantime**
1. Hoppd says the profile isn't available, and updates the list.

## Postconditions
- **Success:** the User sees all their friends and open requests. Nobody else can see this list.
- **Failure:** nothing is changed.

## Links
- **Rules:** R-SOC-13, R-SOC-15 to R-SOC-17
- **Stories:** US-SOC-06
- [Social spec](../README.md)
