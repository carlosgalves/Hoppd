# UC-ACC-02: Continue with Google

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Sign up or sign in without a Hoppd password.
- **Preconditions:** The visitor isn't signed in and has a Google account.
- **Trigger:** The visitor chooses to continue with Google.

## Main flow
1. Hoppd opens Google's sign-in.
2. The visitor chooses their Google account and agrees.
3. Hoppd finds the account linked to it and signs the User in.
4. Hoppd returns to what the User was doing before.

## Alternative flows

**3a. The Google account is new to Hoppd**
1. Hoppd starts an unfinished account.
2. Hoppd asks for a username and a declaration that the visitor is 18 or older, and links the privacy policy.
3. The visitor fills these in and confirms.
4. Hoppd creates the profile and signs the User in. Continue at step 4.

**3a.3a. The visitor leaves without finishing**
1. They can do only what someone without an account can. When they return, continue at 3a.2. After 30 days, Hoppd deletes the unfinished account.

**3a.3b. The visitor cancels**
1. Hoppd deletes the unfinished account. The use case ends.

**3b. The linked account is unfinished**
1. Continue at 3a.2.

**3c. The Google account isn't linked, but its email address already has an account**
1. Hoppd links Google to that account, signs the User in and says that Google is now linked. The password still works. Continue at step 4.

## Exception flows

**2a. The visitor cancels, or Google fails**
1. Hoppd says that they weren't signed in and offers both sign-in methods again.

**3d. It is an Admin account**
1. Hoppd says that the account works only in the Backoffice and doesn't sign it in.

**3a.4a. Someone took the username in the meantime**
1. Hoppd says so. Continue at 3a.2.

## Postconditions
- **Success:** the User is signed in to the account linked to their Google account.
- **Failure:** nobody is signed in.

## User flow

```mermaid
flowchart TD
    Google[Choose a Google account] --> Linked{Linked to an account?}
    Linked -->|Yes| Finished{Finished?}
    Finished -->|Yes| In[Signed in, back to where they were]
    Linked -->|No| Address{Address already has an account?}
    Address -->|Yes| Link[Google is linked to it]
    Link --> In
    Address -->|No| Finish[Choose a username, declare 18+]
    Finished -->|No| Finish
    Finish -->|Confirms| In
    Finish -->|Cancels| Deleted[Unfinished account deleted]
```

## Links
- **Rules:** R-ACC-04 to R-ACC-06, R-ACC-11 to R-ACC-14, R-ACC-19, R-ACC-21
- **Stories:** US-ACC-02
- [Accounts spec](../README.md)
