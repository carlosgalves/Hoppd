# UC-BO-15: Merge duplicates

- **Primary actor:** Admin
- **Goal:** Turn two entries for the same beer or brewery into one.
- **Preconditions:** The Admin is signed in and has one of them open. It is pending or verified.
- **Trigger:** The Admin chooses to merge it, or picks a possible duplicate.

## Main flow
1. The Backoffice asks for the other one, showing possible duplicates first.
2. The Admin chooses it.
3. The Backoffice shows both side by side, and which one will survive.
4. The Admin checks that they are the same, and confirms that this can't be undone.
5. The Backoffice checks that neither changed since they were shown.
6. The Backoffice moves everything to the surviving one, adds the other's names to its aliases, deletes the other and notifies the duplicate's submitter, if it has one.
7. The Backoffice opens the surviving one, which the Admin can then edit ([UC-BO-14](UC-BO-14-edit-beer-or-brewery.md)).

## Alternative flows

**3a. The other one should survive**
1. If both are verified, the Admin swaps them. Continue at step 3. A pending one can't survive.

**4a. They aren't the same**
1. The Admin cancels. Nothing changes.

**6a. They are breweries**
1. The Backoffice moves the duplicate's beers, brewed or in collaboration. If a beer would have the same brewery twice, it is kept once, as the main one if it was that. Pending beers stay pending. Continue at step 7.

## Exception flows

**2a. Neither is verified**
1. The Backoffice says that the surviving one must be verified first. The use case ends.

**5a. One of them changed in the meantime**
1. The Backoffice merges nothing and marks what changed. Continue at step 3.

**5b. One of them is gone**
1. The Backoffice says so. The use case ends.

**6b. Something fails**
1. The Backoffice moves and deletes nothing, says so and offers to try again.

## Postconditions
- **Success:** one entry is left, with everything that referred to either. Old links open it, and the merge is in the history.
- **Failure:** both are as they were.

## Links
- **Rules:** R-BO-15, R-BO-31 to R-BO-34, R-CAT-20, R-CAT-26, R-RAT-15, R-COL-12, R-SHF-13
- **Stories:** US-BO-09
- [Backoffice spec](../README.md)
