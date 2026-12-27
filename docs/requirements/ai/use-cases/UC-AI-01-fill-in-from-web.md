# UC-AI-01: Fill in details from the web

- **Primary actor:** Admin
- **Goal:** Complete a beer or brewery without searching for each detail.
- **Preconditions:** The Admin is signed in to the Backoffice and is adding, reviewing or editing a beer or brewery that has a name.
- **Trigger:** The Admin asks AI to fill in the details.

## Main flow
1. Hoppd sends the name to the AI provider. For a beer, it adds the brewery's name if there is one.
2. The provider searches the web and returns values with their pages.
3. Hoppd leaves out values that have no source or that the Catalog doesn't allow.
4. Hoppd shows each suggestion beside its detail, with links to its pages, and lists the details that weren't found. It also links to pages that may have a good image.
5. The Admin checks each suggestion, opening its page if needed, and accepts or dismisses it.
6. Hoppd puts the accepted values in the form.
7. The Admin saves.
8. Hoppd saves the form as it does without AI, and discards the suggestions that are left.

## Alternative flows

**2a. Several beers or breweries match the name**
1. Hoppd shows them with what tells them apart, such as brewery or country.
2. The Admin chooses one, and Hoppd looks up its details. Continue at step 3. If none is right, the use case ends and the Admin continues by hand.

**4a. A detail already has a value**
1. Hoppd keeps it and shows the suggestion beside it. If both are the same, Hoppd shows only the source.

**4b. Sources disagree**
1. Hoppd shows each value with its page. The Admin accepts one or none.

**4c. The brewery isn't in the Catalog**
1. Hoppd shows its name and offers to add it. The Admin adds it, chooses another or dismisses it.

**5a. A suggestion is almost right**
1. The Admin accepts it and changes the value in the form.

**5b. A suggested style doesn't belong to the family in the form**
1. Hoppd shows it together with its family, and the Admin accepts both or neither.

**5c. The Admin wants an image from one of the linked pages**
1. The Admin opens the page, checks that they may use the image, and uploads it by hand. They can also clean it up ([UC-AI-04](UC-AI-04-clean-up-image.md)). Continue at step 5.

**7a. The Admin leaves without saving**
1. Hoppd asks them to confirm that what they entered will be lost, and then discards it with the suggestions.

## Exception flows

**1a. The free allowance has run out**
1. Hoppd says so, with the date it renews if known. The use case ends and the Admin continues by hand.

**2b. The provider fails or doesn't answer in time**
1. Hoppd says so and offers to try again. Everything entered is kept.

**3a. Nothing usable was found**
1. Hoppd says so and suggests nothing. The Admin continues by hand.

## Postconditions
- **Success:** the accepted values are saved as ordinary details. The beer's or brewery's status changed only if the Admin changed it.
- **Failure:** nothing is saved by AI, and what the Admin entered is still in the form.

## User flow

```mermaid
flowchart TD
    Ask[Ask AI to fill in] --> Free{Allowance left?}
    Free -->|No| Hand[Continue by hand]
    Free -->|Yes| Match{How many match?}
    Match -->|None| Hand
    Match -->|Several| Choose[Choose the right one]
    Match -->|One| Show[Suggestions with their sources]
    Choose -->|None is right| Hand
    Choose --> Show
    Show --> Check[Accept, change or dismiss each]
    Check --> Save[Admin saves]
    Hand --> Save
```

## Links
- **Rules:** R-AI-01 to R-AI-14, R-AI-16 to R-AI-19, R-AI-28 to R-AI-30, R-CAT-02
- **Stories:** US-AI-01, US-AI-05
- [AI spec](../README.md)
