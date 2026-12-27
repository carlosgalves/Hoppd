# UC-COL-03: Create a collection

- **Primary actor:** User
- **Goal:** Start a collection of their own.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to create a collection, from My collections or while adding a beer ([UC-COL-07](UC-COL-07-add-beer.md)).

## Main flow
1. Hoppd asks for a name, an optional description and who can see the collection, with private already chosen.
2. The User enters the name, and changes the rest if they want to.
3. The User saves.
4. Hoppd checks the name.
5. Hoppd creates the collection with the User as its owner, and opens it.

## Alternative flows

**3a. The User leaves without saving**
1. If they entered anything, Hoppd asks them to confirm that it will be lost. Nothing is created.

**5a. The User came from adding a beer**
1. Hoppd returns there with the new collection chosen.

## Exception flows

**4a. The name is empty or only spaces**
1. Hoppd points it out and keeps everything else. Continue at step 2.

**4b. The User already owns a collection with that name, or it is a built-in collection's name**
1. Hoppd says the name is taken and keeps everything else. Continue at step 2.

## Postconditions
- **Success:** the collection exists, is empty and has the chosen visibility.
- **Failure:** nothing is created.

## Links
- **Rules:** R-COL-05, R-COL-06, R-COL-18
- **Stories:** US-COL-04
- [Collections spec](../README.md)
