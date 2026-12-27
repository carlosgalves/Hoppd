# UC-ACC-06: Unlink Google

- **Primary actor:** User
- **Goal:** Stop a Google account from opening their Hoppd account.
- **Preconditions:** The User is signed in, and a Google account is linked.
- **Trigger:** The User chooses to unlink Google in Settings.

## Main flow
1. If the two email addresses match, Hoppd says that continuing with Google later links it again. It also warns that without Google, a forgotten password can be reset only by email, and asks for confirmation.
2. The User confirms.
3. Hoppd removes the link and confirms.

## Alternative flows

**1a. The account has no password**
1. Hoppd doesn't allow unlinking, and says that Google is the only way to sign in to this account.

**2a. The User doesn't confirm**
1. Nothing changes.

## Exception flows

**3a. The link was already removed on another device**
1. Hoppd says that Google is no longer linked.

## Postconditions
- **Success:** Google is no longer linked, and the password still works. The User stays signed in.
- **Failure:** Google is still linked.

## Links
- **Rules:** R-ACC-01, R-ACC-14, R-ACC-16, R-ACC-24
- **Stories:** US-ACC-05
- [Accounts spec](../README.md)
