# UC-CAT-04: View a brewery

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Learn about a brewery and find its beers.
- **Preconditions:** None.
- **Trigger:** The visitor chooses a brewery or opens its link.

## Main flow
1. Hoppd checks that the visitor may see the brewery.
2. Hoppd shows its names, image, city, country, website and description.
3. Hoppd lists the beers it brews and, separately, those it collaborates on.
4. The visitor chooses a beer.
5. Hoppd opens it ([UC-CAT-03](UC-CAT-03-view-beer.md)).

## Alternative flows

**3a. The visitor filters or sorts the beers**
1. Hoppd applies the choice within this brewery, as in [UC-CAT-01](UC-CAT-01-find-beers.md).

**3b. The brewery has no visible beers**
1. Hoppd says so.

**4a. The visitor opens the website**
1. Hoppd opens it outside the app.

**2a. The brewery is the User's own and pending or rejected**
1. Hoppd shows its status, and the reason if it was rejected. If it is pending, Hoppd links to My submissions ([UC-CAT-09](UC-CAT-09-view-my-submissions.md)), where the User can edit or withdraw it.

## Exception flows

**1a. The brewery doesn't exist, or the visitor may not see it**
1. Hoppd says the brewery isn't available, with the same message in both cases, and offers to search.

## Postconditions
- **Success:** the visitor sees the brewery and its visible beers.
- **Failure:** nothing about a hidden brewery is revealed.

## Links
- **Rules:** R-CAT-06, R-CAT-08, R-CAT-14 to R-CAT-16, R-CAT-33
- **Stories:** US-CAT-04
- [Catalog spec](../README.md)
