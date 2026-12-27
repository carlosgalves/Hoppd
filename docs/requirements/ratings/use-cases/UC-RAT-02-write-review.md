# UC-RAT-02: Write a review

- **Primary actor:** User
- **Goal:** Explain a rating in words, optionally with tags.
- **Preconditions:** The User is adding or editing one of their ratings.
- **Trigger:** The User chooses to add or change the rating's review.

## Main flow
1. Hoppd asks for text and offers tags, with anything already in the review filled in.
2. The User writes the text and, if they want to, picks tags.
3. The User saves the rating.
4. Hoppd checks that there is text.
5. Hoppd saves the review with the rating and shows it.

## Alternative flows

**2a. The tag the User wants doesn't exist**
1. Continue with [UC-RAT-07](UC-RAT-07-suggest-tag.md), then return to step 2.

**2b. The text reaches 1,000 characters, or the review has 10 tags**
1. Hoppd accepts no more and shows the limit.

**2c. The User removes the review**
1. When the User saves, Hoppd removes its text and tags, and keeps the rating.

**5a. The review is hidden**
1. Hoppd saves the changes and tells the User that it stays hidden until an Admin restores it.

## Exception flows

**4a. There is a tag, but no text**
1. Hoppd saves nothing, and asks the User to write some text or remove the review. Continue at step 2.

**5b. A chosen tag was merged or rejected in the meantime**
1. Hoppd uses the tag it was merged into, or leaves out the rejected one, and says so.

## Postconditions
- **Success:** the review is saved with the rating, and is visible to the people the User's visibility allows, unless it is hidden or the beer isn't verified.
- **Failure:** the previous review, if any, is unchanged.

## Links
- **Rules:** R-RAT-14, R-RAT-20, R-RAT-21, R-RAT-23, R-RAT-25, R-RAT-28, R-RAT-31, R-RAT-43
- **Stories:** US-RAT-03
- [Ratings spec](../README.md)
