# UC-COL-05: Change who sees a collection

- **Primary actor:** User (the owner)
- **Goal:** Share a collection with more people, or with fewer.
- **Preconditions:** The User is signed in and owns the collection.
- **Trigger:** The User chooses to change the collection's visibility.

## Main flow
1. Hoppd shows the current choice and what private, friends only and public mean, including that members always see the collection.
2. The User chooses another.
3. Hoppd saves it, applies it at once and confirms.

## Alternative flows

**1a. It is a built-in collection**
1. Hoppd explains that it has the same visibility as the profile, and offers to open the profile's setting ([social spec](../../social/README.md)). The use case ends.

**2a. The User chooses public and their profile isn't public**
1. Hoppd points out that everyone will see the collection, with the User's username, despite the profile's setting, and asks them to confirm.
2. The User confirms and continues at step 3, or doesn't and nothing changes.

**2b. The User keeps the current choice**
1. Nothing changes.

## Exception flows

**3a. The collection was deleted on another device**
1. Hoppd says it isn't available. The use case ends.

## Postconditions
- **Success:** only the people the new visibility allows, and the members, can open the collection. Its link is the same.
- **Failure:** the visibility is unchanged.

## Links
- **Rules:** R-COL-17 to R-COL-19, R-COL-21, R-COL-22, R-COL-31
- **Stories:** US-COL-06
- [Collections spec](../README.md)
