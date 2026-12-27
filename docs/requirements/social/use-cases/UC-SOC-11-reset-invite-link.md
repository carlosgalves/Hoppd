# UC-SOC-11: Reset my invite link

- **Primary actor:** User
- **Goal:** Stop a link that reached the wrong people from working.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to reset their invite link.

## Main flow
1. Hoppd asks the User to confirm. It says that the current link and QR code will stop working, and that friends made through them stay.
2. The User confirms.
3. Hoppd replaces the link, and shows the new one with its QR code.

## Alternative flows

**2a. The User doesn't confirm**
1. Nothing changes, and the current link still works.

## Exception flows

**3a. The link can't be replaced**
1. Hoppd says so, says that the old link still works, and offers to try again.

## Postconditions
- **Success:** only the new link works. The User's friends are unchanged.
- **Failure:** the old link still works.

## Links
- **Rules:** R-SOC-20, R-SOC-23, R-SOC-24
- **Stories:** US-SOC-07
- [Social spec](../README.md)
