# UC-BO-09: Settle a reported review

- **Primary actor:** Admin
- **Goal:** Decide whether a reported review may stay visible.
- **Preconditions:** The Admin is signed in, and the review has an open report.
- **Trigger:** The Admin opens the review from the queue.

## Main flow
1. The Backoffice shows the beer, the review's text and tags, its author's username, and how many people gave each reason.
2. The Admin decides to hide the review.
3. The Backoffice asks for the reason, with the most reported one chosen already.
4. The Admin confirms the reason or changes it.
5. The Backoffice checks that the review hasn't changed since it was shown.
6. The Backoffice hides the text, settles every open report and notifies the author, with the reason.
7. The Backoffice opens the next review.

## Alternative flows

**2a. The review may stay**
1. The Admin dismisses the reports.
2. The Backoffice settles them all. The review stays visible and nobody is notified. Continue at step 7.

**7a. The Admin also wants to remove the author's account**
1. Continue with [UC-BO-21](UC-BO-21-remove-account.md), with the username filled in.

## Exception flows

**5a. The author edited the review in the meantime**
1. The Backoffice decides nothing and shows the current version. Continue at step 2.

**5b. The review is gone, or another Admin decided first**
1. The Backoffice says so. Continue at step 7.

## Postconditions
- **Success:** the review is hidden or stays visible, it has no open reports, and the decision is in the history, without the text or the author.
- **Failure:** the review is still visible and in the queue.

## Links
- **Rules:** R-BO-06, R-BO-10 to R-BO-12, R-BO-25, R-BO-26, R-BO-51, R-RAT-40 to R-RAT-45
- **Stories:** US-BO-07
- [Backoffice spec](../README.md)
