# UC-SHF-20: Undo a send to Splitwise

- **Primary actor:** User (the one who sent it)
- **Goal:** Take back an expense, to correct it or because it was a mistake.
- **Preconditions:** The User is signed in, is still on the Shelf, sent the expense, and hasn't unlinked Splitwise since.
- **Trigger:** The User chooses to undo a send, from the Shelf's history or from a drink that was sent.

## Main flow
1. Hoppd shows the expense's date, total and drinks, says that it will be deleted in Splitwise for everyone in it and that the drinks can be changed again, and asks the User to confirm.
2. The User confirms.
3. Hoppd deletes the expense in Splitwise.
4. Splitwise confirms it.
5. Hoppd reopens the drinks and confirms.

## Alternative flows

**1a. Shares were settled by hand**
1. Hoppd adds that it can't undo those payments. Continue at step 2.

**2a. The User doesn't confirm**
1. Nothing changes.

**4a. The expense was already deleted in Splitwise**
1. Hoppd says so. Continue at step 5.

## Exception flows

**1b. The User unlinked Splitwise after sending**
1. Hoppd says that the send can't be undone from Hoppd any more, even if they link it again. The use case ends.

**4b. Splitwise refuses or doesn't answer**
1. Hoppd keeps the drinks as sent, says so and offers to try again.

**4c. The User's access to Splitwise no longer works**
1. Hoppd keeps the drinks as sent, says so and offers to link the same account again ([UC-ACC-10](../../accounts/use-cases/UC-ACC-10-link-splitwise.md)).

## Postconditions
- **Success:** the expense is gone from Splitwise, and its drinks can be corrected and sent again.
- **Failure:** the expense and the drinks are unchanged.

## Links
- **Rules:** R-SHF-21, R-SHF-49, R-SHF-50, R-ACC-37
- **Stories:** US-SHF-12
- [Shelves spec](../README.md)
