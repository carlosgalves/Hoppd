# UC-SOC-10: Accept an invite link

- **Primary actor:** Visitor (with or without an account)
- **Goal:** Become friends with the person who shared the link.
- **Preconditions:** The visitor has an invite link or its QR code.
- **Trigger:** The visitor opens the link or scans the code.

## Main flow
1. Hoppd checks the link.
2. Hoppd shows its owner's username and avatar, and asks whether to become friends.
3. The User confirms.
4. Hoppd checks the link again.
5. Hoppd makes the two friends, notifies the link's owner and opens the owner's profile.

## Alternative flows

**2a. The visitor isn't signed in**
1. Hoppd shows the owner's username and avatar, and asks the visitor to sign in or sign up ([accounts spec](../../accounts/README.md)).
2. The visitor does, and Hoppd goes back to step 1 with the same link.

**2b. It is the User's own link**
1. Hoppd says so and offers to share it ([UC-SOC-09](UC-SOC-09-share-invite-link.md)). The use case ends.

**2c. The two are already friends**
1. Hoppd says so and offers to open the profile. The use case ends.

**3a. The User doesn't confirm**
1. Nothing changes, and the link's owner isn't told.

**5a. There is an open friend request between the two**
1. Hoppd settles it as accepted, so that it is no longer open. The link's owner gets one notification, not two.

## Exception flows

**1a. The link was reset, or its owner deleted their account**
1. Hoppd says that the link isn't valid, with the same message in both cases. The use case ends.

**4a. The link stopped being valid in the meantime**
1. Hoppd says that the link isn't valid and changes nothing.

## Postconditions
- **Success:** the two are friends, and the link still works for others.
- **Failure:** no friendship is made, and the link's owner isn't notified.

## User flow

```mermaid
flowchart TD
    Open[Open link or scan QR code] --> Valid{Valid?}
    Valid -->|No| Invalid[Link isn't valid]
    Valid -->|Yes| Signed{Signed in?}
    Signed -->|No| Account[See who invited you, sign in or sign up]
    Account --> Valid
    Signed -->|Yes| Who{Whose link?}
    Who -->|My own| Own[Offer to share it]
    Who -->|A friend's| Already[Already friends]
    Who -->|Someone else's| Confirm{Become friends?}
    Confirm -->|No| Nothing[Nothing changes]
    Confirm -->|Yes| Friends[Friends: open their profile]
```

## Links
- **Rules:** R-SOC-14, R-SOC-20 to R-SOC-22, R-SOC-24, R-SOC-35, R-CAT-40
- **Stories:** US-SOC-08
- [Social spec](../README.md)
