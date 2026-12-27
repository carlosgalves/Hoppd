# UC-SHF-08: Remove beer from a Shelf

- **Primary actor:** User (the buyer, the owner, or a member with permission to remove beer)
- **Goal:** Take beer off the Shelf that wasn't drunk there.
- **Preconditions:** The User is signed in and may remove the beer.
- **Trigger:** The User chooses to remove it.

## Main flow
1. Hoppd asks how many units, up to what is left, with all of them already chosen.
2. The User keeps that number or lowers it, and confirms.
3. Hoppd checks that they may, and that the units are still there.
4. Hoppd takes them off, says so and offers to undo.
5. Once it can no longer be undone, Hoppd adds the removal to the log.

## Alternative flows

**1a. Someone else bought the beer**
1. Hoppd says that it will go to the buyer's return Shelf and that they will be notified. At step 5 Hoppd puts it there, with its price and notes, and notifies them.

**1b. The buyer has deleted their account**
1. Hoppd says that the beer won't be returned to anyone. Continue at step 2.

**1c. It is a personal or return Shelf**
1. There is no log. The use case ends at step 4.

**2a. The User doesn't confirm**
1. Nothing is removed.

**4a. The User undoes it**
1. Hoppd puts the units back. Nothing is logged and nobody is notified.

## Exception flows

**3a. Fewer units are left than the User chose**
1. Hoppd removes nothing and shows how many are left. Continue at step 1, or end if there are none.

**3b. The User may no longer remove the beer, or the Shelf is gone**
1. Hoppd removes nothing and says so.

**4b. The undo is no longer possible, because the Shelf was deleted or the User has left it**
1. Hoppd says the beer couldn't be put back, and why.

## Postconditions
- **Success:** the units are off the Shelf, and on a return Shelf if someone else had bought them. Drinks are unchanged.
- **Failure:** the Shelf is unchanged.

## Links
- **Rules:** R-SHF-23 to R-SHF-26, R-SHF-29, R-SHF-36, R-SHF-38, R-SHF-53
- **Stories:** US-SHF-08
- [Shelves spec](../README.md)
