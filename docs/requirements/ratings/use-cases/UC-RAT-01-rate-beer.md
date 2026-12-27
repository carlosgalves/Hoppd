# UC-RAT-01: Rate a beer

- **Primary actor:** User
- **Goal:** Record what they thought of a beer they drank.
- **Preconditions:** The User is signed in and can open the beer.
- **Trigger:** The User chooses to rate a beer, on its page or in the Add menu, or accepts Hoppd's offer to rate one they submitted or drank from a Shelf.

## Main flow
1. Hoppd asks for the aroma, taste and aftertaste scores, with today as the tasting date.
2. The User gives the three scores.
3. Hoppd shows the overall score.
4. The User changes the date, chooses a vessel or writes a review ([UC-RAT-02](UC-RAT-02-write-review.md)), if they want to.
5. The User saves.
6. Hoppd checks the rating.
7. Hoppd saves the rating, adds the beer to Rated Beers and shows the User's rating for the beer.

## Alternative flows

**1a. The User has already rated the beer**
1. Hoppd shows their ratings and asks whether to add a new one or update one of them.
2. The User adds a new one and continues at step 1, or updates one ([UC-RAT-03](UC-RAT-03-edit-rating.md)).

**1b. The User came from the Add menu**
1. Hoppd asks which beer, and suggests some from the User's Shelves and Wishlist (R-RAT-50).
2. The User chooses a suggestion, or searches by name and chooses a match.
3. Continue at step 1, or at 1a if they have already rated it.

**1b.2a. The User scans the beer**
1. Continue with [UC-CAT-05](../../catalog/use-cases/UC-CAT-05-scan-barcode.md), which returns here with the beer. Continue at 1b.3.

**1b.2b. The beer isn't in the Catalog**
1. Hoppd offers to submit it. The User continues with [UC-CAT-06](../../catalog/use-cases/UC-CAT-06-submit-beer.md), which offers to rate it at the end.

**4a. The User leaves before saving**
1. Hoppd asks them to confirm that the rating will be lost.

**7a. The beer is on the User's Wishlist**
1. Hoppd takes it off, says so and offers to undo.
2. If the User undoes it, Hoppd puts the beer back on the Wishlist and keeps the rating.

**7b. The beer is on a Shelf where the User may record drinks**
1. Hoppd offers to record it as drunk there, unless the User came from recording that drink. If it is on several Shelves, the User chooses one.
2. The User accepts and continues with [UC-SHF-09](../../shelves/use-cases/UC-SHF-09-record-drink.md), or declines.

**7c. The beer is pending or rejected**
1. Hoppd tells the User that only they can see the rating unless the beer is verified.

## Exception flows

**6a. A score is missing**
1. Hoppd points it out and keeps everything else. Continue at step 2.

**6b. The beer was merged into another in the meantime**
1. Hoppd saves the rating for the surviving beer and says so.

**6c. The beer no longer exists**
1. Hoppd says it isn't available and saves nothing. The use case ends.

## Postconditions
- **Success:** the rating is saved, the beer is in Rated Beers, and the averages include the rating.
- **Failure:** nothing is saved, and the Wishlist is unchanged.

## User flow

```mermaid
flowchart TD
    Start[Rate a beer] --> Before{Rated before?}
    Before -->|No| Scores[Give three scores]
    Before -->|Yes| Again{Add or update?}
    Again -->|Add| Scores
    Again -->|Update| Edit[Edit that rating]
    Scores --> Extras[Optional date, vessel and review]
    Extras --> Save[Save]
    Save --> Valid{All scores given?}
    Valid -->|No| Scores
    Valid -->|Yes| Saved[Saved in Rated Beers]
    Saved --> Offers[If they apply: undo Wishlist removal, record as drunk]
```

## Links
- **Rules:** R-RAT-01 to R-RAT-03, R-RAT-09 to R-RAT-11, R-RAT-14, R-RAT-16, R-RAT-18, R-RAT-19, R-RAT-49, R-RAT-50, R-CAT-26, R-CAT-57
- **Stories:** US-RAT-01, US-RAT-02
- [Ratings spec](../README.md)
