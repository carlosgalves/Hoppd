# UC-ACC-05: Link Google

- **Primary actor:** User
- **Goal:** Be able to sign in to the same account with Google.
- **Preconditions:** The User is signed in to an account with a password, and no Google account is linked.
- **Trigger:** The User chooses to link Google, in Settings or just after signing up.

## Main flow
1. Hoppd opens Google's sign-in.
2. The User chooses their Google account and agrees.
3. Hoppd checks that it isn't linked to another account.
4. Hoppd links it and shows its email address in Settings.

## Alternative flows

**3a. The Google account has a different email address**
1. Hoppd links it all the same. The account's own address doesn't change.

## Exception flows

**2a. The User cancels, or Google fails**
1. Hoppd says that nothing was linked and offers to try again.

**3b. The Google account is linked to another Hoppd account**
1. Hoppd says that it is already in use, without saying by whom, and changes nothing.

## Postconditions
- **Success:** the User can sign in with Google or with their password, and reaches the same account.
- **Failure:** the account's sign-in methods haven't changed.

## Links
- **Rules:** R-ACC-01, R-ACC-03, R-ACC-13 to R-ACC-15, R-ACC-17
- **Stories:** US-ACC-05
- [Accounts spec](../README.md)
