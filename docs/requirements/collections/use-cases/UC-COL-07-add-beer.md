# UC-COL-07: Add a beer to collections

- **Primary actor:** User
- **Goal:** Keep a beer in one or more collections.
- **Preconditions:** The User is signed in and is looking at a verified beer, or at their own pending one.
- **Trigger:** The User chooses to add the beer to a collection.

## Main flow
1. Hoppd shows the Wishlist, the User's custom collections and those where they may add beers as a member. It marks the ones that already have the beer.
2. The User chooses one or more that don't have it.
3. The User saves.
4. Hoppd checks each choice.
5. Hoppd adds the beer with today as the date added, and confirms.

## Alternative flows

**1a. The User started from a collection**
1. Hoppd lets them find a beer ([UC-CAT-01](../../catalog/use-cases/UC-CAT-01-find-beers.md)) and marks those already in it.
2. The User chooses a beer. Continue at step 4 with that collection.

**2a. The User wants a new collection**
1. The User creates one ([UC-COL-03](UC-COL-03-create-collection.md)) and continues at step 3.

**5a. The beer is pending**
1. Hoppd adds that only the User will see it there until it is verified.

## Exception flows

**4a. The beer is already in a chosen collection, added in the meantime**
1. Hoppd leaves it there once, with its earlier date added, and continues with the others.

**4b. The User may no longer add beers to a chosen collection, or it was deleted**
1. Hoppd says which one, and continues with the others.

**4c. The beer was merged into another in the meantime**
1. Hoppd adds the surviving beer and says so.

**4d. The beer was rejected in the meantime, or no longer exists**
1. Hoppd adds it nowhere and says it can't be added. The use case ends.

## Postconditions
- **Success:** the beer is once in each chosen collection. In collections with members, it carries the User's name.
- **Failure:** no collection has changed, apart from those Hoppd confirmed.

## Links
- **Rules:** R-COL-02, R-COL-03, R-COL-05, R-COL-08 to R-COL-13, R-COL-31, R-COL-34, R-CAT-26
- **Stories:** US-COL-02, US-COL-05
- [Collections spec](../README.md)
