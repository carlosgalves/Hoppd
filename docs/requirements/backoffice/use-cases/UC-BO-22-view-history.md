# UC-BO-22: View the history

- **Primary actor:** Admin
- **Goal:** See what was changed, when, why and by which Admin.
- **Preconditions:** The Admin is signed in.
- **Trigger:** The Admin opens the history, or the history of one beer, brewery or reference item.

## Main flow
1. The Backoffice lists the entries, newest first, each with its date, Admin, action and item.
2. The Admin opens one.
3. The Backoffice shows it in full, with each change before and after, and the reason, if any.
4. The Admin opens the item from there.

## Alternative flows

**1a. The Admin narrows the list**
1. The Admin filters by date, action, kind of item or Admin, or searches by the item's name. Continue at step 1.

**3a. The entry covers several items**
1. The Backoffice lists them all.

## Exception flows

**1b. Nothing matches**
1. The Backoffice says so and offers to clear the filters.

**4a. The item no longer exists**
1. The entry still shows its name, without a link. If it was merged, the link opens the surviving one.

## Postconditions
- **Success:** the Admin knows what happened. Nothing has changed, and entries can't be edited or deleted.
- **Failure:** nothing changes.

## Links
- **Rules:** R-BO-49 to R-BO-52
- **Stories:** US-BO-13
- [Backoffice spec](../README.md)
