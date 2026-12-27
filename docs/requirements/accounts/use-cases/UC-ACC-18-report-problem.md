# UC-ACC-18: Report a problem

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Tell the maintainer that something is wrong.
- **Preconditions:** None.
- **Trigger:** The visitor chooses to report a problem, in Settings or in the message shown after an unexpected error.

## Main flow
1. Hoppd opens a new email in the visitor's email app. It is addressed to the maintainer and holds the version of Hoppd and of the device's system or browser.
2. The visitor describes the problem and changes anything they want.
3. The visitor sends it from their email app.

## Alternative flows

**1a. The visitor came from an error message**
1. Hoppd adds the error's reference to the email. Continue at step 2.

**3a. The visitor doesn't send it**
1. Nothing reaches the maintainer, and Hoppd doesn't ask again.

## Exception flows

**1b. The device has no email app, or it doesn't open**
1. Hoppd shows the maintainer's address and the same details, and lets the visitor copy them.

## Postconditions
- **Success:** the email is with the visitor's email app, which delivers it. Hoppd keeps no record.
- **Failure:** nothing was sent, and the visitor has the address.

## Links
- **Rules:** R-ACC-58 to R-ACC-60
- **Stories:** US-ACC-15
- [Accounts spec](../README.md)
