# UC-SOC-04: Send a friend request

- **Primary actor:** User
- **Goal:** Ask someone to be friends.
- **Preconditions:** The User is signed in and has found the person, who isn't their friend.
- **Trigger:** The User chooses to add them as a friend.

## Main flow
1. The User sends the request.
2. Hoppd checks that it can be sent.
3. Hoppd saves the request, notifies the person and shows the request as sent.

## Alternative flows

**1a. The person already sent the User a request**
1. Hoppd offers to answer that one instead. Continue with [UC-SOC-05](UC-SOC-05-answer-friend-request.md).

## Exception flows

**2a. The other person sent a request at the same moment**
1. Hoppd saves no second request, says that the person has already asked, and offers to answer ([UC-SOC-05](UC-SOC-05-answer-friend-request.md)).

**2b. The two became friends in the meantime, or the User already sent a request on another device**
1. Hoppd saves nothing and shows how the two are now connected.

**2c. The person deleted their account in the meantime**
1. Hoppd saves nothing and says the profile isn't available.

## Postconditions
- **Success:** there is one open request between the two. Neither sees more of the other than before.
- **Failure:** no request is saved, and nobody is notified.

## Links
- **Rules:** R-SOC-11, R-SOC-12, R-SOC-15, R-SOC-16, R-SOC-35, R-CAT-40
- **Stories:** US-SOC-04
- [Social spec](../README.md)
