# UC-COL-12: Change a member's permissions

- **Primary actor:** User (the owner)
- **Goal:** Decide what a member can do in the collection.
- **Preconditions:** The User is signed in and owns a collection with at least one member.
- **Trigger:** The User opens a member from the collection's members.

## Main flow
1. Hoppd shows the member's four permissions: add beers, remove beers, edit the name and description, and invite friends.
2. The User turns permissions on or off.
3. Hoppd saves each change, applies it at once and shows it. The member isn't notified.

## Alternative flows

**2a. The User turns off permission to remove beers**
1. Hoppd points out that the member can still remove beers they added themselves. Continue at step 3.

**2b. The User turns off permission to invite, and the member has sent invitations that are still open**
1. Hoppd says that those invitations will end, and asks the User to confirm.
2. The User confirms, and Hoppd also ends them at step 3. If they don't, the permission stays on.

## Exception flows

**3a. The member left in the meantime**
1. Hoppd says so and updates the members. Nothing is saved.

## Postconditions
- **Success:** the member can do exactly what the permissions allow, from now on. What they did before is unchanged.
- **Failure:** the permissions are unchanged.

## Links
- **Rules:** R-COL-28, R-COL-31 to R-COL-34, R-COL-38
- **Stories:** US-COL-10
- [Collections spec](../README.md)
