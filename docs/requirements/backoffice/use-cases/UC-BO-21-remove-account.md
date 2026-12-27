# UC-BO-21: Remove an account

- **Primary actor:** Admin
- **Goal:** Take someone who abuses Hoppd out of it.
- **Preconditions:** The Admin is signed in and knows the User's username.
- **Trigger:** The Admin chooses to remove an account.

## Main flow
1. The Backoffice asks for the username.
2. The Admin types all of it.
3. The Backoffice shows the username and avatar, what will be deleted and what will stay, and that it can't be undone.
4. The Admin gives a reason and types the username again to confirm.
5. The Backoffice checks that it is still the same account and username.
6. The Backoffice removes the account as set out in R-ACC-53, passes on what is shared, and notifies the new owners.
7. The Backoffice confirms that the account is gone. The User's devices lose access within an hour.

## Alternative flows

**1a. The Admin came from a submission or a reported review**
1. The Backoffice fills in the username. Continue at step 3.

**4a. The Admin changes their mind**
1. Nothing is removed.

## Exception flows

**3a. No User has that username**
1. The Backoffice says so. This includes Admin accounts and unfinished ones. Continue at step 2.

**4b. The reason is missing or contains the username, or the username typed doesn't match**
1. The Admin can't confirm until it is corrected. Upper and lower case don't matter.

**5a. The User changed their username or deleted their account in the meantime**
1. The Backoffice removes nothing and says so. Continue at step 1.

**6a. Something fails**
1. The Backoffice removes nothing, says so and offers to try again.

## Postconditions
- **Success:** the account and its personal data are gone, and what stays has no name. The history has the date, the Admin and the reason. The person can sign up again.
- **Failure:** the account and all its data are as they were.

## Links
- **Rules:** R-BO-46 to R-BO-48, R-BO-51, R-ACC-28, R-ACC-53 to R-ACC-57
- **Stories:** US-BO-12
- [Backoffice spec](../README.md)
