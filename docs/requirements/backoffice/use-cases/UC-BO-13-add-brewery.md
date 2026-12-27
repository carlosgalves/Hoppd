# UC-BO-13: Add a brewery

- **Primary actor:** Admin
- **Goal:** Put a brewery in the Catalog.
- **Preconditions:** The Admin is signed in.
- **Trigger:** The Admin chooses to add a brewery, by itself or while adding or editing a beer.

## Main flow
1. The Backoffice asks for the brewery's details.
2. The Admin types the name.
3. The Backoffice shows possible duplicates.
4. The Admin sees that none is the same brewery, and fills in the remaining details.
5. The Admin saves.
6. The Backoffice checks the details.
7. The Backoffice adds the brewery as verified, without a submitter, and opens it.

## Alternative flows

**3a. One of them is the same brewery**
1. The Admin chooses it instead. Nothing is added.

**4a. The Admin leaves before saving**
1. The Backoffice asks them to confirm that the details will be lost.

**4b. The Admin wants help with the details or the image**
1. AI can fill in details from the web ([UC-AI-01](../../ai/use-cases/UC-AI-01-fill-in-from-web.md)) or draft a missing description ([UC-AI-03](../../ai/use-cases/UC-AI-03-draft-description.md)). An image can be cleaned up ([UC-AI-04](../../ai/use-cases/UC-AI-04-clean-up-image.md)). Continue at step 4.

**7a. The Admin came from a beer**
1. The Backoffice returns to the beer, with the new brewery chosen.

## Exception flows

**6a. A required detail is missing or a value isn't allowed**
1. The Backoffice points out each problem and keeps everything else. Continue at step 4.

**7b. The image can't be uploaded**
1. The Backoffice offers to try again or save without it.

## Postconditions
- **Success:** the brewery is verified, everyone can see it, and this is in the history. It stays even if the beer is never saved.
- **Failure:** nothing is added.

## Links
- **Rules:** R-BO-15, R-BO-29, R-CAT-10, R-CAT-11
- **Stories:** US-BO-08
- [Backoffice spec](../README.md)
