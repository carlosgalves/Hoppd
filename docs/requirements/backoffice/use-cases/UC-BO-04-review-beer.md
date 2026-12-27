# UC-BO-04: Review a submitted beer

- **Primary actor:** Admin
- **Goal:** Decide whether a submitted beer belongs in the Catalog.
- **Preconditions:** The Admin is signed in, and the beer is pending.
- **Trigger:** The Admin opens the beer from the queue or from a search.

## Main flow
1. The Backoffice shows the beer's details, image and barcodes, the status of its breweries, its submitter's username, and possible duplicates.
2. The Admin checks the details and verifies the beer.
3. The Backoffice checks that the beer hasn't changed since it was shown and can be verified.
4. The Backoffice verifies the beer, approves its barcodes and notifies the submitter.
5. The Backoffice opens the next entry in the queue.

## Alternative flows

**2a. Something needs correcting**
1. The Admin changes the details and saves them ([UC-BO-14](UC-BO-14-edit-beer-or-brewery.md)). The beer stays pending. Continue at step 2.

**2b. Its main or a collaborating brewery is pending**
1. The Backoffice shows those breweries' details and offers to verify them together with the beer.
2. The Admin checks them and confirms.
3. The Backoffice verifies all of them, or none if something fails, and notifies each submitter. Continue at step 5.

**2c. It is a duplicate**
1. The Admin merges it into the existing beer ([UC-BO-15](UC-BO-15-merge-duplicates.md)). Continue at step 5.

**2d. The beer doesn't belong in the Catalog**
1. The Admin rejects it, with a reason if they want.
2. The Backoffice rejects the beer, deletes its pending barcode links and notifies the submitter, with the reason. Continue at step 5.

**2e. Everything this User submitted is unwanted**
1. Continue with [UC-BO-06](UC-BO-06-reject-all-from-user.md).

**2f. The Admin wants to decide later**
1. The Admin leaves. The beer keeps its place in the queue.

**2i. The Admin wants help with the details or the image**
1. AI can fill in details from the web ([UC-AI-01](../../ai/use-cases/UC-AI-01-fill-in-from-web.md)), read the label ([UC-AI-02](../../ai/use-cases/UC-AI-02-read-label.md)) or draft a missing description ([UC-AI-03](../../ai/use-cases/UC-AI-03-draft-description.md)). An image can be cleaned up ([UC-AI-04](../../ai/use-cases/UC-AI-04-clean-up-image.md)). Continue at step 2.

**1a. The beer was rejected before**
1. The Admin found it in a search ([UC-BO-11](UC-BO-11-find-beer-or-brewery.md)). The Backoffice also shows the reason. The Admin can correct and verify it, but not reject it again. Verifying clears the reason.

**5a. The queue is empty**
1. The Backoffice says so and returns to the overview.

## Exception flows

**2g. A brewery was rejected**
1. The Backoffice doesn't offer to verify the beer, and says why. The Admin can choose another brewery, verify that one first ([UC-BO-05](UC-BO-05-review-brewery.md)) or reject the beer.

**2h. A barcode already leads to another beer**
1. The Backoffice shows that beer. Before verifying, the Admin merges the two beers, moves the barcode to this one or takes it off. Continue at step 2.

**3a. The beer changed in the meantime**
1. The Backoffice decides nothing and marks what changed. Continue at step 1.

**3b. The submitter withdrew the beer, their account is gone, or another Admin decided first**
1. The Backoffice says what happened. Continue at step 5.

## Postconditions
- **Success:** the beer is verified, rejected or merged, its submitter is notified, and the decision is in the history.
- **Failure:** the beer is still pending and in the queue.

## User flow

```mermaid
flowchart TD
    Open[Open a pending beer] --> Dup{Already in the Catalog?}
    Dup -->|Yes| Merge[Merge into the existing beer]
    Dup -->|No| Belongs{Belongs in the Catalog?}
    Belongs -->|No| Reject[Reject, with an optional reason]
    Belongs -->|Yes| Right{Details right?}
    Right -->|No| Fix[Correct them]
    Fix --> Right
    Right -->|Yes| Brewery{Breweries verified?}
    Brewery -->|Yes| Verify[Verify the beer]
    Brewery -->|Pending| Both[Verify all in one step]
    Brewery -->|Rejected| Change[Choose another, or verify it first]
    Change --> Brewery
    Merge --> Next[Next entry]
    Reject --> Next
    Verify --> Next
    Both --> Next
```

## Links
- **Rules:** R-BO-10 to R-BO-17, R-BO-22, R-CAT-12, R-CAT-13, R-CAT-19, R-CAT-20, R-CAT-30
- **Stories:** US-BO-03
- [Backoffice spec](../README.md)
