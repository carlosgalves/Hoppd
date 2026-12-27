# UC-BO-03: View the overview

- **Primary actor:** Admin
- **Goal:** Know what is waiting and how Hoppd is doing.
- **Preconditions:** The Admin is signed in.
- **Trigger:** The Admin signs in or opens the overview.

## Main flow
1. The Backoffice shows, for each queue, how many entries wait and how long the oldest has waited.
2. The Backoffice shows the totals of Users, verified beers, ratings, personal Shelves and group Shelves.
3. The Admin opens a queue.
4. The Backoffice lists its entries, oldest first.
5. The Admin opens one, and continues with the use case for that queue: [UC-BO-04](UC-BO-04-review-beer.md), [UC-BO-05](UC-BO-05-review-brewery.md), [UC-BO-07](UC-BO-07-decide-suggested-tag.md), [UC-BO-08](UC-BO-08-decide-barcode-link.md) or [UC-BO-09](UC-BO-09-settle-reported-review.md).

## Alternative flows

**1a. Nothing is waiting**
1. The Backoffice says so. Continue at step 2.

**2a. The Admin refreshes the page**
1. Continue at step 1 with the current figures.

## Exception flows

**5a. The entry was settled or removed in the meantime**
1. The Backoffice says so and updates the list. Continue at step 4.

## Postconditions
- **Success:** the Admin knows what is waiting. Nothing has changed.
- **Failure:** nothing changes.

## Links
- **Rules:** R-BO-06 to R-BO-11
- **Stories:** US-BO-02
- [Backoffice spec](../README.md)
