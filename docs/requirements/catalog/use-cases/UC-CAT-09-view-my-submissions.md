# UC-CAT-09: View my submissions

- **Primary actor:** User
- **Goal:** Find out what happened to the beers and breweries they submitted.
- **Preconditions:** The User is signed in.
- **Trigger:** The User opens My submissions or a notification about a submission.

## Main flow
1. Hoppd lists the User's beers and breweries, newest first, each with its status.
2. The User chooses one.
3. Hoppd opens it with its status and, if it was rejected, the reason ([UC-CAT-03](UC-CAT-03-view-beer.md) or [UC-CAT-04](UC-CAT-04-view-brewery.md)).

## Alternative flows

**1a. The User came from a notification**
1. Hoppd opens that beer or brewery directly. If it was merged, Hoppd opens the surviving one.

**1b. The User shows only one status**
1. Hoppd lists only the submissions with that status.

**1c. The User has submitted nothing**
1. Hoppd says so and offers to submit a beer.

**2a. The User chooses to edit or withdraw a submission**
1. Hoppd offers both for each pending submission in the list. Continue with [UC-CAT-08](UC-CAT-08-edit-submission.md) or [UC-CAT-10](UC-CAT-10-withdraw-submission.md).

## Exception flows

**1d. The beer in the notification no longer exists**
1. Hoppd says it isn't available and shows the list.

## Postconditions
- **Success:** the User knows the status of each submission.
- **Failure:** nothing changes.

## Links
- **Rules:** R-CAT-16, R-CAT-19, R-CAT-20, R-CAT-40
- **Stories:** US-CAT-08
- [Catalog spec](../README.md)
