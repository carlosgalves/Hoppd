# UC-AI-02: Read a beer's label

- **Primary actor:** Admin
- **Goal:** Fill in a beer from what is printed on it.
- **Preconditions:** The Admin is signed in to the Backoffice and is adding, reviewing or editing a beer.
- **Trigger:** The Admin asks AI to read a label.

## Main flow
1. Hoppd offers the beer's original image, if it has one, or to add a photo just for reading.
2. The Admin chooses the photo.
3. Hoppd removes hidden data, such as location, and sends the photo to the AI provider.
4. The provider returns what it could read.
5. Hoppd leaves out values that the Catalog doesn't allow.
6. Hoppd shows each suggestion beside its detail, marked "from the label", with the photo in view, and lists the details that weren't found.
7. The Admin compares each suggestion with the photo, and accepts or dismisses it.
8. Hoppd puts the accepted values in the form.
9. The Admin saves.
10. Hoppd saves the form as it does without AI, and discards the suggestions that are left.

## Alternative flows

**6a. A detail already has a value or a suggestion from the web**
1. Hoppd keeps the value and shows every suggestion with where it came from.

**6b. The brewery isn't in the Catalog**
1. Hoppd shows its name and offers to add it. The Admin adds it, chooses another or dismisses it.

**6c. The Admin wants to read another side of the beer**
1. The Admin chooses another photo. Hoppd continues at step 3 and adds what it finds to the suggestions.

**7a. Some details aren't on the label**
1. The Admin accepts the name and asks AI to fill in the rest from the web ([UC-AI-01](UC-AI-01-fill-in-from-web.md)).

**9a. The Admin leaves without saving**
1. Hoppd asks them to confirm that what they entered will be lost, and then discards it with the suggestions and any photo added just for reading.

## Exception flows

**2a. The file isn't an image Hoppd accepts**
1. Hoppd says so. Continue at step 1.

**3a. The free allowance has run out**
1. Hoppd says so, with the date it renews if known. The use case ends and the Admin continues by hand.

**4a. The provider fails or doesn't answer in time**
1. Hoppd says so and offers to try again. Everything entered is kept.

**5a. No label could be read**
1. Hoppd says so and suggests nothing. The Admin chooses another photo or continues by hand.

## Postconditions
- **Success:** the accepted values are saved as ordinary details. A photo added just for reading isn't kept.
- **Failure:** nothing is saved by AI, and what the Admin entered is still in the form.

## Links
- **Rules:** R-AI-01 to R-AI-12, R-AI-16 to R-AI-19, R-AI-28, R-AI-29
- **Stories:** US-AI-02, US-AI-05
- [AI spec](../README.md)
