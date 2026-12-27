# UC-BO-08: Decide on a barcode link

- **Primary actor:** Admin
- **Goal:** Make sure a barcode opens the right beer.
- **Preconditions:** The Admin is signed in, and a link to a verified beer is pending.
- **Trigger:** The Admin opens the barcode from the queue.

## Main flow
1. The Backoffice shows the barcode, the beer it was linked to with its image, and who linked it.
2. The Admin approves the link.
3. The Backoffice checks that the barcode doesn't lead to another beer yet.
4. The Backoffice makes the barcode lead to that beer for everyone and deletes any other pending links for it.
5. The Backoffice opens the next barcode.

## Alternative flows

**1a. Users linked the barcode to different beers**
1. The Backoffice shows each beer and how many Users chose it.
2. The Admin chooses one and approves it. Continue at step 3.

**2a. No link is right**
1. The Admin rejects them.
2. The Backoffice deletes them. For those Users, the barcode is unknown again. Continue at step 5.

**2b. The barcode belongs to a beer nobody chose**
1. The Admin rejects the links and adds the barcode to the right beer ([UC-BO-14](UC-BO-14-edit-beer-or-brewery.md)).

## Exception flows

**3a. The barcode was added to another beer in the meantime**
1. The Backoffice shows that beer and approves nothing. The Admin rejects the links, or moves the barcode to the linked beer. Continue at step 5.

**3b. The beer was merged in the meantime**
1. The Backoffice shows the surviving beer. Continue at step 2.

**3c. The links are gone**
1. The Backoffice says so. Continue at step 5.

## Postconditions
- **Success:** the barcode leads to one beer or to none, no link for it is pending, and the decision is in the history. Nobody is notified.
- **Failure:** the links are still pending.

## Links
- **Rules:** R-BO-10 to R-BO-12, R-BO-19 to R-BO-21, R-CAT-27, R-CAT-29
- **Stories:** US-BO-06
- [Backoffice spec](../README.md)
