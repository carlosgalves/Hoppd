# Accounts, privacy and data deletion (`ACC`)

Status: Accepted on 2026-12-24

Added on 2026-12-25: reporting a problem (R-ACC-58 to R-ACC-60). Changed on 2026-12-26: a forgotten password is reset by email (R-ACC-24, R-ACC-25). Changed on 2026-12-27: email addresses can be verified after signing up (R-ACC-61 to R-ACC-63), and changes that couldn't be saved can be settled (R-ACC-64 to R-ACC-67).

How people sign up, sign in and get back into their account, what they can do without one, and how Users manage their profile and settings, take their data with them and delete their account. Supports BO-1 and BO-2 in the [vision](../vision-and-scope.md). Terms follow the [glossary](../../../GLOSSARY.md).

**Covered elsewhere:**
- Who sees a profile, and invite links: [social spec](../social/README.md).
- What sends a notification: each capability's spec. How notifications are delivered: [Catalog spec](../catalog/README.md), R-CAT-40 and R-CAT-41.
- Sending expenses to Splitwise: [shelves spec](../shelves/README.md). Linking the Splitwise account is here.
- Admin sign-in, and an Admin removing an account: [backoffice spec](../backoffice/README.md).
- Accounts moved from the existing app: [migration spec](../../../.scratch/migration/spec.md).
- The decisions behind signing in, and why: [ADR 0007](../../adr/0007-public-instance-auth-privacy-hosting.md).

## Data

### Account

Only the User sees these in Hoppd.

| Field | Required | Notes |
|---|:---:|---|
| Email address | ✓ | See R-ACC-02 and R-ACC-03 |
| Address verified | | When it was verified, if it was (R-ACC-61) |
| Sign-up date | ✓ | |
| 18+ declaration | ✓ | The date the person declared they are 18 or older |
| Password | | Only a hash, kept by Supabase Auth. None if the account uses only Google. |
| Google account | | At most one: its ID and email address |
| Sessions | | One per signed-in device or browser |
| Splitwise account | | At most one |
| Push choices | ✓ | The five switches in R-CAT-40 |

### On the device only

These are never saved in Supabase.

| Field | Required | Notes |
|---|:---:|---|
| Language | ✓ | English or `pt-PT` |
| Theme | ✓ | Light, dark or same as the device |

### Profile

| Field | Required | Notes |
|---|:---:|---|
| Username | ✓ | See R-ACC-05 |
| Avatar | | One image |
| Bio | | Up to 200 characters |
| Country | | From the Catalog's list of countries |
| Visibility | ✓ | See R-SOC-01 |

Not included: changing the email address, sign-in links or codes by email, two-factor authentication, other sign-in providers, a list of signed-in devices, real name, email notifications, a terms-of-use page, suspending an account, and restoring a deleted one.

## Rules

### Accounts
- **R-ACC-01** There are two sign-in methods: email with a password, and Google. An account that starts with email can also have Google. One that starts with Google has only Google.
- **R-ACC-02** An email address, ignoring case, belongs to at most one account. An account works before its address is verified (R-ACC-61).
- **R-ACC-03** The email address can't be changed. Hoppd shows it only to its User, never to other Users or in the Backoffice.
- **R-ACC-04** Nobody becomes a User without a username and a declaration that they are 18 or older. The declaration is a checkbox that starts unticked. Hoppd doesn't ask for a date of birth.
- **R-ACC-05** A username has 5 to 20 characters: letters `a` to `z`, digits, `_` and `.`, starting with a letter or digit. It is unique ignoring case, and is shown as the User typed it. Hoppd says whether it is free while the person types. Some names are reserved (R-ACC-32).
- **R-ACC-06** The privacy policy is linked wherever an account can be created. Anyone can read it without an account.
- **R-ACC-07** Signing up with email creates the account and its profile together, or creates nothing. The new User is signed in at once.

### Verifying the email address
- **R-ACC-61** After signing up with email, Hoppd sends a code to the address. Entering it verifies the address. Until then the account works in full, and Hoppd shows a reminder that doesn't get in the way.
- **R-ACC-62** If the email can't be sent, signing up still succeeds. The User can ask for a new code at any time, within the limits of R-ACC-10. A code works once and expires after an hour, and a new one replaces the earlier one.
- **R-ACC-63** Resetting the password by email, or continuing with a Google account that has the same address, also verifies it. An account started with Google is verified from the start.

### Passwords and abuse
- **R-ACC-08** A password has 8 to 64 characters, with no rule about which kinds. Hoppd states this before the person types and lets them show what they typed.
- **R-ACC-09** Signing up with email in the web app requires passing a CAPTCHA. Nothing else does: not the Android app, signing in, continuing with Google or the Backoffice.
- **R-ACC-10** After too many attempts in a short time, Hoppd refuses further ones for a while and says to try again later.

