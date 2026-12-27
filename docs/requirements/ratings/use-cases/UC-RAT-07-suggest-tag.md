# UC-RAT-07: Suggest a review tag

- **Primary actor:** User
- **Goal:** Use a tag that Hoppd doesn't have yet.
- **Preconditions:** The User is writing or changing a review ([UC-RAT-02](UC-RAT-02-write-review.md)).
- **Trigger:** The User types a tag that isn't in the list.

## Main flow
1. The User types the tag's name.
2. Hoppd shows existing review tags that match what they typed.
3. The User sees that none fits and suggests the new tag.
4. Hoppd checks the name.
5. Hoppd adds the tag to the review and tells the User that only they can see it until an Admin approves it.
6. When the User saves the review, Hoppd sends the suggestion to the Backoffice.

## Alternative flows

**2a. One of the existing tags fits**
1. The User picks it, and Hoppd adds it to the review. The use case ends.

**3a. The User has already suggested this tag, and it is still waiting**
1. Hoppd adds that tag to the review and sends no new suggestion.

**6a. The User leaves without saving the review**
1. Hoppd suggests nothing.

## Exception flows

**3b. The User already has 10 suggested tags waiting**
1. Hoppd explains the limit. The User can still pick approved tags.

**4a. A review tag with that name exists**
1. Hoppd offers that one instead. Continue at step 2.

**4b. A property tag with that name exists**
1. Hoppd explains that the name already describes beers themselves and can't be a review tag. Continue at step 1.

## Postconditions
- **Success:** the tag is on the review, visible only to the User, and is in the Backoffice queue.
- **Failure:** nothing is suggested.

An Admin's decision, and its effect on the review, follow R-RAT-31 to R-RAT-33.

## Links
- **Rules:** R-RAT-28 to R-RAT-34, R-CAT-04
- **Stories:** US-RAT-06
- [Ratings spec](../README.md)
