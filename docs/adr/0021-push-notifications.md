# 0021: Push notifications with Firebase Cloud Messaging

- **Status:** Accepted
- **Date:** 2026-12-25
- **Decision owner:** Maintainer

## Context

Every notification is listed in the app, and push also brings it to the device (R-CAT-40). The [vision](../requirements/vision-and-scope.md) and the [accounts spec](../requirements/accounts/README.md) already name Firebase Cloud Messaging (FCM), but no ADR says why or how. Three things limit the design:

- FCM runs on Google's [global infrastructure](https://firebase.google.com/support/privacy), outside the EU guarantee of NFR-07, and its messages are [not end-to-end encrypted](https://firebase.google.com/docs/cloud-messaging/customize-messages/set-message-type).
- The app's language is saved only on the device (R-ACC-41), so the server doesn't know which language to write in.
- A device that signed out gets none of that User's notifications (R-ACC-27), even if it was offline at the time.

## Decision

- **FCM for both Android and the web.** It is [free](https://firebase.google.com/pricing). No other Firebase product is used, including Analytics.
- **A push holds only** the type of notification, the notification's ID and the device's registration ID (below). It never holds usernames, beers, Shelves, reasons or any text.
- **The device writes the text**, in the app's language, from the type alone: "A friend liked your review". Who and what are shown after opening it.
- For that, Hoppd sends [data messages](https://firebase.google.com/docs/cloud-messaging/customize-messages/set-message-type), at [high priority](https://firebase.google.com/docs/cloud-messaging/android-message-priority) on Android. A background handler shows them there, and a service worker does on the web.
- Opening one loads the notification from the server or the device's database, under the normal security rules.
- While the app is on screen, no push is shown. The list in the app updates instead ([0009](0009-offline-first-and-realtime.md)).

### Devices
- Turning push on stores a **registration**: the User, the FCM token, a random registration ID and when it was last confirmed. The device keeps the same random ID.
- **Signing out** deletes the registration on the server and the ID and token on the device. On Android, a push whose ID the device doesn't know is dropped, which covers signing out while offline.
- A token belongs to one account. Registering it for another moves it.
- The app confirms its registration when it opens, at most once a week. One is deleted when FCM says that its [token is no longer valid](https://firebase.google.com/docs/cloud-messaging/manage-tokens), or after 60 days without being confirmed.

### Sending
- The notification and its "to send" row are written in the same transaction as what caused them ([0011](0011-where-server-rules-run.md)). An Edge Function sends it at once, and a scheduled job retries what failed.
- The User's switch for that type (R-CAT-40) is checked on the server just before sending.
- After 24 hours, an unsent push is given up. The notification is still in the app.
- A push sent twice replaces the first one on the device, because both have the same notification ID.
- The key for FCM is a Supabase secret.

## Consequences

- Push texts are vague. The User has to open Hoppd to see who or what it is about.
- Google still learns that a device got a certain type of notification, and when. The privacy policy must say so. Firebase also keeps an [installation ID](https://firebase.google.com/support/privacy) for the device until Hoppd asks to delete it.
- Data messages are less certain to arrive than ones the system shows by itself: Android may delay them, and the app's own code has to run. The list in the app is what counts.
- An older app can receive a type it doesn't know. It shows "You have a new notification".
- Android phones without Google Play services get no push. On iPhone and iPad, web push works only if Hoppd was [added to the Home Screen](https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/), from version 16.4. Where push isn't available, Hoppd says so (UC-ACC-13).
- The service worker is a small piece of JavaScript with its own copy of the texts in both languages. CI checks them against the app's.

## To check while building

- How the web's service worker reads the app's language and registration ID.
- What the web does with a push that arrives after signing out offline. Browsers may require every push to show something, so it may have to be a neutral message.
- How to delete the installation ID when an account is deleted.
- How reliably data messages arrive on phones that restrict background apps.

## Alternatives considered

- **Text with names in the push:** more useful at a glance, but sends Users' names and activity through Google, and shows them on a locked screen.
- **[Localised message keys](https://firebase.google.com/docs/cloud-messaging/customize-messages/localize-messages):** Android shows the text itself, which is more reliable. But it follows the phone's language rather than the app's, isn't documented for the web, and can't drop a push after signing out offline.
- **Saving the language with the registration:** the simplest and most reliable way to send text, but contradicts R-ACC-41 and also can't drop a push after signing out.
- **Standard web push without FCM on the web:** one less use of Google, but a second way of sending to build and maintain.
- **[UnifiedPush](https://unifiedpush.org/) on Android:** avoids Google, but each User would have to install another app.
- **A service such as OneSignal:** another company that handles the data, and it still uses FCM on Android.

## References

- Firebase Cloud Messaging: [message types](https://firebase.google.com/docs/cloud-messaging/customize-messages/set-message-type), [Flutter](https://firebase.google.com/docs/cloud-messaging/flutter/receive), [priority](https://firebase.google.com/docs/cloud-messaging/android-message-priority), [tokens](https://firebase.google.com/docs/cloud-messaging/manage-tokens) and [localisation](https://firebase.google.com/docs/cloud-messaging/customize-messages/localize-messages)
- [Firebase privacy](https://firebase.google.com/support/privacy) and [pricing](https://firebase.google.com/pricing)
- [WebKit: web push on iOS and iPadOS](https://webkit.org/blog/13878/web-push-for-web-apps-on-ios-and-ipados/)
- [Accounts spec](../requirements/accounts/README.md), [UC-ACC-08](../requirements/accounts/use-cases/UC-ACC-08-sign-out.md) and [UC-ACC-13](../requirements/accounts/use-cases/UC-ACC-13-choose-push-notifications.md)