### Google
- **R-ACC-11** Continuing with Google signs the person in to the account that Google account is linked to. If there is none, R-ACC-14 applies, and otherwise it starts a new account.
- **R-ACC-12** An account started with Google is **unfinished** until the person meets R-ACC-04. Until then they can do only what someone without an account can, and nobody can find them. Hoppd asks them to finish each time they return. They can cancel, which deletes the unfinished account. Hoppd deletes it by itself after 30 days.
- **R-ACC-13** Hoppd takes only the ID and email address from Google. It doesn't use the person's name or picture.
- **R-ACC-14** If the Google account isn't linked but its email address already has an account, Hoppd links the two and signs the person in. The password keeps working. The risk this carries is accepted in [ADR 0007](../../adr/0007-public-instance-auth-privacy-hosting.md).
- **R-ACC-15** A signed-in User can also link one Google account from Settings, even with a different email address. A Google account can be linked to only one Hoppd account. Linking doesn't change the account's email address.
- **R-ACC-16** A User can unlink Google only if the account has a password. If the two addresses match, continuing with that Google account later links it again (R-ACC-14).
- **R-ACC-17** After signing up with email, the User is invited once to link Google, and told that it is another way in if they forget their password. They can skip it, and link Google later from Settings.

### Signing in and staying signed in
- **R-ACC-18** If signing in with email fails, the message is the same whether the address is unknown, the password is wrong or the account has no password. Signing up does say when an address is already used.
- **R-ACC-19** After signing up or in, the person returns to what they were doing, with anything they had entered kept. An invite link, for example, continues at its confirmation (R-SOC-21).
- **R-ACC-20** A User stays signed in on a device until they sign out, their password changes elsewhere or the account is deleted. They can be signed in on any number of devices.
- **R-ACC-21** An Admin account can't sign in to the standard app ([ADR 0006](../../adr/0006-admin-role-and-localhost-backoffice.md)). Hoppd says so only after the right password was entered or its Google account was used.

### Changing and recovering a password
- **R-ACC-22** Changing a password requires the current one. An account that uses only Google has no password and can't add one.
- **R-ACC-23** Changing a password signs the User out everywhere except on the device they used.
- **R-ACC-24** Someone who forgot their password can ask for an email with a link to choose a new one. Hoppd gives the same answer whether or not the address has an account. They can also continue with Google if it is linked, or if its address matches the account's (R-ACC-14).
- **R-ACC-25** The link works once and expires after an hour. The new password follows R-ACC-08 and signs the User out everywhere else, as in R-ACC-23. The only other email Hoppd sends verifies an address (R-ACC-61).

### Signing out
- **R-ACC-26** A User can sign out of the device they are using, or of all devices at once.
- **R-ACC-27** Signing out removes the User's data from the device and stops push notifications to it. Language and theme stay as they were. If there are unsent changes on the device ([ADR 0009](../../adr/0009-offline-first-and-realtime.md)), Hoppd warns first that they will be lost.
- **R-ACC-28** When a User is signed out of *other* devices, or their account is deleted, those devices lose access within an hour, not necessarily at once.

### Without an account
- **R-ACC-29** Someone without an account can see verified beers and breweries with their average ratings, public profiles with their ratings and reviews, and public collections. They can also share a beer (R-SOC-31). Everything else needs an account.
- **R-ACC-30** When a visitor chooses something that needs an account, Hoppd asks them to sign in or sign up, and then R-ACC-19 applies. Filters and sorting that need an account are hidden instead (R-CAT-36).

### A new account
- **R-ACC-31** A new account starts with a friends-only profile (R-SOC-01), the built-in collections (R-COL-01), a personal Shelf and an invite link (R-SOC-20).

### Profile
- **R-ACC-32** A username follows R-ACC-05. Names that suggest an official account, such as "admin" or "hoppd", can't be used, at sign-up or later.
- **R-ACC-33** A username can be changed at any time. The new one appears everywhere at once, and the old one is free for anyone. The profile's link stays the same (R-SOC-08).
- **R-ACC-34** The avatar, bio and country are optional and can be removed. The avatar follows R-CAT-10. Without one, the username's first letter is shown.
- **R-ACC-35** The username and avatar are visible whatever the profile's visibility. The bio and country follow the visibility (R-SOC-02 to R-SOC-04).

### Linking Splitwise
- **R-ACC-36** Linking Splitwise is optional. Hoppd first explains what it stores and sends, and the User must agree.
- **R-ACC-37** Unlinking Splitwise deletes the access Hoppd stored. Expenses already sent stay in Splitwise, and Hoppd can no longer undo them.

