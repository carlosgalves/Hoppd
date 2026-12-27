# UC-SHF-03: Create a group Shelf

- **Primary actor:** User
- **Goal:** Start a Shelf to share with a group.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to create a Shelf in My Shelves.

## Main flow
1. Hoppd asks for a name and a currency, with the euro already chosen.
2. The User enters the name, and changes the currency if they want to.
3. The User saves.
4. Hoppd checks the name.
5. Hoppd creates the Shelf with the User as its owner, opens it, and offers to invite friends ([UC-SHF-12](UC-SHF-12-invite-friend.md)) or add beer ([UC-SHF-06](UC-SHF-06-add-beer.md)).

## Alternative flows

**3a. The User leaves without saving**
1. If they entered anything, Hoppd asks them to confirm that it will be lost. Nothing is created.

## Exception flows

**4a. The name is empty or only spaces**
1. Hoppd points it out and keeps everything else. Continue at step 2.

## Postconditions
- **Success:** the Shelf exists and is empty, and only the User is on it.
- **Failure:** nothing is created.

## Links
- **Rules:** R-SHF-02 to R-SHF-04
- **Stories:** US-SHF-02
- [Shelves spec](../README.md)
