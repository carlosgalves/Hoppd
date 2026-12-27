# UC-SHF-04: Edit a Shelf's name or currency

- **Primary actor:** User (the owner)
- **Goal:** Give the Shelf the right name or currency.
- **Preconditions:** The User is signed in and owns the Shelf.
- **Trigger:** The User chooses to edit it.

## Main flow
1. Hoppd shows the current name and currency.
2. The User changes them.
3. The User saves.
4. Hoppd checks the name, and that the currency can still change.
5. Hoppd saves the changes and shows them to every member.

## Alternative flows

**1a. It is the personal Shelf**
1. Hoppd shows only the currency, because the name is fixed. Continue at step 2.

**1b. The currency is fixed**
1. Hoppd shows it without letting the User change it, and says why. Continue at step 2 with the name.

**3a. The User leaves without saving**
1. If they changed anything, Hoppd asks them to confirm that it will be lost. Nothing is saved.

## Exception flows

**4a. The name is empty or only spaces**
1. Hoppd points it out and keeps everything else. Continue at step 2.

**4b. A beer got a price or was returned in the meantime**
1. Hoppd keeps the old currency, says why and saves the name.

**4c. The User no longer owns the Shelf**
1. Hoppd saves nothing and says so.

## Postconditions
- **Success:** the new name and currency are shown. Return Shelves that already exist keep their name.
- **Failure:** the Shelf is unchanged.

## Links
- **Rules:** R-SHF-01, R-SHF-02, R-SHF-04, R-SHF-26, R-SHF-36
- **Stories:** US-SHF-02
- [Shelves spec](../README.md)
