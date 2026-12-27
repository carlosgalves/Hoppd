# UC-ACC-03: Sign in with email

- **Primary actor:** Visitor (with an account)
- **Goal:** Get into their account.
- **Preconditions:** The visitor isn't signed in.
- **Trigger:** The visitor chooses to sign in, or does something that needs an account.

## Main flow
1. Hoppd asks for the email address and password, and offers Google instead.
2. The visitor enters them and signs in.
3. Hoppd checks them and signs the User in.
4. Hoppd returns to what the User was doing before.

## Alternative flows

**1a. The visitor prefers Google**
1. Continue with [UC-ACC-02](UC-ACC-02-continue-with-google.md).

**1b. The visitor has no account**
1. Continue with [UC-ACC-01](UC-ACC-01-sign-up-with-email.md).

**1c. The visitor forgot their password**
1. Continue with [UC-ACC-04](UC-ACC-04-recover-access.md).

## Exception flows

**3a. The address is unknown, the password is wrong or the account has no password**
1. Hoppd says that the address or password is wrong, with the same message in every case. Continue at step 1, with the address kept.

**3b. There were too many attempts**
1. Hoppd says to try again later, even if the password is right.

**3c. It is an Admin account**
1. Hoppd says that the account works only in the Backoffice and doesn't sign it in.

## Postconditions
- **Success:** the User is signed in on this device and stays so until R-ACC-20 ends it.
- **Failure:** nobody is signed in. The message doesn't say whether the address has an account, unless the password was right.

## Links
- **Rules:** R-ACC-10, R-ACC-18 to R-ACC-21
- **Stories:** US-ACC-03
- [Accounts spec](../README.md)
