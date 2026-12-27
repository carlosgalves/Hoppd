# UC-BO-12: Add a beer

- **Primary actor:** Admin
- **Goal:** Put a beer in the Catalog.
- **Preconditions:** The Admin is signed in.
- **Trigger:** The Admin chooses to add a beer.

## Main flow
1. The Backoffice asks for the beer's details.
2. The Admin types the name and chooses the brewery.
3. The Backoffice shows possible duplicates.
4. The Admin sees that none is the same beer, and fills in the remaining details.
5. The Admin saves.
6. The Backoffice checks the details.
7. The Backoffice adds the beer as verified, without a submitter, and opens it.

## Alternative flows

**2a. The brewery, or a collaborating one, isn't in the Catalog**
1. Continue with [UC-BO-13](UC-BO-13-add-brewery.md), then return to step 2 with everything kept.

**2b. The brewery is pending**
1. The Backoffice offers to review it first ([UC-BO-05](UC-BO-05-review-brewery.md)), then returns to step 2 with everything kept.

**3a. One of them is the same beer**
1. The Admin opens it instead. Nothing is added.

**4a. The Admin leaves before saving**
1. The Backoffice asks them to confirm that the details will be lost.

**4b. The Admin wants help with the details or the image**
1. AI can fill in details from the web ([UC-AI-01](../../ai/use-cases/UC-AI-01-fill-in-from-web.md)), read the label ([UC-AI-02](../../ai/use-cases/UC-AI-02-read-label.md)) or draft a missing description ([UC-AI-03](../../ai/use-cases/UC-AI-03-draft-description.md)). An image can be cleaned up ([UC-AI-04](../../ai/use-cases/UC-AI-04-clean-up-image.md)). Continue at step 4.

## Exception flows

**6a. A required detail is missing or a value isn't allowed**
1. The Backoffice points out each problem and keeps everything else. Continue at step 4.

**6b. A barcode already leads to another beer**
1. The Backoffice shows that beer. The Admin takes the barcode off, or moves it to the new beer. Continue at step 5.

**7a. The image can't be uploaded**
1. The Backoffice offers to try again or save without it.

## Postconditions
- **Success:** the beer is verified, everyone can see it, and this is in the history.
- **Failure:** nothing is added.

## Links
- **Rules:** R-BO-15, R-BO-29, R-CAT-02, R-CAT-04, R-CAT-09 to R-CAT-11, R-CAT-13, R-CAT-27, R-CAT-28
- **Stories:** US-BO-08
- [Backoffice spec](../README.md)
