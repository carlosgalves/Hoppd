# UC-SOC-14: Share a beer

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Send a beer to someone outside Hoppd, for example by WhatsApp or email.
- **Preconditions:** The visitor has opened a verified beer ([UC-CAT-03](../../catalog/use-cases/UC-CAT-03-view-beer.md)).
- **Trigger:** The visitor chooses to share it from the beer's menu.

## Main flow
1. Hoppd makes the share card, with the beer's current overall rating, and shows it with the beer's link.
2. The visitor chooses to share it.
3. Hoppd offers the apps that the device can share to.
4. The visitor chooses an app.
5. Hoppd hands the card and the link to that app, where the visitor chooses who gets them.

## Alternative flows

**1a. The beer has no image or no ratings, or another optional detail is missing**
1. Hoppd makes the card without it. Continue at step 2.

**2a. The visitor copies the link**
1. Hoppd copies it and confirms. The use case ends.

**2b. The visitor saves the card**
1. Hoppd saves it to the device as an image. The use case ends.

**4a. The visitor closes the choice of apps**
1. Nothing is shared.

## Exception flows

**1b. The card can't be made**
1. Hoppd says so and offers to share only the link, or to try again.

**1c. The beer no longer exists**
1. Hoppd says that the beer isn't available. The use case ends.

**3a. The device or browser can't share to other apps**
1. Hoppd offers to copy the link or save the card instead.

**5a. The chosen app accepts only text**
1. Hoppd hands over the link without the card.

## Postconditions
- **Success:** the chosen app has the share card and the link. Hoppd keeps no record of it and notifies nobody.
- **Failure:** nothing is shared.

## Links
- **Rules:** R-SOC-31 to R-SOC-34, R-CAT-05, R-CAT-14, R-CAT-26, R-RAT-04
- **Stories:** US-SOC-10
- [Social spec](../README.md)
