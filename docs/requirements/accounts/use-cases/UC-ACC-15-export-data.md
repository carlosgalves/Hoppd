# UC-ACC-15: Export my data

- **Primary actor:** User
- **Goal:** Have a copy of what they put in Hoppd.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to export their data, in Settings or while deleting their account.

## Main flow
1. Hoppd says what the export contains and what it leaves out.
2. The User confirms.
3. Hoppd prepares the file and shows that it is working.
4. Hoppd lets the User save it on their device.

## Alternative flows

**2a. The User doesn't confirm**
1. Nothing is prepared.

**4a. The User is deleting their account**
1. Hoppd takes them back to it ([UC-ACC-16](UC-ACC-16-delete-account.md)) once the file is saved.

## Exception flows

**3a. The file can't be prepared, or part of the data is missing**
1. Hoppd says so, gives no incomplete file, and offers to try again.

**4b. The file can't be saved, for example because the device is full**
1. Hoppd says so and offers to try again.

## Postconditions
- **Success:** the User has a file with everything in R-ACC-48. Nothing in Hoppd has changed.
- **Failure:** the User has no file, and nothing in Hoppd has changed.

## Links
- **Rules:** R-ACC-47 to R-ACC-50
- **Stories:** US-ACC-13
- [Accounts spec](../README.md)
