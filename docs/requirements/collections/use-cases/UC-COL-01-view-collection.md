# UC-COL-01: View a collection

- **Primary actor:** Visitor (with or without an account)
- **Goal:** See which beers are in a collection.
- **Preconditions:** None.
- **Trigger:** The visitor chooses a collection on a profile or in My collections, or opens its link.

## Main flow
1. Hoppd checks that the visitor may see the collection.
2. Hoppd shows its name, description, owner and number of beers.
3. Hoppd lists its beers, newest added first, each with its name, brewery, ABV, average rating and date added.
4. The visitor chooses another order.
5. Hoppd sorts the beers that way.
6. The visitor opens a beer ([UC-CAT-03](../../catalog/use-cases/UC-CAT-03-view-beer.md)).

## Alternative flows

**2a. The visitor is the owner or a member**
1. Hoppd also shows the visibility, the members and who added each beer, and offers the actions they may take.

**3a. It is Rated Beers**
1. Hoppd also shows the owner's scores for each beer, and offers to sort by them.

**3b. The collection has no beers the visitor can see**
1. Hoppd says it is empty, without saying that hidden beers exist. If the visitor may add beers, Hoppd offers to find some ([UC-CAT-01](../../catalog/use-cases/UC-CAT-01-find-beers.md)).

**3c. The visitor submitted a pending or rejected beer that is in the collection**
1. Hoppd shows it to them, marked with its status and as visible only to them.

**3d. The person who added a beer has deleted their account**
1. Hoppd shows members the beer without a name.

## Exception flows

**1a. The collection doesn't exist, or the visitor may not see it**
1. Hoppd says the collection isn't available, with the same message in both cases. If the visitor isn't signed in, Hoppd offers to sign in, also in both cases.

## Postconditions
- **Success:** the visitor sees every beer in the collection that they are allowed to see.
- **Failure:** nothing about a hidden collection or beer is revealed.

## Links
- **Rules:** R-COL-10, R-COL-11, R-COL-13 to R-COL-19, R-COL-22, R-COL-23
- **Stories:** US-COL-01, US-COL-07
- [Collections spec](../README.md)
