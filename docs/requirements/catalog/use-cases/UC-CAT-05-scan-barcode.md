# UC-CAT-05: Scan a barcode

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Open a beer without typing its name.
- **Preconditions:** The visitor uses a phone or a tablet.
- **Trigger:** The visitor chooses to scan a beer, in the Add menu, in the search field or while choosing a beer to rate.

## Main flow
1. Hoppd opens the camera.
2. The visitor points it at the barcode.
3. Hoppd reads the barcode and finds its beer.
4. Hoppd opens the beer ([UC-CAT-03](UC-CAT-03-view-beer.md)).

## Alternative flows

**3a. No beer has this barcode**
1. Hoppd asks Open Food Facts for the product's name.
2. Hoppd fills in the search with that name and shows the matches.
3. The User chooses the right beer.
4. Hoppd asks them to confirm that the barcode belongs to it.
5. The User confirms.
6. Hoppd saves the link as pending and opens the beer.

**3a.3a. None of the matches is right**
1. The User chooses to submit a new beer. Hoppd continues with [UC-CAT-06](UC-CAT-06-submit-beer.md), with the name and barcode filled in.

**3a.3b. The visitor isn't signed in**
1. They can open any match. Linking the barcode or submitting a beer needs them to sign in first; Hoppd then returns here with the barcode kept.

**4a. The User is choosing a beer to rate**
1. Hoppd opens the rating instead of the beer ([UC-RAT-01](../../ratings/use-cases/UC-RAT-01-rate-beer.md)). The same goes for a beer linked in 3a.

## Exception flows

**1a. Camera access is refused, or there is no camera**
1. Hoppd offers to type the digits instead. Continue at step 3.

**2a. The barcode can't be read**
1. Hoppd keeps trying and offers to type the digits.

**3b. It isn't an accepted type of barcode, or the digits typed are invalid**
1. Hoppd says so. Continue at step 2.

**3a.1a. Open Food Facts doesn't know the product or doesn't answer**
1. Hoppd opens the search with no text. The visitor types the name. Continue at 3a.3.

**3a.6a. Someone else's link for this barcode was approved in the meantime**
1. Hoppd doesn't save the new link and opens the approved beer.

## Postconditions
- **Success:** the beer is open. If the barcode was unknown and the User linked it, a pending link exists that works only for them.
- **Failure:** no link is saved.

## User flow

```mermaid
flowchart TD
    Scan[Scan or type barcode] --> Known{Known barcode?}
    Known -->|Yes| Beer[Beer opens]
    Known -->|No| Lookup[Ask Open Food Facts for a name]
    Lookup --> Search[Search, filled in if a name was found]
    Search --> Match{Right beer listed?}
    Match -->|Yes, signed in| Link[Confirm link, saved as pending]
    Match -->|Yes, no account| Beer
    Link --> Beer
    Match -->|No| Submit[Submit a new beer with this barcode]
```

## Links
- **Rules:** R-CAT-27 to R-CAT-31, R-CAT-57
- **Stories:** US-CAT-05
- [Catalog spec](../README.md)
