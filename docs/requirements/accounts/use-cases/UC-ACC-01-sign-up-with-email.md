# UC-ACC-01: Sign up with email

- **Primary actor:** Visitor (without an account)
- **Goal:** Have an account that works with an email address and a password.
- **Preconditions:** The visitor isn't signed in.
- **Trigger:** The visitor chooses to sign up, or does something that needs an account.

## Main flow
1. Hoppd asks for an email address, a password, a username and a declaration that the visitor is 18 or older. It links the privacy policy and offers Google instead.
2. The visitor fills these in. Hoppd says whether the username is free and the password long enough.
3. The visitor signs up. In the web app, they pass a CAPTCHA first.
4. Hoppd checks everything again, creates the account with its profile, signs the User in and sends a code to verify the address, which can be entered now or later ([UC-ACC-19](UC-ACC-19-verify-email.md)).
5. Hoppd invites the User to link Google, as another way in if they forget the password.
6. The User skips it.
7. Hoppd returns to what the User was doing before.

## Alternative flows

**1a. The visitor prefers Google**
1. Continue with [UC-ACC-02](UC-ACC-02-continue-with-google.md).

**1b. The visitor already has an account**
1. Continue with [UC-ACC-03](UC-ACC-03-sign-in-with-email.md).

**2a. Something is missing or invalid, or the 18+ box isn't ticked**
1. Hoppd says what is needed next to it, and the visitor can't sign up until it is right.

**6a. The User links Google**
1. Continue with [UC-ACC-05](UC-ACC-05-link-google.md), then at step 7.

## Exception flows

**3a. The CAPTCHA fails or doesn't load (web app only)**
1. Hoppd says so and offers to try again, or to continue with Google.

**4a. The email address already has an account**
1. Hoppd says so and offers to sign in ([UC-ACC-03](UC-ACC-03-sign-in-with-email.md)) or get back in ([UC-ACC-04](UC-ACC-04-recover-access.md)).

**4b. Someone took the username in the meantime**
1. Hoppd says so and creates nothing. Continue at step 2, with everything kept. The web app may ask for the CAPTCHA again.

**4c. There were too many attempts**
1. Hoppd says to try again later and creates nothing.

**4d. The email with the code can't be sent**
1. Hoppd creates the account anyway. The User can ask for a code later. Continue at step 5.

## Postconditions
- **Success:** the User has an account and a friends-only profile, and is signed in.
- **Failure:** neither an account nor a profile exists, and the username is still free.

## Links
- **Rules:** R-ACC-01, R-ACC-02, R-ACC-04 to R-ACC-10, R-ACC-17 to R-ACC-19, R-ACC-61, R-ACC-62, R-SOC-01
- **Stories:** US-ACC-01
- [Accounts spec](../README.md)
