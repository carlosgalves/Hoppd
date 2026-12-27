# UC-BO-05: Review a submitted brewery

- **Primary actor:** Admin
- **Goal:** Decide whether a submitted brewery belongs in the Catalog.
- **Preconditions:** The Admin is signed in, and the brewery is pending.
- **Trigger:** The Admin opens the brewery from the queue, a search or a beer that uses it.

## Main flow
1. The Backoffice shows the brewery's details and image, its submitter's username, the beers that use it, and possible duplicates.
2. The Admin checks the details and verifies the brewery.
3. The Backoffice checks that the brewery hasn't changed since it was shown.
4. The Backoffice verifies it and notifies the submitter. Its pending beers stay in the queue.
5. The Backoffice opens the next entry in the queue.

## Alternative flows

**2a. Something needs correcting**
1. The Admin changes the details and saves them ([UC-BO-14](UC-BO-14-edit-beer-or-brewery.md)). The brewery stays pending. Continue at step 2.

**2b. It is a duplicate**
1. The Admin merges it into the existing brewery ([UC-BO-15](UC-BO-15-merge-duplicates.md)). Continue at step 5.

**2c. The brewery doesn't belong in the Catalog**
1. The Admin rejects it, with a reason if they want.
2. If pending beers use it, the Backoffice lists them and offers to reject them too.
3. The Admin chooses and confirms.
4. The Backoffice rejects the brewery, and the beers if chosen, and notifies each submitter. Beers that stay pending are marked in the queue. Continue at step 5.

**2d. Everything this User submitted is unwanted**
1. Continue with [UC-BO-06](UC-BO-06-reject-all-from-user.md).

**2e. The Admin wants help with the details or the image**
1. AI can fill in details from the web ([UC-AI-01](../../ai/use-cases/UC-AI-01-fill-in-from-web.md)) or draft a missing description ([UC-AI-03](../../ai/use-cases/UC-AI-03-draft-description.md)). An image can be cleaned up ([UC-AI-04](../../ai/use-cases/UC-AI-04-clean-up-image.md)). Continue at step 2.

**1a. The brewery was rejected before**
1. The Admin found it in a search ([UC-BO-11](UC-BO-11-find-beer-or-brewery.md)) or from a beer. The Backoffice also shows the reason. The Admin can correct and verify it, but not reject it again. Verifying clears the reason.

**5a. The Admin came from a beer**
1. The Backoffice returns to that beer instead.

## Exception flows

**3a. The brewery changed in the meantime**
1. The Backoffice decides nothing and marks what changed. Continue at step 1.

**3b. The submitter withdrew the brewery, their account is gone, or another Admin decided first**
1. The Backoffice says what happened. Continue at step 5.

## Postconditions
- **Success:** the brewery is verified, rejected or merged, its submitter is notified, and the decision is in the history.
- **Failure:** the brewery is still pending and in the queue.

## Links
- **Rules:** R-BO-10 to R-BO-17, R-CAT-12, R-CAT-13, R-CAT-17, R-CAT-19, R-CAT-20
- **Stories:** US-BO-03
- [Backoffice spec](../README.md)
