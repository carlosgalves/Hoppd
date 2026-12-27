# UC-ACC-20: Settle changes that couldn't be saved

- **Primary actor:** User
- **Goal:** Decide what happens to something they saved without a connection and Hoppd couldn't accept later.
- **Preconditions:** The User is signed in on Android, and at least one change was refused.
- **Trigger:** The User opens the message that says so, or "Couldn't be saved" in Settings.

## Main flow
1. Hoppd lists the refused changes, oldest first: what each was, when it was made and why it was refused. Changes that wait for one of them are shown below it.
2. The User chooses to correct one.
3. Hoppd opens it with everything they had entered.
4. The User corrects it and saves.
5. Hoppd takes it off the list and sends it as a new change, then those that waited for it.

## Alternative flows

**2a. The User sends it again as it was**
1. Continue at step 5, with the same change.

**2b. The User discards it**
1. If other changes wait for it, Hoppd lists them, says that they will be discarded too, and asks to confirm.
2. The User confirms. Hoppd removes them all from the device.

**2c. The User leaves it for later**
1. It stays on the list, and Settings goes on showing how many there are.

**2d. It can't be corrected, because what it changes is gone or the User may no longer change it**
1. Hoppd offers only to send it again or discard it.

## Exception flows

**5a. It is refused again**
1. It returns to the list, with the new reason. Those that wait for it go on waiting.

**5b. There is no connection**
1. It becomes an unsent change, and is sent when the connection returns.

**2e. The User doesn't confirm discarding**
1. Nothing changes.

## Postconditions
- **Success:** the change was accepted, is waiting to be sent, or was discarded by the User.
- **Failure:** it is still on the list, with nothing lost.

## Links
- **Rules:** R-ACC-64 to R-ACC-67
- **Stories:** US-ACC-17
- [Accounts spec](../README.md)
