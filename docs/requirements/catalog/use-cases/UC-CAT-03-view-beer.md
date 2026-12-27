# UC-CAT-03: View a beer

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Learn about a beer and what people think of it.
- **Preconditions:** None.
- **Trigger:** The visitor chooses a beer or opens its link.

## Main flow
1. Hoppd checks that the visitor may see the beer.
2. Hoppd shows its names, image, breweries, family and style, ABV, IBU, country, vessels, property tags and description.
3. Hoppd shows its ratings and reviews, as set out in the [ratings spec](../../ratings/README.md).
4. The visitor reads, or opens a brewery, family, style or tag.
5. Hoppd opens what they chose.

## Alternative flows

**2a. An optional detail is missing**
1. Hoppd leaves it out.

**2b. The description isn't available in the visitor's language**
1. Hoppd shows the English one or, failing that, the one that exists.

**2c. The beer is the User's own and pending**
1. Hoppd marks it as pending and links to My submissions ([UC-CAT-09](UC-CAT-09-view-my-submissions.md)), where the User can edit or withdraw it.

**2d. The beer is the User's own and rejected**
1. Hoppd marks it as rejected and shows the reason, if there is one.

**3a. The beer has no ratings**
1. Hoppd shows "no ratings yet" instead of averages.

**4a. The visitor shares the beer, if it is verified**
1. Continue with [UC-SOC-14](../../social/use-cases/UC-SOC-14-share-beer.md).

## Exception flows

**1a. The beer doesn't exist, or the visitor may not see it**
1. Hoppd says the beer isn't available, with the same message in both cases, and offers to search.

**1b. The beer was merged into another**
1. Hoppd opens the surviving beer.

## Postconditions
- **Success:** the visitor sees everything about the beer that they are allowed to see.
- **Failure:** nothing about a hidden beer is revealed.

## Links
- **Rules:** R-CAT-06, R-CAT-08, R-CAT-14 to R-CAT-16, R-CAT-26, R-SOC-31
- **Stories:** US-CAT-03
- [Catalog spec](../README.md)
