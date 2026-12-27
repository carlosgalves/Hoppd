# UC-SHF-06: Add beer to a Shelf

- **Primary actor:** User (the owner, or a member with permission to add beer)
- **Goal:** Record beer that is now on the Shelf.
- **Preconditions:** The User is signed in and may add beer to the Shelf.
- **Trigger:** The User chooses to add beer, from the Shelf or from a beer's page.

## Main flow
1. Hoppd lets the User find a beer ([UC-CAT-01](../../catalog/use-cases/UC-CAT-01-find-beers.md)) or scan it ([UC-CAT-05](../../catalog/use-cases/UC-CAT-05-scan-barcode.md)).
2. The User chooses the beer.
3. Hoppd asks for the units, the price, who bought it and notes, with 1 unit and the User as the buyer already chosen.
4. The User enters the units, and the rest if they want to. The price can be per unit or for all of them.
5. Hoppd shows the other price: the total, or the price per unit.
6. The User saves.
7. Hoppd checks the purchase.
8. Hoppd adds it to the Shelf with today as the date added, and confirms.
9. If someone else bought it, Hoppd notifies them.

## Alternative flows

**1a. The User started from a beer's page**
1. Hoppd asks which Shelf, and shows only those where they may add beer. Continue at step 3.

**1b. The beer isn't in the Catalog**
1. The User submits it ([UC-CAT-06](../../catalog/use-cases/UC-CAT-06-submit-beer.md)) and continues at step 3 with the pending beer.

**3a. It is the User's personal Shelf**
1. Hoppd doesn't ask who bought it. Continue at step 4.

**3b. The beer is the User's own and pending, and the Shelf is a group one**
1. Hoppd says that members will see its name, brewery and ABV, and that the beer can't be withdrawn while it is on the Shelf. Continue at step 4.

**6a. The User leaves without saving**
1. If they entered anything, Hoppd asks them to confirm that it will be lost. Nothing is added.

## Exception flows

**7a. The User may no longer add beer, or the Shelf is gone**
1. Hoppd adds nothing and says so. The use case ends.

**7b. The chosen buyer left the Shelf in the meantime**
1. Hoppd says so and keeps everything else. Continue at step 4.

**7c. The beer was merged into another in the meantime**
1. Hoppd adds the surviving beer and says so.

**7d. The beer was rejected in the meantime, or no longer exists**
1. Hoppd adds nothing and says that the beer can't be added. The use case ends.

## Postconditions
- **Success:** a new purchase is on the Shelf, apart from any earlier one of the same beer. It belongs to its buyer.
- **Failure:** the Shelf is unchanged.

## Links
- **Rules:** R-SHF-05 to R-SHF-09, R-SHF-36, R-SHF-38, R-SHF-53, R-CAT-24, R-CAT-26
- **Stories:** US-SHF-01, US-SHF-03
- [Shelves spec](../README.md)
