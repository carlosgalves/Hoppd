# UC-SHF-18: Move returned beer

- **Primary actor:** User
- **Goal:** Put returned beer on a Shelf they use.
- **Preconditions:** The User is signed in and has beer on a return Shelf.
- **Trigger:** The User chooses to move it.

## Main flow
1. Hoppd asks how many units and to which Shelf, showing the User's personal Shelf and the group Shelves where they may add beer, with all the units and the personal Shelf already chosen.
2. The User chooses, and confirms.
3. Hoppd checks that the units are still there and that the User may add beer to that Shelf.
4. Hoppd moves them as a new purchase with today as the date added, and confirms.

## Alternative flows

**1a. The chosen Shelf has another currency, and the beer has a price**
1. Hoppd says that the price won't be kept, and lets the User enter one in the new currency. Continue at step 2.

**2a. The User doesn't confirm**
1. Nothing is moved.

**4a. Nothing is left on the return Shelf**
1. Hoppd no longer shows it in My Shelves.

## Exception flows

**3a. Fewer units are left than the User chose**
1. Hoppd moves nothing and shows how many are left. Continue at step 1.

**3b. The User may no longer add beer to that Shelf, or it is gone**
1. Hoppd moves nothing and says so. Continue at step 1.

## Postconditions
- **Success:** the units are on the chosen Shelf, with the User as their buyer and with their notes.
- **Failure:** both Shelves are unchanged.

## Links
- **Rules:** R-SHF-05, R-SHF-26 to R-SHF-28, R-SHF-36
- **Stories:** US-SHF-09
- [Shelves spec](../README.md)
