# UC-SHF-01: View my Shelves

- **Primary actor:** User
- **Goal:** Find one of their Shelves.
- **Preconditions:** The User is signed in.
- **Trigger:** The User opens My Shelves.

## Main flow
1. Hoppd shows the User's personal Shelf, then the group Shelves they own or are a member of, by name, each with its owner and number of units left.
2. The User chooses a Shelf.
3. Hoppd opens it ([UC-SHF-02](UC-SHF-02-view-shelf.md)).

## Alternative flows

**1a. The User isn't on any group Shelf**
1. Hoppd offers to create one ([UC-SHF-03](UC-SHF-03-create-shelf.md)).

**1b. The User has open invitations**
1. Hoppd shows them first. The User can open one ([UC-SHF-13](UC-SHF-13-answer-invitation.md)).

**1c. The User has returned beer**
1. Hoppd also shows each return Shelf that has beer on it, and which Shelf it came from.

## Exception flows

**3a. The Shelf was deleted, or the User was removed from it, in the meantime**
1. Hoppd says it isn't available and updates My Shelves.

## Postconditions
- **Success:** the User has found the Shelf they were looking for.
- **Failure:** nothing changes.

## Links
- **Rules:** R-SHF-01 to R-SHF-03, R-SHF-26, R-SHF-27, R-SHF-33
- **Stories:** US-SHF-01, US-SHF-09
- [Shelves spec](../README.md)
