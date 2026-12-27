# UC-SOC-09: Share my invite link

- **Primary actor:** User
- **Goal:** Let someone become a friend without searching or sending a request.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to invite friends to Hoppd.

## Main flow
1. Hoppd shows the User's invite link and its QR code, and says that anyone who has the link can become a friend until it is reset.
2. The User shares the link through another app.
3. Hoppd hands the link to that app.

## Alternative flows

**2a. The User copies the link**
1. Hoppd copies it and confirms. The use case ends.

**2b. The User shows the QR code**
1. The other person reads it with their phone's camera and continues with [UC-SOC-10](UC-SOC-10-accept-invite-link.md). The use case ends.

**2c. The User resets the link**
1. Continue with [UC-SOC-11](UC-SOC-11-reset-invite-link.md).

## Exception flows

**3a. The device can't share to another app**
1. Hoppd offers to copy the link instead.

## Postconditions
- **Success:** the other person has the link. The two become friends only when that person confirms.
- **Failure:** the link is unchanged and still works.

## Links
- **Rules:** R-SOC-20, R-SOC-21, R-SOC-23
- **Stories:** US-SOC-07
- [Social spec](../README.md)
