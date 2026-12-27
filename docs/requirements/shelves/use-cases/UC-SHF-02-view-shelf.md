# UC-SHF-02: View a Shelf

- **Primary actor:** User (a member, including the owner)
- **Goal:** See which beer is there.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses a Shelf in My Shelves, or opens a notification about it.

## Main flow
1. Hoppd checks that the User is on the Shelf.
2. Hoppd shows its name, owner, members and currency, and the actions the User may take.
3. Hoppd lists the purchases with units left, newest added first, each with the beer's name, brewery and ABV, the units left, the unit price, the buyer, who added it and the notes.
4. The User chooses another order.
5. Hoppd sorts the purchases that way.
6. The User opens a beer ([UC-CAT-03](../../catalog/use-cases/UC-CAT-03-view-beer.md)).

## Alternative flows

**2a. It is the User's personal Shelf or a return Shelf**
1. Hoppd leaves out the members and who added each purchase. On a return Shelf it says which Shelf the beer came from.

**3a. Nothing is left on the Shelf**
1. Hoppd says so. If the User may add beer, Hoppd offers to ([UC-SHF-06](UC-SHF-06-add-beer.md)).

**3b. A beer is pending or rejected**
1. Hoppd shows its name, brewery and ABV, and marks it as not verified. Only its submitter can open it.

**3c. A name is missing, because that person deleted their account**
1. Hoppd shows the purchase without a name.

**4a. The User wants to see what was drunk or removed**
1. Continue with [UC-SHF-11](UC-SHF-11-view-history.md).

## Exception flows

**1a. The Shelf doesn't exist, or the User isn't on it**
1. Hoppd says the Shelf isn't available, with the same message in both cases.

## Postconditions
- **Success:** the User sees what is left on the Shelf.
- **Failure:** nothing about the Shelf is revealed.

## Links
- **Rules:** R-SHF-01, R-SHF-03, R-SHF-06, R-SHF-09, R-SHF-11 to R-SHF-13, R-SHF-36, R-CAT-24
- **Stories:** US-SHF-01, US-SHF-04
- [Shelves spec](../README.md)
