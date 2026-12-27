# UC-ACC-13: Choose push notifications

- **Primary actor:** User
- **Goal:** Get only the push notifications they want, on the devices they want.
- **Preconditions:** The User is signed in.
- **Trigger:** The User signs up or in on a device for the first time, or opens the notification settings.

## Main flow
1. After the first sign-up or sign-in on this device, Hoppd says what push notifications are for and asks to send them.
2. The User agrees.
3. The device asks for permission.
4. The User allows it.
5. Hoppd turns push on for this device, with the switches the User has on. For a new User, that is all five.
6. Later, the User opens the notification settings. Hoppd shows whether push is on for this device and the five switches (R-CAT-40), and says that everything is always listed in the app.
7. The User turns off the switches they don't want.
8. Hoppd saves each choice at once, for all their devices.

## Alternative flows

**2a. The User doesn't agree**
1. Push stays off on this device, and Hoppd doesn't ask again. They can turn it on in Settings.

**6a. Push is off, and the User turns it on for this device**
1. Continue at step 3.

**7a. The User turns push off for this device**
1. Hoppd stops push on it. The switches and other devices are unchanged.

**3a. The device already gave permission**
1. Continue at step 5.

## Exception flows

**4a. The User refuses, or had refused before**
1. Hoppd leaves push off and doesn't ask again. Settings says how to allow it in the device's or browser's settings.

**1a. The browser doesn't support push**
1. Hoppd doesn't ask. The settings say that push isn't available, and that notifications are still listed in the app.

**8a. A choice can't be saved**
1. Hoppd says so and shows the switch as it was.

## Postconditions
- **Success:** push notifications arrive only on devices where push is on, and only for types whose switch is on.
- **Failure:** the choices are unchanged. Notifications in the app are never affected.

## Links
- **Rules:** R-ACC-42, R-ACC-43, R-CAT-40, R-CAT-41
- **Stories:** US-ACC-12
- [Accounts spec](../README.md)
