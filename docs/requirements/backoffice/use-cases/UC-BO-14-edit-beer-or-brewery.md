# UC-BO-14: Edit a beer or brewery

- **Primary actor:** Admin
- **Goal:** Correct or complete a beer or brewery.
- **Preconditions:** The Admin is signed in and has it open. It can have any status.
- **Trigger:** The Admin chooses to edit it.

## Main flow
1. The Backoffice shows the current details.
2. The Admin changes them, including the image, descriptions and barcodes.
3. The Admin saves.
4. The Backoffice checks the details, and that nobody else changed them in the meantime.
5. The Backoffice saves the changes and shows the result. The status stays the same, and the submitter isn't notified.

## Alternative flows

**2a. The beer needs a brewery that isn't in the Catalog**
1. Continue with [UC-BO-13](UC-BO-13-add-brewery.md), then return to step 2.

**2b. The Admin changes the family of a beer that has a style**
1. The Backoffice clears the style if the new family isn't its main one. Choosing a style sets its main family.

**2c. The Admin wants help with the details or the image**
1. AI can fill in details from the web ([UC-AI-01](../../ai/use-cases/UC-AI-01-fill-in-from-web.md)), read a beer's label ([UC-AI-02](../../ai/use-cases/UC-AI-02-read-label.md)) or draft a missing description ([UC-AI-03](../../ai/use-cases/UC-AI-03-draft-description.md)). An image can be cleaned up ([UC-AI-04](../../ai/use-cases/UC-AI-04-clean-up-image.md)). Continue at step 2.

**3a. The Admin cancels**
1. The Backoffice discards the changes.

## Exception flows

**4a. A required detail is missing or a value isn't allowed**
1. The Backoffice points out each problem. Continue at step 2.

**4b. Another Admin or the submitter changed it in the meantime**
1. The Backoffice saves nothing and shows both versions, with the differences marked.
2. The Admin chooses what to keep for each difference. Continue at step 3.

**4c. It was merged, withdrawn or deleted in the meantime**
1. The Backoffice saves nothing and says what happened.

**4d. A barcode already leads to another beer**
1. The Backoffice shows that beer. The Admin takes the barcode off, or moves it to this beer. Continue at step 3.

**5a. The image can't be uploaded**
1. The Backoffice offers to try again or save the other changes without it.

## Postconditions
- **Success:** the new details show everywhere, and the history has each change, before and after.
- **Failure:** the beer or brewery is unchanged by the Admin.

## Links
- **Rules:** R-BO-13, R-BO-30, R-BO-53, R-CAT-02, R-CAT-09, R-CAT-10, R-CAT-13, R-CAT-18, R-CAT-27
- **Stories:** US-BO-03, US-BO-08
- [Backoffice spec](../README.md)
