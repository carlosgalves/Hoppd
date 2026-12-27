# UC-BO-06: Reject all of a User's submissions

- **Primary actor:** Admin
- **Goal:** Clear unwanted submissions by one User in one step.
- **Preconditions:** The Admin is signed in and is looking at a pending beer or brewery.
- **Trigger:** The Admin chooses to reject everything its submitter has pending.

## Main flow
1. The Backoffice lists the User's pending beers and breweries.
2. The Admin checks the list, gives a reason if they want, and confirms.
3. The Backoffice rejects all of them, deletes the barcode links submitted with them and notifies the User of each.
4. The Backoffice says how many were rejected and returns to the queue.

## Alternative flows

**2a. Some of them are fine**
1. The Admin cancels and reviews them one by one ([UC-BO-04](UC-BO-04-review-beer.md), [UC-BO-05](UC-BO-05-review-brewery.md)). Nothing is rejected.

**4a. The Admin also wants to remove the account**
1. Continue with [UC-BO-21](UC-BO-21-remove-account.md), with the username filled in.

## Exception flows

**3a. The User added, changed or withdrew a submission in the meantime**
1. The Backoffice rejects nothing and shows the new list. Continue at step 2.

**3b. Something fails**
1. The Backoffice rejects nothing, says so and offers to try again.

## Postconditions
- **Success:** the listed submissions are rejected. The User's verified beers and breweries, suggested tags and other barcode links are unchanged. The history has one entry, without the username.
- **Failure:** everything is still pending.

## Links
- **Rules:** R-BO-12, R-BO-17, R-BO-18, R-BO-52, R-CAT-20, R-CAT-30
- **Stories:** US-BO-04
- [Backoffice spec](../README.md)
