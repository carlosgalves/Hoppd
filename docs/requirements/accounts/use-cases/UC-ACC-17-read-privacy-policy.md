# UC-ACC-17: Read the privacy policy

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Know what Hoppd does with their data.
- **Preconditions:** None.
- **Trigger:** The visitor opens the policy from sign-up, Settings, the Splitwise explanation or its link.

## Main flow
1. Hoppd shows the policy in the visitor's language, with the date it last changed.
2. The visitor reads it and goes back.
3. Hoppd shows where they were, with what they had entered.

## Alternative flows

**1a. The visitor wants the other language**
1. Hoppd shows it in that language, without changing the app's language.

**1b. The policy changed since the User last opened Hoppd**
1. Hoppd shows a notice when they open the app, with a link to the policy.
2. The User opens the policy and continues at step 1, or closes the notice. Hoppd doesn't show it again for this change.

## Exception flows

**1c. The policy can't be loaded**
1. Hoppd says so and offers to try again.

## Postconditions
- **Success:** the visitor has seen the current policy.
- **Failure:** nothing has changed.

## Links
- **Rules:** R-ACC-06, R-ACC-36, R-ACC-45, R-ACC-46
- **Stories:** US-ACC-13
- [Accounts spec](../README.md)
