# UC-ACC-10: Link Splitwise

- **Primary actor:** User
- **Goal:** Be able to send Shelf expenses to their own Splitwise account.
- **Preconditions:** The User is signed in, has a Splitwise account, and hasn't linked one.
- **Trigger:** The User chooses to link Splitwise, in Settings or when sending an expense.

## Main flow
1. Hoppd explains what it will store, what it will send to Splitwise and when, and links the privacy policy.
2. The User agrees.
3. Hoppd opens Splitwise.
4. The User signs in there and allows access.
5. Hoppd stores the access, links the account and confirms.

## Alternative flows

**2a. The User doesn't agree**
1. Nothing is linked, and Splitwise isn't contacted.

**5a. The User came from sending an expense**
1. Hoppd takes them back to it ([UC-SHF-19](../../shelves/use-cases/UC-SHF-19-send-to-splitwise.md)).

## Exception flows

**4a. The User refuses access, or Splitwise doesn't answer**
1. Hoppd says that nothing was linked, and offers to try again.

## Postconditions
- **Success:** the User can use Send to Splitwise. Nothing has been sent yet.
- **Failure:** Hoppd stores nothing from Splitwise. Everything else works as before.

## Links
- **Rules:** R-ACC-36
- **Stories:** US-ACC-10
- [Accounts spec](../README.md), [ADR 0005](../../../adr/0005-shelves-track-beer-splitwise-handles-money.md)
