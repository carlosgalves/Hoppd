# UC-ACC-11: Unlink Splitwise

- **Primary actor:** User
- **Goal:** Stop Hoppd from using their Splitwise account.
- **Preconditions:** The User is signed in and has Splitwise linked.
- **Trigger:** The User chooses to unlink Splitwise in Settings.

## Main flow
1. Hoppd asks the User to confirm, and says that expenses already sent stay in Splitwise and that Hoppd will no longer be able to undo them.
2. The User confirms.
3. Hoppd deletes the access it stored and confirms.

## Alternative flows

**2a. The User doesn't confirm**
1. Nothing changes.

## Exception flows

**3a. The access can't be deleted**
1. Hoppd says so, shows Splitwise as still linked and offers to try again.

## Postconditions
- **Success:** Hoppd can no longer reach the Splitwise account. Shelves, purchases and drinks are unchanged.
- **Failure:** Splitwise is still linked.

## Links
- **Rules:** R-ACC-37
- **Stories:** US-ACC-10
- [Accounts spec](../README.md)
