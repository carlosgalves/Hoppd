# UC-ACC-04: Recover account

- **Primary actor:** Visitor (with an account)
- **Goal:** Get back in after forgetting the password.
- **Preconditions:** The visitor isn't signed in.
- **Trigger:** The visitor says they forgot their password.

## Main flow
1. Hoppd asks for the account's email address, and also offers to continue with Google.
2. The visitor enters the address.
3. Hoppd says that if there is an account with that address, an email is on its way. It says the same whether or not there is one.
4. The visitor opens the link in the email.
5. Hoppd asks for a new password.
6. The visitor enters one.
7. Hoppd saves it, signs the User out everywhere else, and confirms.

## Alternative flows

**2a. The visitor continues with Google**
1. Continue with [UC-ACC-02](UC-ACC-02-continue-with-google.md). It reaches the same account if Google is linked, or if its address matches the account's.

**4a. No email arrives**
1. The visitor looks in the spam folder, or asks for another after a minute.
2. If they mistyped the address when signing up, only Google or the maintainer can help. Hoppd shows how to contact them.

## Exception flows

**2b. Too many requests**
1. Hoppd says to try again later (R-ACC-10).

**5a. The link has expired or was already used**
1. Hoppd says so and offers to send another. Continue at step 1.

**6a. The password isn't valid**
1. Hoppd says why. Continue at step 5.

## Postconditions
- **Success:** the new password works and the old one doesn't.
- **Failure:** the password hasn't changed, and Hoppd revealed nothing about the account.

## Links
- **Rules:** R-ACC-08, R-ACC-10, R-ACC-14, R-ACC-18, R-ACC-22 to R-ACC-25
- **Stories:** US-ACC-04
- [Accounts spec](../README.md)
