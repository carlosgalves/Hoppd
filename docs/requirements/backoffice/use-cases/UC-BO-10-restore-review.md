# UC-BO-10: Restore a hidden review

- **Primary actor:** Admin
- **Goal:** Make a hidden review visible again.
- **Preconditions:** The Admin is signed in, and at least one review is hidden.
- **Trigger:** The Admin opens the hidden reviews.

## Main flow
1. The Backoffice lists the hidden reviews. Those that changed since they were hidden are marked and come first.
2. The Admin opens one.
3. The Backoffice shows its current text, the beer, its author's username, and when and why it was hidden.
4. The Admin restores it.
5. The Backoffice checks that the review hasn't changed since it was shown.
6. The Backoffice makes it visible again, as the author's visibility allows, and notifies the author.

## Alternative flows

**4a. The review should stay hidden**
1. The Admin goes back to the list. Nothing changes, and nobody is notified.

## Exception flows

**5a. The author edited the review in the meantime**
1. The Backoffice doesn't restore it and shows the current version. Continue at step 4.

**5b. The review is gone, or another Admin restored it**
1. The Backoffice says so and updates the list. Continue at step 1.

## Postconditions
- **Success:** the review is visible again, and this is in the history.
- **Failure:** the review is still hidden.

## Links
- **Rules:** R-BO-12, R-BO-27, R-RAT-42 to R-RAT-45
- **Stories:** US-BO-07
- [Backoffice spec](../README.md)
