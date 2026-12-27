# UC-CAT-02: Browse beers by style

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Discover beers through their classification.
- **Preconditions:** None.
- **Trigger:** The visitor opens the style tree.

## Main flow
1. Hoppd shows the families, with Other last.
2. The visitor chooses a family.
3. Hoppd shows the family's description, its styles, including those that also appear in it, and all their beers.
4. The visitor chooses a style.
5. Hoppd shows what it knows about that style (R-CAT-45) and its beers.
6. The visitor chooses a beer.
7. Hoppd opens it ([UC-CAT-03](UC-CAT-03-view-beer.md)).

## Alternative flows

**4a. The visitor chooses a beer directly from the family**
1. Continue at step 7.

**5c. The visitor chooses a similar style**
1. Continue at step 5 with that style.

**5a. The visitor filters or sorts the beers**
1. Hoppd applies the choice within that family or style, as in [UC-CAT-01](UC-CAT-01-find-beers.md).

## Exception flows

**3a, 5b. There are no visible beers**
1. Hoppd says so. The visitor can go back or choose something else.

**2a, 4b. The family or style no longer exists**
1. Hoppd says so and shows the updated tree.

## Postconditions
- **Success:** the visitor sees the beers of the chosen family or style.
- **Failure:** the visitor stays where they were.

## Links
- **Rules:** R-CAT-01, R-CAT-02, R-CAT-05, R-CAT-08, R-CAT-33, R-CAT-43 to R-CAT-45
- **Stories:** US-CAT-02
- [Catalog spec](../README.md)
