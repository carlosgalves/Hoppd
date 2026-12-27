# UC-BO-11: Find a beer or brewery

- **Primary actor:** Admin
- **Goal:** Open a beer or brewery to check or change it.
- **Preconditions:** The Admin is signed in.
- **Trigger:** The Admin opens the list of beers or of breweries.

## Main flow
1. The Backoffice lists them by name, each with its status.
2. The Admin types part of a name, or a barcode.
3. The Backoffice shows the matches.
4. The Admin opens one.
5. The Backoffice shows all its details. For a beer it also shows its averages and number of ratings, and for a brewery its beers.
6. The Admin can edit it ([UC-BO-14](UC-BO-14-edit-beer-or-brewery.md)), merge it ([UC-BO-15](UC-BO-15-merge-duplicates.md)) or delete it ([UC-BO-16](UC-BO-16-delete-beer-or-brewery.md)), as its status allows.

## Alternative flows

**2a. The Admin filters instead, or as well**
1. The Admin chooses a status, what is missing, or for beers a brewery, family or style. Continue at step 3.

**5a. It is pending or rejected**
1. Continue with [UC-BO-04](UC-BO-04-review-beer.md) or [UC-BO-05](UC-BO-05-review-brewery.md).

## Exception flows

**3a. Nothing matches**
1. The Backoffice says so and offers to clear the filters or add a beer ([UC-BO-12](UC-BO-12-add-beer.md)) or brewery ([UC-BO-13](UC-BO-13-add-brewery.md)).

**4a. It was merged or deleted in the meantime**
1. The Backoffice opens the surviving one, or says that it is gone.

## Postconditions
- **Success:** the beer or brewery is open. Nothing has changed.
- **Failure:** nothing changes.

## Links
- **Rules:** R-BO-06, R-BO-28, R-CAT-32
- **Stories:** US-BO-08
- [Backoffice spec](../README.md)
