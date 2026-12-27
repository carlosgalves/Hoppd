# UC-SOC-08: Remove a friend

- **Primary actor:** User
- **Goal:** Stop being friends with someone.
- **Preconditions:** The User is signed in, and the two are friends.
- **Trigger:** The User chooses to remove the friend, from their friends or the friend's profile.

## Main flow
1. Hoppd asks the User to confirm. It says that each will lose access to what the other shares only with friends, and that shared collections and Shelves stay as they are.
2. The User confirms.
3. Hoppd ends the friendship and any open collection invitations between the two, and confirms to the User. The other person isn't told.

## Alternative flows

**2a. The User doesn't confirm**
1. Nothing changes.

## Exception flows

**3a. The friendship already ended**
1. Hoppd says that the two are no longer friends and changes nothing else.

## Postconditions
- **Success:** the two aren't friends, and either can send a new request. Likes stay.
- **Failure:** the two are still friends.

## Links
- **Rules:** R-SOC-18, R-SOC-19, R-SOC-36, R-RAT-38, R-COL-28, R-COL-30
- **Stories:** US-SOC-06
- [Social spec](../README.md)
