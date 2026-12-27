# UC-AI-04: Clean up an image

- **Primary actor:** Admin
- **Goal:** Give a beer or brewery a well-cropped image without a distracting background.
- **Preconditions:** The Admin is signed in to the Backoffice and is adding, reviewing or editing a beer or brewery that has an image.
- **Trigger:** The Admin asks to clean up the image.

## Main flow
1. Hoppd finds the subject, crops around it and removes the background, while the Admin can keep working.
2. Hoppd shows the original and the result side by side.
3. The Admin compares them and uses the result.
4. The Admin saves.
5. Hoppd keeps the result as the image and deletes the original.

## Alternative flows

**3a. The crop isn't right**
1. The Admin adjusts it, and Hoppd updates the result. Continue at step 3.

**3b. Background removal cut away too much, or isn't wanted**
1. The Admin turns it off, and Hoppd shows the crop with its background. Continue at step 3.

**3c. The original is better**
1. The Admin uses the original and saves. Hoppd keeps it and deletes the result.

**3d. The Admin saves or verifies without choosing**
1. Hoppd keeps the original and deletes the result.

**4a. The Admin leaves without saving**
1. The image stays as it was before, and the result is deleted. An image the Admin had just added isn't kept.

## Exception flows

**1b. No clear subject is found**
1. Hoppd says so and shows the original. The Admin uses it or crops it by hand.

**1c. Clean-up fails, takes too long or has reached a limit**
1. Hoppd says so, keeps the original and offers to try again or crop by hand. The Admin can save without it.

**5a. The result can't be uploaded**
1. Hoppd keeps the original in use, says so and offers to try again.

## Postconditions
- **Success:** the beer or brewery has the image the Admin chose, and the other version is gone.
- **Failure:** the original is still the image.

## Links
- **Rules:** R-AI-01, R-AI-02, R-AI-05, R-AI-18, R-AI-20 to R-AI-29, R-CAT-10
- **Stories:** US-AI-04, US-AI-05
- [AI spec](../README.md)
