# UC-BO-16: Delete a beer or brewery

- **Primary actor:** Admin
- **Goal:** Take a verified beer or brewery that nobody uses out of the Catalog.
- **Preconditions:** The Admin is signed in and has it open. It is verified.
- **Trigger:** The Admin chooses to delete it.

## Main flow
1. The Backoffice checks that nothing refers to it.
2. The Backoffice asks the Admin to confirm that it can't be undone.
3. The Admin confirms.
4. The Backoffice checks again and deletes it, with its image and barcodes.
5. The Backoffice returns to the list.

## Alternative flows

**3a. The Admin cancels**
1. Nothing is deleted.

## Exception flows

**1a. A beer is in use**
1. The Backoffice says that it is in use, but not by whom. If it is a duplicate, the Admin can merge it instead ([UC-BO-15](UC-BO-15-merge-duplicates.md)). The use case ends.

**1b. A brewery has beers**
1. The Backoffice says so and links to those beers. The use case ends.

**4a. Something started to refer to it in the meantime**
1. The Backoffice deletes nothing. Continue at 1a or 1b.

**4b. It is already gone**
1. The Backoffice says so. Continue at step 5.

## Postconditions
- **Success:** the beer or brewery is gone, and its name stays in the history.
- **Failure:** it is still in the Catalog, unchanged.

## Links
- **Rules:** R-BO-35, R-BO-50, R-CAT-25
- **Stories:** US-BO-08
- [Backoffice spec](../README.md)
