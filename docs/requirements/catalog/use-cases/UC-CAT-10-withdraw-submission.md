# UC-CAT-10: Withdraw a pending submission

- **Primary actor:** User (the submitter)
- **Goal:** Remove a beer or brewery they submitted by mistake.
- **Preconditions:** The User is signed in and has a pending beer or brewery.
- **Trigger:** The User chooses to withdraw it in My submissions ([UC-CAT-09](UC-CAT-09-view-my-submissions.md)).

## Main flow
1. Hoppd explains what will be deleted, including the User's ratings of the beer, and asks them to confirm.
2. The User confirms.
3. Hoppd checks that it is still pending and not in use.
4. Hoppd deletes it and confirms.

## Alternative flows

**2a. The User doesn't confirm**
1. Nothing is deleted.

## Exception flows

**3a. An Admin has verified, rejected or merged it in the meantime**
1. Hoppd deletes nothing and says what happened.

**3b. It is a brewery that one of the User's beers uses**
1. Hoppd deletes nothing and lists those beers, so the User can change or withdraw them first.

**3c. It is a beer that is on a group Shelf**
1. Hoppd deletes nothing and says which Shelf it is on.

## Postconditions
- **Success:** the submission is gone from the Catalog, the User's collections and the Backoffice queue. For a beer, so are the User's ratings and pending barcode links.
- **Failure:** the submission is unchanged.

## Links
- **Rules:** R-CAT-21, R-CAT-25, R-CAT-30
- **Stories:** US-CAT-08
- [Catalog spec](../README.md)
