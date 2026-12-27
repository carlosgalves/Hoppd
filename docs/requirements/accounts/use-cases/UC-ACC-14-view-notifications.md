# UC-ACC-14: View my notifications

- **Primary actor:** User
- **Goal:** See what happened since they last looked.
- **Preconditions:** The User is signed in.
- **Trigger:** The User opens their notifications, or taps a push notification.

## Main flow
1. Hoppd lists the notifications, newest first, with unread ones marked.
2. The User opens one.
3. Hoppd marks it as read and opens what it is about.

## Alternative flows

**1a. The User tapped a push notification**
1. Hoppd continues at step 3 with that notification.

**1b. There are no notifications**
1. Hoppd says so.

**2a. The User marks all as read**
1. Hoppd removes every unread mark.

## Exception flows

**3a. What it is about is gone**
1. Hoppd says that it is no longer available, without saying why, and marks the notification as read.

**1c. The User tapped a push notification but is signed out, or signed in to another account**
1. Hoppd shows nothing about it, and offers to sign in.

## Postconditions
- **Success:** the opened notifications are marked as read on all the User's devices.
- **Failure:** the notifications are unchanged.

## Links
- **Rules:** R-ACC-43, R-ACC-44, R-SOC-37, R-CAT-40
- **Stories:** US-ACC-12
- [Accounts spec](../README.md)
