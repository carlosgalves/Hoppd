# UC-ACC-19: Verify my email address

- **Primary actor:** User
- **Goal:** Show that the account's email address is theirs.
- **Preconditions:** The User is signed in, and the address isn't verified yet.
- **Trigger:** The User opens the reminder or Settings, or has just signed up.

## Main flow
1. Hoppd says which address isn't verified, and that a code was sent when they signed up.
2. The User enters the code from the email.
3. Hoppd checks it, marks the address as verified and says so. The reminder disappears.

## Alternative flows

**1a. No code was sent, it didn't arrive, or it has expired**
1. The User asks for a new one. Hoppd sends it, and the earlier one stops working. Continue at step 2.

**2a. The User does it later**
1. Hoppd closes the page and keeps the reminder. Everything else still works.

## Exception flows

**1b. The email can't be sent now, for example because a sending limit was reached**
1. Hoppd says so and that they can ask again later. The account keeps working.

**2b. The code is wrong or has expired**
1. Hoppd says so and offers to try again or send a new one.

**2c. There were too many attempts**
1. Hoppd says to try again later (R-ACC-10).

## Postconditions
- **Success:** the address is verified and stays so.
- **Failure:** the address is still not verified, and the account works as before.

## Links
- **Rules:** R-ACC-02, R-ACC-03, R-ACC-10, R-ACC-61 to R-ACC-63
- **Stories:** US-ACC-16
- [Accounts spec](../README.md)
