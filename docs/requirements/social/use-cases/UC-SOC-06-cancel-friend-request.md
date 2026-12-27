# UC-SOC-06: Cancel a friend request

- **Primary actor:** User (the sender)
- **Goal:** Take back a request that hasn't been answered.
- **Preconditions:** The User is signed in and has sent a request that is still open.
- **Trigger:** The User chooses to cancel it, from their sent requests or the person's profile.

## Main flow
1. The User cancels the request.
2. Hoppd checks that it is still open.
3. Hoppd closes it and offers to send a request again. The receiver isn't notified.

## Alternative flows

None.

## Exception flows

**2a. The receiver accepted in the meantime**
1. Hoppd says that the two are now friends and changes nothing. The User can remove the friend ([UC-SOC-08](UC-SOC-08-remove-friend.md)).

**2b. The request ended in another way**
1. Hoppd says that it is no longer available, without saying why.

## Postconditions
- **Success:** there is no open request between the two, and the receiver can no longer accept it.
- **Failure:** nothing is changed by the User's action.

## Links
- **Rules:** R-SOC-13, R-SOC-15, R-SOC-36, R-SOC-37
- **Stories:** US-SOC-04
- [Social spec](../README.md)
