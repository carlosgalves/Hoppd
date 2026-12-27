# UC-SHF-07: Edit a purchase

- **Primary actor:** User (the buyer, the person who added it, the owner, or a member with permission to edit)
- **Goal:** Correct a purchase's details.
- **Preconditions:** The User is signed in and may edit the purchase.
- **Trigger:** The User chooses to edit it.

## Main flow
1. Hoppd shows what the User may change: units, buyer, price and notes if they bought or added it, and otherwise the price and notes.
2. The User changes them.
3. The User saves.
4. Hoppd checks the changes.
5. Hoppd saves them, updates the cost of its drinks and confirms. If the User made someone else the buyer, Hoppd notifies that person.

## Alternative flows

**1a. Some of the units were already drunk**
1. Hoppd doesn't let the units go below that number.

**1b. A drink of the purchase was sent to Splitwise**
1. Hoppd shows the price and buyer without letting the User change them, and says who has to undo the send first ([UC-SHF-20](UC-SHF-20-undo-send.md)). Continue at step 2 with the rest.

**1c. The buyer has left the Shelf or deleted their account**
1. Hoppd doesn't let the buyer be changed. Continue at step 2 with the rest.

**2a. The User removes the price**
1. Hoppd says that its drinks will have no cost and can't be sent to Splitwise. Continue at step 3.

**3a. The User leaves without saving**
1. If they changed anything, Hoppd asks them to confirm that it will be lost. Nothing is saved.

## Exception flows

**4a. More units were drunk in the meantime than the User is leaving**
1. Hoppd shows how many were drunk and keeps everything else. Continue at step 2.

**4b. A drink was sent to Splitwise in the meantime**
1. Hoppd doesn't save the price or the buyer, and says why. It saves the rest.

**4c. The User may no longer edit the purchase, or it is no longer on the Shelf**
1. Hoppd saves nothing and says so. The use case ends.

**4d. The new buyer left the Shelf in the meantime**
1. Hoppd says so and keeps everything else. Continue at step 2.

## Postconditions
- **Success:** every member sees the new details, and unsent drinks cost what the new price says.
- **Failure:** the purchase is unchanged.

## Links
- **Rules:** R-SHF-08, R-SHF-10, R-SHF-18, R-SHF-21, R-SHF-36, R-SHF-38, R-SHF-53
- **Stories:** US-SHF-05
- [Shelves spec](../README.md)
