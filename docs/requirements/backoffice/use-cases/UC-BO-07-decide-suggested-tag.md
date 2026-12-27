# UC-BO-07: Decide on a suggested tag

- **Primary actor:** Admin
- **Goal:** Add a useful review tag, or keep a poor one out.
- **Preconditions:** The Admin is signed in, and a suggested tag is waiting.
- **Trigger:** The Admin opens it from the queue.

## Main flow
1. The Backoffice shows the suggested name, who suggested it and when, and existing tags with similar names.
2. The Admin adds a `pt-PT` name if they want, and approves the tag.
3. The Backoffice checks that the name is free.
4. The Backoffice adds the tag for everyone and notifies every suggester.
5. The Backoffice opens the next suggestion.

## Alternative flows

**2a. The name needs correcting**
1. The Admin changes it and approves the tag. The corrected name shows on the suggesters' reviews. Continue at step 3.

**2b. An existing tag means the same**
1. The Admin merges the suggestion into an approved review tag.
2. The Backoffice puts that tag on the suggesters' reviews, without duplicates, and notifies them. Continue at step 5.

**2c. The tag isn't useful**
1. The Admin rejects it.
2. The Backoffice takes it off the suggesters' reviews and notifies them. Continue at step 5.

## Exception flows

**3a. The name is already taken**
1. The Backoffice shows the tag that has it. If it is a review tag, the Backoffice offers to merge into it. Continue at step 2.

**4a. The suggestion is gone or was decided in the meantime**
1. The Backoffice says so and changes nothing. Continue at step 5.

## Postconditions
- **Success:** the suggestion is approved, merged or rejected for everyone who made it, and the decision is in the history.
- **Failure:** the suggestion is still waiting.

## Links
- **Rules:** R-BO-10 to R-BO-12, R-BO-23, R-BO-24, R-CAT-04, R-RAT-30 to R-RAT-33
- **Stories:** US-BO-05
- [Backoffice spec](../README.md)
