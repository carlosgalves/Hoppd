# UC-CAT-01: Find beers and breweries

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Find a particular beer or brewery, or beers that match certain criteria.
- **Preconditions:** None.
- **Trigger:** The visitor opens Home, which shows the highlights and all beers.

## Main flow
1. The visitor chooses filters. To search by name instead, see 1f.
2. Hoppd shows the matching beers with their name, brewery, style or family, ABV, country and average rating, and the number of results. A signed-in User also sees their own average for each beer they rated.
3. The visitor changes the filters or the order.
4. Hoppd updates the results.
5. The visitor chooses a beer.
6. Hoppd opens it ([UC-CAT-03](UC-CAT-03-view-beer.md)).

## Alternative flows

**1a. The visitor scans a barcode instead, on a phone or tablet**
1. Continue with [UC-CAT-05](UC-CAT-05-scan-barcode.md).

**1b. The visitor sets a rating filter**
1. The visitor chooses whose score, which score and a comparison. "Friends" and "mine" are offered only to signed-in Users.
2. Hoppd leaves out beers without that score. Continue at step 2.

**1c. The User filters by "rated by friends" or "friends' favourites"**
1. Hoppd offers these only to signed-in Users, and ignores friends whose profile is private. Continue at step 2.

**1d. The visitor chooses a beer from a highlight or from all beers**
1. Continue at step 6.

**1e. The visitor switches between the list and the grid**
1. Hoppd shows the same beers in the other view, and keeps the choice on the device.

**1f. The visitor searches by name**
1. The visitor opens search from the navigation, and types.
2. Hoppd shows the breweries and beers that match, and how many there are of each.
3. The visitor can narrow the results to beers or breweries. For beers, they can also use filters, order and view, as on Home.
4. The visitor chooses a beer, and continues at step 6, or a brewery, and Hoppd opens it ([UC-CAT-04](UC-CAT-04-view-brewery.md)).

**1f.1a. The visitor goes back to Home**
1. Hoppd shows Home as it was, and keeps the search for when they return to it.

**2a. Nothing matches**
1. Hoppd says so and offers to clear the filters or submit the beer.
2. The visitor clears the filters and continues at step 1, or continues with [UC-CAT-06](UC-CAT-06-submit-beer.md).

**2b. A result is one of the User's own pending beers**
1. Hoppd marks it as pending.

## Exception flows

**2c. The connection fails**
1. Hoppd says so, keeps the search and filters, and offers to try again.

## Postconditions
- **Success:** the visitor sees the beers that match, or is told there are none.
- **Failure:** the previous results stay as they were.

## Links
- **Rules:** R-CAT-32 to R-CAT-38, R-CAT-42, R-CAT-46 to R-CAT-56, R-CAT-58
- **Stories:** US-CAT-01, US-CAT-09, US-CAT-10
- [Catalog spec](../README.md)
