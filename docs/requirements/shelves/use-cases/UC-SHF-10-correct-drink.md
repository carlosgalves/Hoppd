# UC-SHF-10: Correct a drink

- **Primary actor:** User (the person who recorded it, anyone named in it, or the owner)
- **Goal:** Make a drink say what really happened.
- **Preconditions:** The User is signed in, is on the Shelf and may correct the drink.
- **Trigger:** The User opens the drink from the history or a notification, and chooses to correct it.

## Main flow
1. Hoppd shows the units, people and date, who recorded it, and each person's share.
2. The User changes the units, people or date.
3. The User saves.
4. Hoppd checks the drink.
5. Hoppd saves it, updates the units left and the shares, and confirms.
6. Hoppd notifies the person who recorded the drink and everyone named in it before or after the change, except the User.

## Alternative flows

**1a. The drink was sent to Splitwise**
1. Hoppd says that it can't be changed until the sender undoes the send, and who that is. If it is the User, Hoppd offers to undo it ([UC-SHF-20](UC-SHF-20-undo-send.md)). The use case ends.

**2a. The User takes themselves out of the drink**
1. The others share it equally. Continue at step 3.

**2b. The User deletes the drink, or takes out the last person**
1. Hoppd asks them to confirm that the drink will be deleted and its units given back.
2. The User confirms, and Hoppd deletes it at step 5. If they don't, continue at step 2.

**3a. The User leaves without saving**
1. If they changed anything, Hoppd asks them to confirm that it will be lost. Nothing is saved.

**5a. Units are given back, and their buyer has left the Shelf**
1. Hoppd puts them on the buyer's return Shelf and says so. If the buyer's account no longer exists, the units go back to the Shelf.

## Exception flows

**4a. More units were chosen than are left**
1. Hoppd shows how many can be chosen and keeps everything else. Continue at step 2.

**4b. Someone the User added has left the Shelf in the meantime**
1. Hoppd says who and keeps everything else. Continue at step 2.

**4c. The drink was sent, changed or deleted in the meantime**
1. Hoppd saves nothing, says so and shows the drink as it is now, if it still exists.

**4d. The User is no longer on the Shelf**
1. Hoppd saves nothing and says that the Shelf isn't available.

## Postconditions
- **Success:** the history, the units left and the shares match the correction.
- **Failure:** the drink is unchanged, and nobody is notified.

## Links
- **Rules:** R-SHF-15, R-SHF-17 to R-SHF-21, R-SHF-36, R-SHF-53
- **Stories:** US-SHF-07
- [Shelves spec](../README.md)
