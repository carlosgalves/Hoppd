# UC-AI-03: Draft a missing description

- **Primary actor:** Admin
- **Goal:** Offer a description in both English and `pt-PT`.
- **Preconditions:** The Admin is signed in to the Backoffice and is adding, reviewing or editing a beer or brewery with a description in exactly one language.
- **Trigger:** The Admin asks AI to draft the other one.

## Main flow
1. Hoppd sends the existing description to the AI provider.
2. The provider returns a draft in the other language.
3. Hoppd shows the draft beside the existing description, marked as drafted from it.
4. The Admin reads it and accepts it.
5. Hoppd puts it in the form, where the Admin can change it.
6. The Admin saves.
7. Hoppd saves the form as it does without AI.

## Alternative flows

**4a. The Admin doesn't want the draft**
1. The Admin dismisses it. That language stays empty, and they can ask again or write it by hand.

**4b. The Admin changes the existing description after the draft was made**
1. Hoppd says that the draft is from the earlier text, and offers to draft it again.

**6a. The Admin saves without accepting the draft**
1. Hoppd saves the rest and discards the draft.

## Exception flows

**1a. The free allowance has run out**
1. Hoppd says so, with the date it renews if known. The use case ends and the Admin continues by hand.

**2a. The provider fails or doesn't answer in time**
1. Hoppd says so and offers to try again. Everything entered is kept.

**2b. The draft is longer than the Catalog allows**
1. Hoppd asks the provider once for a shorter one. If that is also too long, Hoppd says that it couldn't draft one.

## Postconditions
- **Success:** the beer or brewery has a description in both languages.
- **Failure:** the existing description is unchanged, and the other language is still empty.

## Links
- **Rules:** R-AI-01 to R-AI-08, R-AI-14 to R-AI-19, R-AI-28, R-AI-29, R-CAT-08
- **Stories:** US-AI-03, US-AI-05
- [AI spec](../README.md)
