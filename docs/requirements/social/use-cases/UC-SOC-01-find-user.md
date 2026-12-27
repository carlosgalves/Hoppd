# UC-SOC-01: Find a User

- **Primary actor:** User
- **Goal:** Find a person in Hoppd by username.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to find people.

## Main flow
1. The User types at least 2 characters of a username.
2. Hoppd shows the Users whose username contains them, with their avatars: an exact match first, then friends, then everyone else. It marks friends and people with an open request.
3. The User chooses a person.
4. Hoppd opens their profile ([UC-SOC-02](UC-SOC-02-view-profile.md)).

## Alternative flows

**1a. The User would rather invite someone**
1. Continue with [UC-SOC-09](UC-SOC-09-share-invite-link.md).

**2a. Nobody matches**
1. Hoppd says so and offers to change the text or share an invite link.

## Exception flows

**4a. The person deleted their account in the meantime**
1. Hoppd says the profile isn't available. Continue at step 1.

## Postconditions
- **Success:** the User has found the person, or is told that nobody matches.
- **Failure:** nothing changes.

## Links
- **Rules:** R-SOC-04, R-SOC-09, R-SOC-10
- **Stories:** US-SOC-01
- [Social spec](../README.md)
