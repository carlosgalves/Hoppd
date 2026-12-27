# UC-SHF-14: Change a member's permissions

- **Primary actor:** User (the owner)
- **Goal:** Decide what a member can do on the Shelf.
- **Preconditions:** The User is signed in and owns a group Shelf with at least one member.
- **Trigger:** The User opens a member from the Shelf's members.

## Main flow
1. Hoppd shows the member's five permissions: record drinks, add beer, remove other people's beer, edit other people's notes and prices, and invite friends.
2. The User turns permissions on or off.
3. Hoppd saves each change, applies it at once and shows it. The member isn't notified.

## Alternative flows

**2a. The User turns off permission to record drinks**
1. Hoppd points out that the member can still correct drinks that name them or that they recorded. Continue at step 3.

**2b. The User turns off permission to remove or edit beer**
1. Hoppd points out that the member can still remove beer they bought, and edit beer they bought or added. Continue at step 3.

**2c. The User turns off permission to invite, and the member has sent invitations that are still open**
1. Hoppd says that those invitations will end, and asks the User to confirm.
2. The User confirms, and Hoppd also ends them at step 3. If they don't, the permission stays on.

## Exception flows

**3a. The member left in the meantime**
1. Hoppd says so and updates the members. Nothing is saved.

**3b. The User no longer owns the Shelf**
1. Hoppd saves nothing and says so.

## Postconditions
- **Success:** the member can do exactly what the permissions allow, from now on. What they did before is unchanged.
- **Failure:** the permissions are unchanged.

## Links
- **Rules:** R-SHF-19, R-SHF-32, R-SHF-36 to R-SHF-38, R-SHF-54
- **Stories:** US-SHF-10
- [Shelves spec](../README.md)
