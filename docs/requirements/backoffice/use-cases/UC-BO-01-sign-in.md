# UC-BO-01: Sign in to the Backoffice

- **Primary actor:** Admin
- **Goal:** Get into the Backoffice.
- **Preconditions:** The Backoffice is running on this computer, and the Admin isn't signed in.
- **Trigger:** The Admin opens the Backoffice.

## Main flow
1. The Backoffice asks for an email address and password.
2. The Admin enters them.
3. The Backoffice checks them, and that the account is an Admin account.
4. The Backoffice opens the overview ([UC-BO-03](UC-BO-03-view-overview.md)).

## Alternative flows

**1a. The Admin is still signed in from before**
1. Continue at step 4.

## Exception flows

**3a. The email address or password is wrong**
1. The Backoffice says that signing in failed, without saying which of the two is wrong. Continue at step 2.

**3b. The password is right, but it isn't an Admin account**
1. The Backoffice says that the account can't use the Backoffice and doesn't sign it in.

**3c. There were too many attempts in a short time**
1. The Backoffice says to try again later (R-ACC-10).

## Postconditions
- **Success:** the Admin is signed in.
- **Failure:** nobody is signed in, and nothing in the Backoffice was shown.

## Links
- **Rules:** R-BO-01 to R-BO-04, R-ACC-10
- **Stories:** US-BO-01
- [Backoffice spec](../README.md)
