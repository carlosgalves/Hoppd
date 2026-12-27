# UC-CAT-08: Edit a pending submission

- **Primary actor:** User (the submitter)
- **Goal:** Correct a beer or brewery before an Admin reviews it.
- **Preconditions:** The User is signed in and has a pending beer or brewery.
- **Trigger:** The User chooses to edit it in My submissions ([UC-CAT-09](UC-CAT-09-view-my-submissions.md)).

## Main flow
1. Hoppd shows the current details.
2. The User changes them.
3. The User saves.
4. Hoppd checks the details and that the submission is still pending.
5. Hoppd saves the changes and shows the updated beer or brewery.

## Alternative flows

**2a. The User needs a brewery that isn't in the Catalog**
1. Continue with [UC-CAT-07](UC-CAT-07-submit-brewery.md), then return to step 2.

**3a. The User cancels**
1. Hoppd discards the changes.

## Exception flows

**4a. A required detail is missing or a value isn't allowed**
1. Hoppd points out each problem. Continue at step 2.

**4b. An Admin has verified, rejected or merged it in the meantime**
1. Hoppd saves nothing, says what happened and shows the current version.

**4c. An Admin has corrected it in the meantime, and it is still pending**
1. Hoppd saves nothing, shows the Admin's version and lets the User make their changes again. Continue at step 2.

## Postconditions
- **Success:** the new details are saved, and the submission is still pending.
- **Failure:** the submission is unchanged by the User.

## Links
- **Rules:** R-CAT-02, R-CAT-09, R-CAT-17, R-CAT-18
- **Stories:** US-CAT-07
- [Catalog spec](../README.md)
