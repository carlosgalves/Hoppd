# UC-ACC-08: Sign out

- **Primary actor:** User
- **Goal:** Stop a device from having access to their account.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to sign out.

## Main flow
1. Hoppd asks whether to sign out of this device or of all devices.
2. The User chooses this device.
3. Hoppd stops push notifications to the device, ends the session and removes the User's data from the device.
4. Hoppd opens as it does for someone without an account, in the same language and theme.

## Alternative flows

**2a. The User chooses all devices**
1. Hoppd ends every session. The other devices lose access within an hour. Continue at step 3.

**2b. The User changes their mind**
1. Nothing changes.

**2c. The device has unsent changes**
1. Hoppd says how many there are and that signing out loses them. With a connection, it offers to send them first.
2. The User sends them, continues without them, or stays signed in. Unless they stay, continue at step 3.

## Exception flows

**3a. There is no connection**
1. Hoppd still removes the User's data from this device and signs out here. It finishes the rest when it is next online.
2. If the User chose all devices, Hoppd says that the others are still signed in, and that they need to sign in again to sign those out.

## Postconditions
- **Success:** this device shows nothing of the User's and gets none of their push notifications. Other devices are signed out only if the User chose that.
- **Failure:** the User is still signed in and is told so.

## Links
- **Rules:** R-ACC-20, R-ACC-26 to R-ACC-28
- **Stories:** US-ACC-07
- [Accounts spec](../README.md)
