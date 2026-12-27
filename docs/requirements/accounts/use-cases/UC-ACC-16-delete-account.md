# UC-ACC-16: Delete my account

- **Primary actor:** User
- **Goal:** Leave Hoppd and have their personal data deleted.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to delete their account in Settings.

## Main flow
1. Hoppd says that deletion is immediate and permanent, what will be deleted, and that scores, verified beers and entries on group Shelves stay without a name. It offers an export.
2. The User continues without one.
3. Hoppd asks the User to type their username.
4. The User types it and confirms.
5. Hoppd deletes the account as set out in R-ACC-53, passes on what is shared, and notifies the new owners.
6. Hoppd signs the User out and confirms that the account is gone. Other devices lose access within an hour.

## Alternative flows

**1a. The User owns collections or group Shelves with other members**
1. Hoppd lists each one with the member who will own it.
2. The User can hand over a collection to someone else first ([UC-COL-15](../../collections/use-cases/UC-COL-15-hand-over-collection.md)), or choose another member for a Shelf ([UC-SHF-17](../../shelves/use-cases/UC-SHF-17-hand-over-shelf.md)). Continue at step 2.

**2a. The User wants an export**
1. Continue with [UC-ACC-15](UC-ACC-15-export-data.md), then at step 3.

**2b. The User has Splitwise linked**
1. Hoppd also says that expenses already sent stay in Splitwise. Continue at step 3.

**4a. The User changes their mind**
1. Nothing is deleted. Collections already handed over stay with their new owner.

## Exception flows

**4b. The username doesn't match**
1. The User can't confirm until it does. Upper and lower case don't matter.

**5a. A chosen member has left in the meantime**
1. Hoppd passes the Shelf to the longest-standing member instead. If nobody is left, it is deleted.

**5b. Something fails**
1. Hoppd deletes nothing, says so and offers to try again. The User is still signed in.

## Postconditions
- **Success:** the account and personal data are gone, and what stays has no name or link to the User. The username and email address can be used again.
- **Failure:** the account and all its data are as they were.

## User flow

```mermaid
flowchart TD
    Start[Delete my account] --> Explain[What goes, what stays, who gets shared things]
    Explain --> Export{Export first?}
    Export -->|Yes| File[Save the file]
    File --> Type
    Export -->|No| Type[Type username]
    Type -->|Matches and confirmed| Delete{Deleted?}
    Type -->|Changed their mind| Keep[Nothing is deleted]
    Delete -->|Yes| Gone[Signed out, account gone]
    Delete -->|Something failed| Retry[Nothing is deleted, offer to try again]
```

## Links
- **Rules:** R-ACC-28, R-ACC-51 to R-ACC-56, R-CAT-23, R-RAT-46, R-RAT-47, R-COL-36 to R-COL-38
- **Stories:** US-ACC-14
- [Accounts spec](../README.md)