### Settings
- **R-ACC-38** Settings cover the language, theme, profile visibility ([UC-SOC-03](../social/use-cases/UC-SOC-03-change-visibility.md)), push notifications, password, linked accounts, data export, account deletion, changes that couldn't be saved (on Android) and reporting a problem.
- **R-ACC-39** The app is in English or `pt-PT`. It starts in `pt-PT` if the device is in any kind of Portuguese, and in English otherwise.
- **R-ACC-40** The theme is light, dark or the same as the device, which is the default.
- **R-ACC-41** Language and theme are saved only on the device, never with the account, and each device has its own. They work the same with or without an account, and signing in or out doesn't change them.

### Notifications
- **R-ACC-42** Hoppd asks for permission to send push notifications the first time a User signs up or in on a device (R-CAT-41). If they allow it, push is on for that device. If not, it is off and Hoppd doesn't ask again there, but the User can turn it on in Settings. The five switches (R-CAT-40) start on and apply to all the User's devices.
- **R-ACC-43** Every notification is listed in the app, newest first, with unread ones marked. In-app notifications can't be turned off (R-CAT-40).
- **R-ACC-44** Opening a notification marks it as read and opens what it is about. If that is gone, R-SOC-37 applies.

### Changes that couldn't be saved
Only on Android, where changes can be saved without a connection and sent later ([ADR 0009](../../adr/0009-offline-first-and-realtime.md#sending-changes)).

- **R-ACC-64** A change that is refused when it is sent goes to a list, "Couldn't be saved", with what it was, when it was made and the reason. Hoppd says so when it happens, and Settings shows how many there are.
- **R-ACC-65** The User can correct a refused change, send it again as it was or discard it. It can be corrected only if what it changes still exists and the User may still change it.
- **R-ACC-66** Changes that depend on a refused one wait with it, and are sent once it is accepted. Discarding it also discards them, after Hoppd lists them and the User confirms.
- **R-ACC-67** A refused change stays on the list until it is accepted or discarded. Signing out counts as discarding it, with the same warning as for unsent changes (R-ACC-27).

### Privacy policy
- **R-ACC-45** The privacy policy, which anyone can read (R-ACC-06), is in English and `pt-PT`. It says:
  - what is stored, where, why and for how long
  - which outside services receive data, and what they receive
  - what stays after an account is deleted
  - how to contact the maintainer
- **R-ACC-46** When the policy changes, each User sees a notice once, the next time they open Hoppd.

### Data export
- **R-ACC-47** A User can export their data at any time. The export is made when they ask and only they can download it.
- **R-ACC-48** It holds what each capability lists for export:

  | From | Included |
  |---|---|
  | Accounts | Email address, sign-in methods, sign-up date, 18+ declaration and push choices |
  | [Social](../social/README.md#privacy) | Profile information and visibility |
  | [Catalog](../catalog/README.md#privacy) | Submitted beers, breweries and barcode links |
  | [Ratings](../ratings/README.md#privacy) | Ratings, reviews, suggested tags and likes given |
  | [Collections](../collections/README.md#privacy) | Collections, memberships and open invitations |
  | [Shelves](../shelves/README.md#privacy) | Shelves, purchases and drinks |

- **R-ACC-49** It never holds passwords, or the keys Hoppd uses to reach Google or Splitwise.
- **R-ACC-50** The export is one ZIP file, with the data as JSON and the User's images beside it.

### Deleting an account
- **R-ACC-51** Deletion happens at once and is permanent. There is no waiting period, and nobody can restore the account.
- **R-ACC-52** Before deleting, Hoppd offers an export, says what goes, what stays and who will own shared collections and Shelves, and asks the User to type their username.
- **R-ACC-53** Deletion has these effects:

  | Data | What happens | Rule |
  |---|---|---|
  | Account, profile, settings and notifications | Deleted | |
  | Friendships, requests and invite link | Deleted | [Social: privacy](../social/README.md#privacy) |
  | Rating scores, vessels and approved tags | Stay, without a name or date | R-RAT-46, R-RAT-47 |
  | Review texts and likes | Deleted | R-RAT-46 |
  | Reports of reviews | Stay without a name until settled | [Ratings: privacy](../ratings/README.md#privacy) |
  | Pending and rejected beers and breweries | Deleted. Those on a group Shelf stay, without their image. | R-CAT-23 |
  | Verified beers and breweries, approved barcodes | Stay, without a name | R-CAT-23 |
  | Collections with members | Pass to the longest-standing member | R-COL-36 |
  | Other collections | Deleted | R-COL-36 |
  | Personal and return Shelves | Deleted | R-SHF-55 |
  | Group Shelves the User owns | Pass to the member the User chooses, or the longest-standing one | R-SHF-41 |
  | Purchases and drinks on group Shelves | Stay, without a name. Notes on purchases the User added are deleted. | R-SHF-55 |
  | Splitwise access | Deleted. Expenses already sent stay in Splitwise. | R-ACC-37 |

- **R-ACC-54** An account is deleted completely or not at all. If something fails, it stays as it was.
- **R-ACC-55** Deletion signs the User out. Their other devices lose access as in R-ACC-28. Their username and email address are free at once, and someone who signs up again starts with an empty account.
- **R-ACC-56** Nobody is told that the account was deleted. New owners are told only that they now own the collection (R-COL-38) or Shelf.
- **R-ACC-57** An account removed by an Admin is deleted with the same effects. The next time the person uses Hoppd, they are told that the account no longer exists.

### Reporting a problem
- **R-ACC-58** Anyone, with or without an account, can report a problem from Settings, and from the message shown after an unexpected error ([ADR 0015](../../adr/0015-error-handling.md)). Hoppd opens an email to the maintainer in the person's own email app. Hoppd itself sends and stores nothing.
- **R-ACC-59** The email starts with the version of Hoppd and of the device's system or browser and, after an error, its reference. It never includes the username, a screenshot or anything else about the person. They see all of it and can change it before sending.
- **R-ACC-60** The maintainer's address is also shown and can be copied, for anyone whose device has no email app.

## State diagram

### An account

```mermaid
stateDiagram-v2
    state "No account" as None
    state "Signed in" as In
    state "Signed out" as Out
    [*] --> None
    None --> In: Signs up with email
    None --> Unfinished: Continues with Google
    Unfinished --> In: Chooses a username and declares 18+
    Unfinished --> None: Cancels, or 30 days pass
    In --> Out: Signs out, or password changed elsewhere
    Out --> In: Signs in
    In --> None: Account deleted
    Out --> None: Account deleted
```

"Signed in" and "Signed out" are per device; the rest applies to the account.

## User stories

"Visitor" means anyone, with or without an account.

### US-ACC-01: Sign up with email
As a visitor, I want to create an account with my email address, so that I can keep my own ratings without needing Google.

- **01.1** Given a free username, an unused address, a valid password and a ticked 18+ box, when I sign up, then I have an account and am signed in, with no email to confirm.
- **01.2** Given I haven't ticked the 18+ box, when the rest is filled in, then I can't sign up.
- **01.3** Given a User called "Ana_Porto", when I type "ana_porto", then I'm told that it is taken before I submit.
- **01.4** Given an address that already has an account, when I sign up with it in different capitals, then I'm told that it is already used, and offered to sign in.
- **01.5** Given a password of 7 characters, when I enter it, then I'm told the minimum is 8 and can't sign up.
- **01.6** Given someone takes my username just before I submit, when I sign up, then no account is made, and everything I entered is kept.
- **01.8** Given I sign up with email, when I use the web app, then I must pass a CAPTCHA, and when I use the Android app, then there is none.
- **01.9** Given a username of 4 characters, when I type it, then I'm told the minimum is 5 and can't sign up.
- **01.7** Given I just signed up with email, when I skip the invitation to link Google, then it doesn't come back, and I can still link Google in Settings.

Rules: R-ACC-02, 04 to 10, 17, 18 · Use case: [UC-ACC-01](use-cases/UC-ACC-01-sign-up-with-email.md)

### US-ACC-02: Use my Google account
As a visitor, I want to continue with Google, so that I don't need another password.

- **02.1** Given my Google account is new to Hoppd, when I continue with it, then I'm asked for a username and to declare that I'm 18 or older before I can use my account.
- **02.2** Given I closed Hoppd before choosing a username, when I return, then I'm asked again, and until then nobody can find me.
- **02.3** Given my unfinished account, when I cancel it, then it is deleted, and continuing with Google later starts again.
- **02.4** Given my Google account is linked, when I continue with it, then I'm signed in with no further questions.
- **02.5** Given an account with a password has my Google address, when I continue with Google, then I'm signed in to that account, Google is now linked, and my password still works.
- **02.6** Given I signed up with Google, when my profile shows, then it has neither my Google name nor my Google picture.

Rules: R-ACC-04 to 06, 11 to 14 · Use case: [UC-ACC-02](use-cases/UC-ACC-02-continue-with-google.md)

### US-ACC-03: Sign in
As a User, I want to sign in and stay signed in, so that my beers are there whenever I open Hoppd.

- **03.1** Given the right address and password, when I sign in, then I return to the page I came from.
- **03.2** Given a wrong password, when I sign in, then I get the same message as for an address with no account.
- **03.3** Given I opened an invite link without being signed in, when I sign in, then I'm asked to confirm the friendship without opening the link again.
- **03.4** Given I'm signed in, when I open Hoppd weeks later, then I'm still signed in.
- **03.5** Given I made too many attempts, when I try again at once, then I'm told to try later, even with the right password.
- **03.6** Given an Admin account, when its right password is entered in the standard app, then it isn't signed in, and the message says that the account works only in the Backoffice.

Rules: R-ACC-10, 18 to 21 · Use case: [UC-ACC-03](use-cases/UC-ACC-03-sign-in-with-email.md)

### US-ACC-04: Get back in
As a User who forgot my password, I want to know how to get back in, so that I don't lose my ratings.

- **04.1** Given I linked Google, when I say I forgot my password, then I can continue with Google and am signed in to the same account.
- **04.2** Given my account has a password, when I enter its address and open the link I receive, then I can choose a new password and sign in with it.
- **04.3** Given I enter an address without an account, when I ask for the email, then I see the same message as for one that has an account.
- **04.4** Given I already used the link, or an hour has passed, when I open it, then I'm told that it no longer works and can ask for another.

Rules: R-ACC-14, 18, 22, 24, 25 · Use case: [UC-ACC-04](use-cases/UC-ACC-04-recover-access.md)

### US-ACC-05: Choose how I sign in
As a User, I want to link or unlink Google, so that I decide how I get into my account.

- **05.1** Given an account with a password, when I link Google, then I can sign in either way and reach the same account.
- **05.2** Given my Google address differs from my account's, when I link Google, then it works, and my account's address stays the same.
- **05.3** Given a Google account linked to another Hoppd account, when I try to link it, then I'm told that it is already in use, and nothing changes.
- **05.4** Given an account without a password, when I look at the Google link, then I can't unlink it, and I'm told that it is my only way to sign in.
- **05.5** Given I unlinked a Google account with a different address from my account's, when I continue with it, then I'm not signed in to my account.
- **05.6** Given I unlinked a Google account with the same address as my account, when I continue with it, then it is linked again and I'm signed in.

Rules: R-ACC-01, 03, 14 to 16 · Use cases: [UC-ACC-05](use-cases/UC-ACC-05-link-google.md), [UC-ACC-06](use-cases/UC-ACC-06-unlink-google.md)

### US-ACC-06: Change my password
As a User, I want to change my password, so that I can keep my account safe.

- **06.1** Given my current password, when I enter it and a valid new one, then only the new one works.
- **06.2** Given a wrong current password, when I try to change it, then I'm told so, and the old one still works.
- **06.3** Given I'm signed in on two devices, when I change my password on one, then I stay signed in there and am signed out of the other within an hour.
- **06.4** Given I signed up with Google, when I open Settings, then there is no option to change or add a password.

Rules: R-ACC-08, 22, 23, 28 · Use case: [UC-ACC-07](use-cases/UC-ACC-07-change-password.md)

### US-ACC-07: Sign out
As a User, I want to sign out, so that nobody else using the device gets into my account.

- **07.1** Given I'm signed in on my phone and a shared computer, when I sign out of the computer, then I'm still signed in on my phone.
- **07.2** Given I signed out, when someone else opens Hoppd on that device, then they see nothing of mine, and it gets none of my push notifications.
- **07.3** Given I lost my phone, when I sign out of all devices from my computer, then the phone loses access within an hour.
- **07.4** Given I recorded a drink without a connection and it hasn't been sent, when I choose to sign out, then I'm warned that it will be lost, and I can stay signed in.

Rules: R-ACC-20, 26 to 28 · Use case: [UC-ACC-08](use-cases/UC-ACC-08-sign-out.md)

### US-ACC-08: Look around first
As a visitor without an account, I want to explore Hoppd, so that I can decide whether to sign up.

- **08.1** Given I'm not signed in, when I open a verified beer, then I see its details, its average ratings and reviews by Users with a public profile.
- **08.2** Given I'm not signed in, when I choose to rate a beer and then sign up, then I come back to rating that beer.
- **08.3** Given I'm not signed in and my phone is in Brazilian Portuguese, when I open Hoppd, then it is in `pt-PT`, and I can change it to English.

Rules: R-ACC-19, 29 to 31, 39, 41 · Use cases: [UC-ACC-01](use-cases/UC-ACC-01-sign-up-with-email.md), [UC-ACC-12](use-cases/UC-ACC-12-change-language-or-theme.md)

### US-ACC-09: Present myself
As a User, I want to edit my username, avatar, bio and country, so that friends recognise me.

- **09.1** Given I change my username, when a friend opens an old link to my profile, then it opens with the new username.
- **09.2** Given I changed my username from "ruicosta" to "rui_costa", when someone else chooses "ruicosta", then they can have it.
- **09.3** Given my username is "ruicosta", when I change it to "RuiCosta", then it is accepted.
- **09.4** Given I choose "hoppd" or a name with a space, when I type it, then I'm told why it can't be used.
- **09.5** Given I add a photo with location data as my avatar, when it is saved, then the location is gone.
- **09.6** Given my profile is private, when a stranger finds it, then they see my username and avatar but not my bio or country.

Rules: R-ACC-05, 32 to 35 · Use case: [UC-ACC-09](use-cases/UC-ACC-09-edit-profile.md)

### US-ACC-10: Connect Splitwise
As a User, I want to link my Splitwise account, so that I can send Shelf expenses there.

- **10.1** Given I choose to link Splitwise, when I haven't agreed to what is stored and sent, then I'm not taken to Splitwise.
- **10.2** Given I refuse access in Splitwise, when I come back, then nothing is linked and the rest of Hoppd works as before.
- **10.3** Given I sent an expense, when I unlink Splitwise, then the expense stays in Splitwise and I'm told beforehand that Hoppd can't undo it afterwards.

Rules: R-ACC-36, 37 · Use cases: [UC-ACC-10](use-cases/UC-ACC-10-link-splitwise.md), [UC-ACC-11](use-cases/UC-ACC-11-unlink-splitwise.md)

### US-ACC-11: Make the app mine
As a visitor, I want to choose the language and theme, so that Hoppd is comfortable to use.

- **11.1** Given my theme is the same as the device, when the device turns dark, then so does Hoppd.
- **11.2** Given I choose English on my phone, when I open Hoppd on my laptop, then the laptop's language hasn't changed.
- **11.3** Given I chose the dark theme without an account, when I sign up, in or out on that device, then the theme is still dark.

Rules: R-ACC-38 to R-ACC-41 · Use case: [UC-ACC-12](use-cases/UC-ACC-12-change-language-or-theme.md)

### US-ACC-12: Hear about what matters
As a User, I want to see my notifications and choose which ones reach my phone, so that I'm informed but not disturbed.

- **12.1** Given I sign up or in on a device for the first time, when I start using Hoppd, then I'm asked to allow push notifications, and allowing it turns push on, with all five switches on.
- **12.2** Given push is on, when I turn off the switch for my reviews and a friend likes one, then I get no push, and the like is in my notifications.
- **12.3** Given I refused permission on a device, when I use Hoppd there again, then I'm not asked again, and Settings shows how to allow it.
- **12.4** Given an unread notification, when I open it, then what it is about opens and it is no longer marked as unread.

Rules: R-ACC-42 to R-ACC-44 · Use cases: [UC-ACC-13](use-cases/UC-ACC-13-choose-push-notifications.md), [UC-ACC-14](use-cases/UC-ACC-14-view-notifications.md)

### US-ACC-13: Know and take my data
As a User, I want to know what Hoppd keeps about me and get a copy, so that my data stays mine.

- **13.1** Given I'm not signed in, when I open the privacy policy, then I can read it in English or `pt-PT`.
- **13.2** Given I have ratings, an avatar and a collection, when I export my data, then all three are in the file.
- **13.3** Given I have friends, when I export my data, then none of them are listed.
- **13.4** Given the privacy policy changed, when I next open Hoppd, then I see a notice, and I don't see it again after closing it.

Rules: R-ACC-06, 45 to 50 · Use cases: [UC-ACC-15](use-cases/UC-ACC-15-export-data.md), [UC-ACC-17](use-cases/UC-ACC-17-read-privacy-policy.md)

### US-ACC-14: Leave Hoppd
As a User, I want to delete my account, so that Hoppd no longer keeps my personal data.

- **14.1** Given I want to delete my account, when I haven't typed my username correctly, then I can't confirm.
- **14.2** Given I rated a beer, when I delete my account, then the beer's averages are the same as before, and nothing shows that the scores were mine.
- **14.3** Given I own a collection with members, when I choose to delete my account, then I'm told who will own it before I confirm.
- **14.4** Given I'm signed in on two devices, when I delete my account on one, then the other loses access within an hour.
- **14.5** Given I deleted my account, when I sign up again with the same email address and username, then it works, and the account is empty.
- **14.6** Given something fails during the deletion, when I open Hoppd again, then my account and all its data are still there.

Rules: R-ACC-28, 51 to 56 · Use case: [UC-ACC-16](use-cases/UC-ACC-16-delete-account.md)

### US-ACC-15: Say that something is wrong
As a visitor, I want to tell the maintainer about a problem, so that it can be fixed.

- **15.1** Given I'm not signed in, when I choose to report a problem in Settings, then an email to the maintainer opens with the version of Hoppd and of my device filled in.
- **15.2** Given an unexpected error showed a reference, when I report it from that message, then the reference is in the email.
- **15.3** Given the email is open, when I read it before sending, then it doesn't contain my username.
- **15.4** Given my device has no email app, when I choose to report a problem, then I can copy the address and the details.

Rules: R-ACC-58 to R-ACC-60 · Use case: [UC-ACC-18](use-cases/UC-ACC-18-report-problem.md)

### US-ACC-16: Show that my address is mine
As a User, I want to verify my email address when it suits me, so that I can use Hoppd at once and nobody else can claim my address.

- **16.1** Given I just signed up with email, when I haven't entered the code, then I can use everything, and a reminder says that my address isn't verified.
- **16.2** Given Hoppd couldn't send the email when I signed up, when I ask for a code the next day, then it arrives and I can verify my address.
- **16.3** Given I asked for a second code, when I enter the first one, then it isn't accepted.
- **16.4** Given my address isn't verified, when I reset my password by email, then it is verified too.

Rules: R-ACC-02, R-ACC-61 to R-ACC-63 · Use case: [UC-ACC-19](use-cases/UC-ACC-19-verify-email.md)

### US-ACC-17: Never lose what I saved
As a User, I want to know when something I saved without a connection couldn't be accepted, so that I can put it right instead of finding it missing.

- **17.1** Given I recorded a drink without a connection and someone else drank the last one first, when my phone connects, then I'm told that the drink couldn't be saved and why.
- **17.2** Given a refused drink, when I correct the number of units and save, then it is sent again and leaves the list.
- **17.3** Given a refused purchase and two drinks recorded from it, when I choose to discard the purchase, then I'm shown the two drinks, and all three go only if I confirm.
- **17.4** Given a refused change, when I close and reopen Hoppd, then it is still on the list.
- **17.5** Given a refused change, when I choose to sign out, then I'm warned that it will be lost.

Rules: R-ACC-27, R-ACC-64 to R-ACC-67 · Use case: [UC-ACC-20](use-cases/UC-ACC-20-settle-refused-changes.md)

## Use cases

![Accounts use case diagram](../use-case-diagrams/accounts.svg)

How to read it: [requirements overview](../overview.md#reading-the-diagrams).

| ID | Name | Primary actor |
|---|---|---|
| [UC-ACC-01](use-cases/UC-ACC-01-sign-up-with-email.md) | Sign up with email | Visitor |
| [UC-ACC-02](use-cases/UC-ACC-02-continue-with-google.md) | Continue with Google | Visitor |
| [UC-ACC-03](use-cases/UC-ACC-03-sign-in-with-email.md) | Sign in with email | Visitor |
| [UC-ACC-04](use-cases/UC-ACC-04-recover-access.md) | Recover account | Visitor |
| [UC-ACC-05](use-cases/UC-ACC-05-link-google.md) | Link Google | User |
| [UC-ACC-06](use-cases/UC-ACC-06-unlink-google.md) | Unlink Google | User |
| [UC-ACC-07](use-cases/UC-ACC-07-change-password.md) | Change my password | User |
| [UC-ACC-08](use-cases/UC-ACC-08-sign-out.md) | Sign out | User |
| [UC-ACC-09](use-cases/UC-ACC-09-edit-profile.md) | Edit my profile | User |
| [UC-ACC-10](use-cases/UC-ACC-10-link-splitwise.md) | Link Splitwise | User |
| [UC-ACC-11](use-cases/UC-ACC-11-unlink-splitwise.md) | Unlink Splitwise | User |
| [UC-ACC-12](use-cases/UC-ACC-12-change-language-or-theme.md) | Change language or theme | Visitor |
| [UC-ACC-13](use-cases/UC-ACC-13-choose-push-notifications.md) | Choose push notifications | User |
| [UC-ACC-14](use-cases/UC-ACC-14-view-notifications.md) | View my notifications | User |
| [UC-ACC-15](use-cases/UC-ACC-15-export-data.md) | Export my data | User |
| [UC-ACC-16](use-cases/UC-ACC-16-delete-account.md) | Delete my account | User |
| [UC-ACC-17](use-cases/UC-ACC-17-read-privacy-policy.md) | Read the privacy policy | Visitor |
| [UC-ACC-18](use-cases/UC-ACC-18-report-problem.md) | Report a problem | Visitor |
| [UC-ACC-19](use-cases/UC-ACC-19-verify-email.md) | Verify my email address | User |
| [UC-ACC-20](use-cases/UC-ACC-20-settle-refused-changes.md) | Settle changes that couldn't be saved | User |

**In every use case,** if something that needs a connection fails, Hoppd says so, keeps what the person entered (except passwords) and offers to try again. What works offline on Android, and how changes made there are sent later, is in [ADR 0009](../../adr/0009-offline-first-and-realtime.md).

## Privacy
- **Export:** see R-ACC-47 to R-ACC-50.
- **Account deletion:** see R-ACC-51 to R-ACC-57. Deleted data can stay in encrypted backups for up to 30 days ([ADR 0013](../../adr/0013-backups.md)), and image files in storage for up to a day ([ADR 0012](../../adr/0012-storage-buckets.md)). The privacy policy must say so.
- **Outside services:** Signing up sends data to Google (Continue with Google) and Cloudflare Turnstile (the web CAPTCHA), so the privacy policy must name both. Gmail sends the emails that verify an address or reset a password, so Google receives the address. Firebase Cloud Messaging delivers push notifications. Sentry receives error reports without personal data ([ADR 0014](../../adr/0014-error-monitoring-with-sentry.md)), and Cloudflare stores the encrypted backups. The policy names them too. Splitwise gets data only from Users who link it. A reported problem arrives as an ordinary email, so the policy also says how long the maintainer keeps those.

## Accepted limits
- **Passwords:** 8 characters is the [lowest Supabase recommends](https://supabase.com/docs/guides/auth/password-security). [NIST](https://pages.nist.gov/800-63-4/sp800-63b.html) asks for 15 when a password is the only factor. Checking for leaked passwords needs Supabase Pro. Very common ones aren't refused either (accepted on 2026-12-26, [security](../../architecture/security.md#accepted-risks)).
- **Sessions** don't expire, because limiting them [needs Supabase Pro](https://supabase.com/docs/guides/auth/sessions).
- **Signing up reveals that an email address is already used.** Hiding it would mean that nobody can use an account before verifying its address.
- **A mistyped email address can't be corrected.** The User has to delete the account and sign up again. Whoever owns the mistyped address could also reset the password. The missing code at least shows them the mistake.
- **Automatic Google linking and the CAPTCHA** carry the risks accepted in [ADR 0007](../../adr/0007-public-instance-auth-privacy-hosting.md).

## Postponed

- **Where do people write to the maintainer?** Postponed on 2026-12-24. The privacy policy, UC-ACC-04 and reporting a problem (R-ACC-58) all need a public contact, so settle it before launch. ➡️ A new email address used only for Hoppd. It can also send Hoppd's emails ([ADR 0007](../../adr/0007-public-instance-auth-privacy-hosting.md)).

## To check while building
- **CAPTCHA:** Supabase's built-in one can't be used for R-ACC-09. Its [source](https://github.com/supabase/auth/blob/master/internal/api/middleware.go) requires it for password sign-in as well as sign-up, from every client, including the Android app and the Backoffice. It has to stay off, and the web sign-up needs its own Turnstile check on the server. Because the Android app signs up without one, a bot that imitates the app gets past it.
- **Automatic linking:** that the password still works after Google is linked by a matching address ([test](../../../.scratch/auth/issues/01-auto-linking-test.md)), and what happens if the account already has a different Google account linked.
- **Verifying an address:** "Confirm email" stays off, so Supabase treats every address as confirmed. Hoppd has to keep its own record, and find a way to send the code through Supabase, or send it itself.
- **Password-reset emails:** what Supabase does for an account that uses only Google, which has no password to reset (R-ACC-22).
- **Supabase settings:** "Require reauthentication when changing password" stays off, because it sends a code that Users can't receive. "Require current password" should be on.
- The server doesn't know each device's language (R-ACC-41), so the device writes the text of its push notifications ([ADR 0021](../../adr/0021-push-notifications.md)). Check how the web's service worker reads the language.
- Browsers may show their permission prompt [only after a click](https://developer.mozilla.org/en-US/docs/Web/API/Notification/requestPermission_static), so on the web Hoppd has to ask with its own message and button first. Android 13 and later also need the User's [permission](https://developer.android.com/develop/ui/views/notifications/notification-permission).

## References
- [ADR 0006: Admin and Backoffice](../../adr/0006-admin-role-and-localhost-backoffice.md), [ADR 0007: public instance](../../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0008: documentation strategy](../../adr/0008-documentation-strategy.md)
- [Catalog spec](../catalog/README.md), [ratings spec](../ratings/README.md), [collections spec](../collections/README.md), [social spec](../social/README.md), [shelves spec](../shelves/README.md) and [backoffice spec](../backoffice/README.md)
- Old use cases and domain constraints (C23, C24, C46), not published
- Supabase: [passwords](https://supabase.com/docs/guides/auth/passwords), [password security](https://supabase.com/docs/guides/auth/password-security), [identities](https://supabase.com/docs/guides/auth/identities), [identity linking](https://supabase.com/docs/guides/auth/auth-identity-linking), [Google sign-in](https://supabase.com/docs/guides/auth/social-login/auth-google), [CAPTCHA](https://supabase.com/docs/guides/auth/auth-captcha), [sessions](https://supabase.com/docs/guides/auth/sessions), [signing out](https://supabase.com/docs/guides/auth/signout), [rate limits](https://supabase.com/docs/guides/auth/rate-limits)
- Supabase Auth source: [CAPTCHA check](https://github.com/supabase/auth/blob/master/internal/api/middleware.go), [automatic linking](https://github.com/supabase/auth/blob/master/internal/models/linking.go)
- [NIST SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b.html)
- [Splitwise API](https://dev.splitwise.com/)
- [GDPR, Regulation (EU) 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj): information (articles 13 and 14), erasure (17) and portability (20)
