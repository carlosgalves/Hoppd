# UC-COL-09: Share a collection's link

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Show a collection to someone, inside or outside Hoppd.
- **Preconditions:** The visitor has opened a collection they may see ([UC-COL-01](UC-COL-01-view-collection.md)).
- **Trigger:** The visitor chooses to share it.

## Main flow
1. Hoppd gives the collection's link and says who can open it.
2. The visitor copies it, or sends it with another app on their device.
3. The recipient opens the link.
4. Hoppd shows them the collection ([UC-COL-01](UC-COL-01-view-collection.md)).

## Alternative flows

**1a. The collection is friends only**
1. Hoppd says that only the owner's friends and the members can open the link, once signed in.

**1b. The collection is private**
1. Hoppd says that only the owner and members can open the link.
2. If the visitor owns the collection, Hoppd offers to change who sees it ([UC-COL-05](UC-COL-05-change-visibility.md)). If it is a custom one and they may invite, Hoppd also offers to invite a friend ([UC-COL-10](UC-COL-10-invite-friend.md)).

**2a. The visitor changes their mind**
1. Nothing is sent.

## Exception flows

**4a. The recipient may not see the collection, or it was deleted**
1. Hoppd says it isn't available, with the same message in both cases.

## Postconditions
- **Success:** the recipient sees the collection, if its visibility allows it. Sharing never changes the visibility.
- **Failure:** nothing about the collection is revealed.

## Links
- **Rules:** R-COL-17 to R-COL-19, R-COL-22, R-COL-23
- **Stories:** US-COL-06, US-COL-07
- [Collections spec](../README.md)
