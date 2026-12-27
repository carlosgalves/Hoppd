# UC-ACC-12: Change language or theme

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Use Hoppd in the language and colours they prefer.
- **Preconditions:** None.
- **Trigger:** The visitor opens the language or theme setting.

## Main flow
1. Hoppd shows the choices, with the current one marked: English or Portuguese; light, dark or same as the device.
2. The visitor chooses one.
3. Hoppd applies it at once and saves it on this device only.

## Alternative flows

**3a. Something has no Portuguese text**
1. Hoppd shows it as set out in R-CAT-05 and R-CAT-08.

## Exception flows

**3b. The choice can't be saved on the device**
1. Hoppd applies it until the app is closed, and says that it wasn't saved.

## Postconditions
- **Success:** Hoppd uses the chosen language or theme on this device, whoever is signed in. Other devices are unchanged.
- **Failure:** the previous choice returns the next time Hoppd opens.

## Links
- **Rules:** R-ACC-38 to R-ACC-41, R-CAT-05, R-CAT-08
- **Stories:** US-ACC-08, US-ACC-11
- [Accounts spec](../README.md)
