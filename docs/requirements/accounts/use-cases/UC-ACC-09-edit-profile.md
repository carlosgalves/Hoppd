# UC-ACC-09: Edit my profile

- **Primary actor:** User
- **Goal:** Change how others see them.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to edit their profile.

## Main flow
1. Hoppd shows the username, avatar, bio and country, and says that the username and avatar are visible even on a private profile.
2. The User changes any of them. Hoppd says, as they type, whether a new username is valid and free.
3. The User saves.
4. Hoppd saves the changes, shows them everywhere at once and confirms.

## Alternative flows

**2a. The User chooses an avatar**
1. Hoppd lets them pick or take a photo and crop it.
2. Hoppd shrinks it and removes its location data. Continue at step 3.

**2b. The User removes the avatar, bio or country**
1. Hoppd leaves it empty. Without an avatar, the username's first letter is shown. Continue at step 3.

**2c. The User changes the username**
1. Hoppd says that the old one will be free for anyone, and that links to the profile still work. Continue at step 3.

**3a. The User leaves without saving**
1. If something changed, Hoppd asks whether to discard it.

## Exception flows

**2d. The device doesn't allow access to the camera or photos**
1. Hoppd says how to allow it. Everything else can still be edited.

**4a. Someone took the username in the meantime**
1. Hoppd says so, saves nothing and keeps what was entered. Back to step 2.

**4b. The avatar can't be uploaded**
1. Hoppd says so, saves nothing, and offers to try again or save without the new avatar.

## Postconditions
- **Success:** the profile shows the changes. Its visibility and link are the same.
- **Failure:** the profile is unchanged.

## Links
- **Rules:** R-ACC-05, R-ACC-32 to R-ACC-35, R-CAT-10, R-SOC-04, R-SOC-08
- **Stories:** US-ACC-09
- [Accounts spec](../README.md)
