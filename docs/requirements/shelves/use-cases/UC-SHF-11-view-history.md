# UC-SHF-11: View a Shelf's history

- **Primary actor:** User (a member, including the owner)
- **Goal:** See what was drunk, removed and sent.
- **Preconditions:** The User is signed in and is on the Shelf.
- **Trigger:** The User opens the Shelf's history.

## Main flow
1. Hoppd shows the drinks, latest first, each with the beer, units, people, date, cost, who recorded it, and whether it was sent to Splitwise.
2. The User switches to the removal log.
3. Hoppd shows the removals, latest first, each with the beer, units, whose it was, who removed it or left, and when.

## Alternative flows

**1a. Nothing was drunk yet**
1. Hoppd says so.

**1b. The User opens a drink that they may correct**
1. Continue with [UC-SHF-10](UC-SHF-10-correct-drink.md).

**1c. The User opens a finished purchase from one of its drinks**
1. Hoppd shows its buyer, price, notes and all its drinks. The User can edit it if they may ([UC-SHF-07](UC-SHF-07-edit-purchase.md)).

**1d. A person has deleted their account**
1. Hoppd shows the entry without their name.

**1e. The User sent expenses to Splitwise**
1. Hoppd also lists their sends, and offers to undo them ([UC-SHF-20](UC-SHF-20-undo-send.md)).

**2a. It is a personal or return Shelf**
1. There is no removal log. The use case ends.

**3a. A beer in the log no longer exists**
1. Hoppd shows the name it had.

## Exception flows

**1f. The User is no longer on the Shelf, or it was deleted**
1. Hoppd says that the Shelf isn't available.

## Postconditions
- **Success:** the User knows what happened to the beer. Nothing changes.
- **Failure:** nothing about the Shelf is revealed.

## Links
- **Rules:** R-SHF-03, R-SHF-07, R-SHF-11, R-SHF-29, R-SHF-36, R-SHF-49, R-SHF-55
- **Stories:** US-SHF-04, US-SHF-08
- [Shelves spec](../README.md)
