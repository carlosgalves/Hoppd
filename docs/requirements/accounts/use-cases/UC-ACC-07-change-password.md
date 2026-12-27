# UC-ACC-07: Change my password

- **Primary actor:** User
- **Goal:** Have a new password for their account.
- **Preconditions:** The User is signed in to an account with a password. Accounts that use only Google don't have this option.
- **Trigger:** The User chooses to change their password in Settings.

## Main flow
1. Hoppd asks for the current password and a new one.
2. The User enters both and confirms.
3. Hoppd checks them and saves the new password.
4. Hoppd signs the User out of every other device and says so.

## Alternative flows

**1a. The User forgot the current password**
1. Hoppd offers to send an email with a link to reset it ([UC-ACC-04](UC-ACC-04-recover-access.md)).

**2a. The new password is too short or too long**
1. Hoppd says so next to it, and the User can't confirm until it is right.

## Exception flows

**3a. The current password is wrong**
1. Hoppd says so and changes nothing. Continue at step 1.

**3b. There were too many attempts**
1. Hoppd says to try again later and changes nothing.

**4a. The other devices couldn't be signed out**
1. Hoppd says that the password was changed but other devices may still be signed in, and offers to try again.

## Postconditions
- **Success:** only the new password works. The User stays signed in here, and other devices lose access within an hour.
- **Failure:** the old password still works.

## Links
- **Rules:** R-ACC-08, R-ACC-10, R-ACC-22, R-ACC-23, R-ACC-28
- **Stories:** US-ACC-06
- [Accounts spec](../README.md)
