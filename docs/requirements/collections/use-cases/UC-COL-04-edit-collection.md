# UC-COL-04: Edit a collection's name and description

- **Primary actor:** User (the owner, or a member with permission to edit)
- **Goal:** Make a collection's name or description fit better.
- **Preconditions:** The User is signed in and may edit the custom collection.
- **Trigger:** The User chooses to edit it.

## Main flow
1. Hoppd shows the current name and description.
2. The User changes them.
3. The User saves.
4. Hoppd checks that the User may still edit the collection, and checks the name.
5. Hoppd saves the changes and shows them to everyone who can see the collection.

## Alternative flows

**3a. The User leaves without saving**
1. If they changed anything, Hoppd asks them to confirm that it will be lost. Nothing is saved.

## Exception flows

**4a. The name is empty or only spaces**
1. Hoppd points it out and keeps everything else. Continue at step 2.

**4b. The name is already used by another of the owner's collections, or is a built-in collection's name**
1. Hoppd tells the owner that the name is taken. It tells a member only that the name can't be used. Continue at step 2.

**4c. The User may no longer edit the collection**
1. Hoppd saves nothing and says so. If they are no longer a member, or the collection was deleted, Hoppd says it isn't available.

## Postconditions
- **Success:** the new name and description are shown. The link, beers, members and visibility are unchanged.
- **Failure:** the collection is unchanged.

## Links
- **Rules:** R-COL-01, R-COL-06, R-COL-22, R-COL-31, R-COL-34
- **Stories:** US-COL-04, US-COL-10
- [Collections spec](../README.md)
