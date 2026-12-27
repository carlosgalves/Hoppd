# UC-BO-19: Delete reference data

- **Primary actor:** Admin
- **Goal:** Remove a family, style, tag, vessel or country that nothing uses.
- **Preconditions:** The Admin is signed in and has it open.
- **Trigger:** The Admin chooses to delete it.

## Main flow
1. The Backoffice checks that nothing refers to it.
2. The Backoffice asks the Admin to confirm.
3. The Admin confirms.
4. The Backoffice checks again and deletes it.
5. The Backoffice returns to the list.

## Alternative flows

**3a. The Admin cancels**
1. Nothing is deleted.

## Exception flows

**1a. It is in use**
1. The Backoffice says so, but not by whom. For a tag, it offers to merge it into another ([UC-BO-20](UC-BO-20-merge-tags.md)). The use case ends.

**4a. Something started to use it in the meantime**
1. The Backoffice deletes nothing. Continue at 1a.

**4b. It is already gone**
1. The Backoffice says so. Continue at step 5.

## Postconditions
- **Success:** the item is gone and can no longer be chosen. Its name stays in the history.
- **Failure:** nothing changes.

## Links
- **Rules:** R-BO-44, R-BO-50, R-CAT-25
- **Stories:** US-BO-11
- [Backoffice spec](../README.md)
