# UC-BO-18: Add or edit reference data

- **Primary actor:** Admin
- **Goal:** Keep the families, styles, tags, vessels and countries right.
- **Preconditions:** The Admin is signed in.
- **Trigger:** The Admin opens one kind of reference data.

## Main flow
1. The Backoffice lists its items by English name, and marks those without a `pt-PT` name. Styles are grouped by main family.
2. The Admin chooses to add one, or opens an existing one.
3. The Backoffice asks for its details or shows the current ones.
4. The Admin fills them in or changes them, and saves.
5. The Backoffice checks the details, and that nobody else changed them in the meantime.
6. The Backoffice saves them. A new item can be used at once, and a new name shows everywhere.

## Alternative flows

**4a. The Admin moves a style to another main family**
1. The Backoffice says how many beers will move with it.
2. The Admin confirms. Continue at step 5.

**4b. The Admin cancels**
1. The Backoffice discards the changes.

**4c. The Admin changes which other families a style appears in**
1. No beer changes. Continue at step 5.

## Exception flows

**5a. The name or country code is already taken, or a required one is missing**
1. The Backoffice points it out and, for a name or code, shows which item has it. Continue at step 4.

**5b. A new review tag has the name of a waiting suggestion**
1. The Backoffice offers to approve the suggestion instead ([UC-BO-07](UC-BO-07-decide-suggested-tag.md)).

**5c. Another Admin changed or deleted it in the meantime**
1. The Backoffice saves nothing and shows both versions, or says that it is gone. Continue at step 4.

## Postconditions
- **Success:** the item is saved, and the change is in the history.
- **Failure:** nothing changes.

## Links
- **Rules:** R-BO-41 to R-BO-43, R-BO-53, R-CAT-01 to R-CAT-05, R-CAT-43, R-CAT-44
- **Stories:** US-BO-11
- [Backoffice spec](../README.md)
