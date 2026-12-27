# UC-BO-20: Merge tags

- **Primary actor:** Admin
- **Goal:** Replace a tag by another that means the same.
- **Preconditions:** The Admin is signed in, and both are approved tags of the same kind.
- **Trigger:** The Admin opens a tag and chooses to merge it.

## Main flow
1. The Backoffice asks which tag should take its place, listing only those of the same kind.
2. The Admin chooses one.
3. The Backoffice shows which tag goes and which stays, and that it can't be undone.
4. The Admin confirms.
5. The Backoffice puts the staying tag wherever the other was, without duplicates, and deletes the other.
6. The Backoffice opens the staying tag.

## Alternative flows

**3a. The other tag should stay**
1. The Admin swaps them. Continue at step 3.

**4a. The Admin cancels**
1. Nothing changes.

## Exception flows

**5a. One of them changed or was deleted in the meantime**
1. The Backoffice merges nothing and says what happened. Continue at step 1, or end if the first tag is gone.

**5b. Something fails**
1. The Backoffice changes nothing, says so and offers to try again.

## Postconditions
- **Success:** only one tag is left, and the merge is in the history. Nobody is notified.
- **Failure:** both tags are as they were.

## Links
- **Rules:** R-BO-45, R-BO-53
- **Stories:** US-BO-11
- [Backoffice spec](../README.md)
