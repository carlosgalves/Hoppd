# UC-BO-02: Sign out of the Backoffice

- **Primary actor:** Admin
- **Goal:** Close their access on this computer.
- **Preconditions:** The Admin is signed in.
- **Trigger:** The Admin chooses to sign out.

## Main flow
1. The Backoffice signs the Admin out and removes the session from the browser.
2. The Backoffice shows the sign-in page.

## Alternative flows

**1a. The Admin has unsaved changes**
1. The Backoffice asks them to confirm that the changes will be lost.
2. The Admin confirms. Continue at step 1. If they don't, nothing happens.

## Exception flows

**1b. The connection fails**
1. The Backoffice still removes the session from the browser. Continue at step 2.

## Postconditions
- **Success:** the Backoffice can't be used in this browser until someone signs in.
- **Failure:** none; signing out works without a connection.

## Links
- **Rules:** R-BO-04
- **Stories:** US-BO-01
- [Backoffice spec](../README.md)
