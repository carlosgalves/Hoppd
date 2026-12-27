# Friendships and visibility (`SOC`)

Status: Accepted on 2026-12-24

How Users find each other, become friends, share beers and decide who sees their profile. Supports BO-1 and BO-2 in the [vision](../vision-and-scope.md). Terms follow the [glossary](../../../GLOSSARY.md).

**Covered elsewhere:**
- Editing a username, avatar, bio or country, and deleting an account: [accounts spec](../accounts/README.md).
- Which ratings and reviews are shown by name, friends' averages, and likes: [ratings spec](../ratings/README.md), R-RAT-06, R-RAT-24 to R-RAT-26 and R-RAT-35 to R-RAT-38.
- Collections, their own visibility and inviting friends to them: [collections spec](../collections/README.md).
- Inviting friends to a Shelf: [shelves spec](../shelves/README.md).
- Catalog filters and notification settings: [Catalog spec](../catalog/README.md).

## Data

| Item | Holds |
|---|---|
| Profile visibility | Public, friends only or private. One per User. |
| Friend request | Sender, receiver and date sent |
| Friendship | Two different Users and the date it began |
| Invite link | One per User, also shown as a QR code |

Not included: an activity feed, following without friendship, private messages, sending or recommending a beer to a friend inside Hoppd, friend suggestions, contact import, groups of friends, blocking other Users, and reporting a profile.

Blocking was removed on 2026-12-25. Its IDs (UC-SOC-12, UC-SOC-13, US-SOC-09, R-SOC-25 to R-SOC-30, and some criteria) are retired and not used again.

## Rules

### Profile visibility
- **R-SOC-01** Each profile is public, friends only or private. New profiles are friends only. The User can change this at any time.
- **R-SOC-02** Who sees the full profile depends on its visibility:

  | Viewer | Public | Friends only | Private |
  |---|:---:|:---:|:---:|
  | The User | ✓ | ✓ | ✓ |
  | A friend | ✓ | ✓ | |
  | Another User | ✓ | | |
  | Someone without an account | ✓ | | |

- **R-SOC-03** The full profile shows the username, avatar, bio, country, each of the favourite beers (R-COL-40), ratings and reviews of verified beers (newest added first), Rated Beers, the Wishlist, and the custom collections the viewer may see.
- **R-SOC-04** Anyone else sees only the username, the avatar and the custom collections they may see (R-COL-21). Hoppd says that the rest is hidden, but not whether the profile is friends only or private.
- **R-SOC-05** A change of visibility applies at once to the profile, existing ratings and reviews (R-RAT-25), and built-in collections (R-COL-17). Custom collections keep their own visibility.
- **R-SOC-06** A private profile keeps its friendships. The User still sees their friends' profiles, and can send and receive friend requests.
- **R-SOC-07** Friends' averages and the Catalog's friend filters ("rated by friends", "friends' favourites") use only friends whose profile is public or friends only. All scores still count, unnamed, in everyone's averages (R-RAT-24).
- **R-SOC-08** Each profile has one link, which stays the same when the username changes. Knowing it gives no extra access.

### Finding people
- **R-SOC-09** Signed-in Users can search for other Users by any part of the username, from 2 characters, ignoring case and accents. Profiles of every visibility are found. People without an account can't search for Users.
- **R-SOC-10** An exact match comes first, then friends, then everyone else, each group by username. The User themself and Admins are never found.

### Friend requests
- **R-SOC-11** A User can send a friend request to any other User who isn't already a friend. A request has no message.
- **R-SOC-12** Two Users can have at most one open request between them, in either direction. Someone who tries to add a person who already asked them is offered to accept that request instead.
- **R-SOC-13** The sender can cancel an open request. The receiver can accept or decline it. Each of these closes the request, and Hoppd doesn't keep closed requests.
- **R-SOC-14** Accepting makes the two friends at once. Two Users can be friends only once.
- **R-SOC-15** After a request is declined or cancelled, either person can send a new one. The sender isn't told that it was declined; it only disappears from their sent requests.
- **R-SOC-16** Requests don't expire. An open request gives neither person any extra access.

### Friends
- **R-SOC-17** Only the User sees their own list of friends and how many they have.
- **R-SOC-18** Either friend can end the friendship at any time, without the other's agreement. The other isn't told.
- **R-SOC-19** Ending a friendship:
  - takes away at once the access that depended on it
  - ends open collection invitations between the two (R-COL-28)
  - keeps likes (R-RAT-38), and shared collections and Shelves

### Invite link
- **R-SOC-20** Each User has one invite link. It doesn't expire and any number of people can use it. The QR code holds the same link.
- **R-SOC-21** Opening the link shows its owner's username and avatar. A signed-in User who confirms becomes a friend at once, whatever the owner's visibility. Someone without an account can sign up first and then confirm.
- **R-SOC-22** If there is an open request between the two, confirming settles it as accepted.
- **R-SOC-23** The owner can reset the link at any time. The old link and QR code stop working at once; friendships made through them stay.
- **R-SOC-24** A link that was reset or belongs to a deleted account gives the same message: it isn't valid.

### Sharing a beer
- **R-SOC-31** Every verified beer has an option in its menu to share it outside Hoppd, for example by WhatsApp or email. Anyone can use it, with or without an account. Pending and rejected beers can't be shared, not even by their submitter.
- **R-SOC-32** What is shared is a **share card** and a link. The card is an image with the beer's display name, image, breweries, style or family, ABV, country and overall rating, in the language the sharer uses Hoppd in. The rating is everyone's overall average (R-RAT-04) at the time of sharing, and the card doesn't change afterwards. Details the beer doesn't have, including a rating, are left out. The card says nothing about the person who shares it.
- **R-SOC-33** The link opens the beer in Hoppd for everyone, with or without an account (R-CAT-14). If the beer is later merged into another, the link opens the surviving one (R-CAT-26).
- **R-SOC-34** The person chooses the app and who receives the card outside Hoppd. Hoppd doesn't know who received it, keeps no record and notifies nobody.

### Notifications
- **R-SOC-35** A User is notified when they:
  - receive a friend request
  - have a request accepted
  - gain a friend through their invite link
- **R-SOC-36** Nobody is notified of a declined or cancelled request, or an ended friendship.
- **R-SOC-37** A notification about something that has since gone says that it is no longer available, without saying why.

Notifications follow R-CAT-40 and R-CAT-41.

## State diagram

### Two Users

```mermaid
stateDiagram-v2
    state "Not connected" as None
    [*] --> None
    None --> Requested: One sends a request
    Requested --> None: Sender cancels or receiver declines
    Requested --> Friends: Receiver accepts, or an invite link is confirmed
    None --> Friends: Invite link is confirmed
    Friends --> None: Either ends the friendship
```

Deleting either account ends every state.

## User stories

"Visitor" means anyone, with or without an account.

### US-SOC-01: Find someone I know
As a User, I want to search for people by username, so that I can add the friends I drink with.

- **01.1** Given a User called "ana_porto", when I search for "PORTO", then they are in the results.
- **01.2** Given a User with a private profile, when I search for their username, then I find them and see only their username and avatar.
- **01.4** Given a result is already my friend or has an open request with me, when results show, then they are marked as such.
- **01.5** Given I'm not signed in, when I use Hoppd, then I have no option to search for people.

Rules: R-SOC-04, 09, 10 · Use case: [UC-SOC-01](use-cases/UC-SOC-01-find-user.md)

### US-SOC-02: See what someone drinks
As a visitor, I want to open a person's profile, so that I can see which beers they like.

- **02.1** Given a public profile, when I open it without an account, then I see its bio, country, favourite beers, ratings, reviews, Rated Beers and Wishlist.
- **02.2** Given a friends-only profile of someone who isn't my friend, when I open it, then I see their username and avatar, and that the rest is hidden.
- **02.3** Given a friend's profile is private, when I open it, then I see the same as a stranger would, and that we are friends.
- **02.4** Given a private profile with one public custom collection, when I open the profile, then I see that collection.
- **02.6** Given a User changed their username, when I open an old link to their profile, then it still opens.

Rules: R-SOC-02 to R-SOC-04, 08 · Use case: [UC-SOC-02](use-cases/UC-SOC-02-view-profile.md)

### US-SOC-03: Decide who sees my profile
As a User, I want to choose who sees my profile, so that I share what I drink only with the people I want.

- **03.1** Given I just signed up, when I look at my visibility, then it is friends only.
- **03.2** Given my profile is public, when I make it friends only, then a stranger can no longer see my earlier reviews or my Wishlist.
- **03.3** Given I rated a beer 4 and a friend sees a friends' average that includes it, when I make my profile private, then my score leaves their friends' average and still counts in everyone's average.
- **03.4** Given my profile is private, when I open a friend's friends-only profile, then I still see it in full.
- **03.5** Given I have a public custom collection, when I make my profile private, then I'm told that the collection stays public, and it does.

Rules: R-SOC-01, 02, 05 to 07 · Use case: [UC-SOC-03](use-cases/UC-SOC-03-change-visibility.md)

### US-SOC-04: Ask someone to be friends
As a User, I want to send a friend request, so that we can share our beers once the other person agrees.

- **04.1** Given a User who isn't my friend, when I send a request, then they are notified, and I see it among my sent requests.
- **04.2** Given I sent a request that is still open, when I open that person's profile, then I can cancel it but not send another.
- **04.3** Given someone already sent me a request, when I open their profile, then I'm offered to accept or decline it, not to send one.
- **04.4** Given I cancel a request, when the receiver opens its notification, then they are told it is no longer available.
- **04.5** Given my request was declined, when I look at my sent requests, then it isn't there, I got no notification, and I can send a new one.
- **04.6** Given my own profile, when I open it, then I have no option to send a request.

Rules: R-SOC-11 to R-SOC-13, 15, 35 to 37 · Use cases: [UC-SOC-04](use-cases/UC-SOC-04-send-friend-request.md), [UC-SOC-06](use-cases/UC-SOC-06-cancel-friend-request.md)

### US-SOC-05: Answer a friend request
As a User, I want to accept or decline friend requests, so that only people I choose become my friends.

- **05.1** Given an open request, when I accept it, then we are friends at once and the sender is notified.
- **05.2** Given an open request, when I decline it, then we aren't friends and the sender isn't notified.
- **05.3** Given a request from someone with a friends-only profile, when I open their profile before answering, then I see only what a stranger sees.
- **05.4** Given the sender cancelled while I was looking at the request, when I accept it, then I'm told it is no longer available and we aren't friends.

Rules: R-SOC-13, 14, 16, 35, 36 · Use case: [UC-SOC-05](use-cases/UC-SOC-05-answer-friend-request.md)

### US-SOC-06: Keep track of my friends
As a User, I want to see my friends and remove any of them, so that my friends-only content reaches the right people.

- **06.1** Given I have friends and open requests, when I open my friends, then I see my friends by username, and the requests I received and sent.
- **06.2** Given I remove a friend, when they open my friends-only profile, then they no longer see it in full, and they weren't notified.
- **06.3** Given a friend and I share a collection, when I remove them as a friend, then we are both still in the collection.
- **06.4** Given a friend liked my review, when I remove them as a friend, then the like stays.
- **06.5** Given someone opens my public profile, when it shows, then neither my friends nor their number is shown.

Rules: R-SOC-17 to R-SOC-19, 36 · Use cases: [UC-SOC-07](use-cases/UC-SOC-07-view-friends.md), [UC-SOC-08](use-cases/UC-SOC-08-remove-friend.md)

### US-SOC-07: Invite friends with a link
As a User, I want a personal link and QR code, so that friends can add me without searching, even if they are new to Hoppd.

- **07.1** Given I open my invite link, when it shows, then I can copy it, share it or show it as a QR code.
- **07.2** Given two people use my link, when both confirm, then both are my friends and I'm notified of each.
- **07.3** Given I reset my link, when someone opens the old link or QR code, then they are told it isn't valid.
- **07.4** Given someone became my friend through my link, when I reset it, then we are still friends.

Rules: R-SOC-20, 21, 23, 24, 35 · Use cases: [UC-SOC-09](use-cases/UC-SOC-09-share-invite-link.md), [UC-SOC-11](use-cases/UC-SOC-11-reset-invite-link.md)

### US-SOC-08: Accept a friend's invite link
As a visitor, I want to open a friend's invite link, so that we become friends without a separate request.

- **08.1** Given I'm signed in, when I open a friend's link, then I see their username and avatar, and we become friends only when I confirm.
- **08.2** Given I have no account, when I open the link and sign up, then I'm asked to confirm the friendship without opening the link again.
- **08.3** Given I sent the link's owner a request that is still open, when I confirm, then we are friends and the request is no longer open.
- **08.4** Given I open my own link, when it shows, then I'm told it is mine and nothing changes.

Rules: R-SOC-20 to R-SOC-22, 24 · Use case: [UC-SOC-10](use-cases/UC-SOC-10-accept-invite-link.md)

### US-SOC-10: Share a beer
As a visitor, I want to share a beer through the apps I already use, so that I can show it to anyone, even if they don't use Hoppd.

- **10.1** Given a verified beer, when I open its menu, then there is an option to share it, whether or not I'm signed in.
- **10.2** Given a verified beer, when I share it to WhatsApp or email, then that app gets the share card and the link.
- **10.3** Given I shared a verified beer, when someone without an account opens the link, then the beer opens in Hoppd.
- **10.4** Given a beer without an image, a style or any ratings, when I share it, then the card shows its family and has no empty spaces for what is missing.
- **10.5** Given my own pending or rejected beer, when I open its menu, then there is no option to share it.
- **10.6** Given I rated the beer, when I share it, then neither the card nor the link shows my name or my rating.
- **10.7** Given my browser can't share to other apps, when I choose to share, then I can copy the link or save the card.
- **10.8** Given a beer's overall average is 4.08 when I share it, when the average later changes, then the card I shared still shows 4.08, and the link shows the new average.

Rules: R-SOC-31 to R-SOC-34 · Use case: [UC-SOC-14](use-cases/UC-SOC-14-share-beer.md)

## Use cases

![Social use case diagram](../use-case-diagrams/social.svg)

How to read it: [requirements overview](../overview.md#reading-the-diagrams).

| ID | Name | Primary actor |
|---|---|---|
| [UC-SOC-01](use-cases/UC-SOC-01-find-user.md) | Find a User | User |
| [UC-SOC-02](use-cases/UC-SOC-02-view-profile.md) | View a profile | Visitor |
| [UC-SOC-03](use-cases/UC-SOC-03-change-visibility.md) | Change who sees my profile | User |
| [UC-SOC-04](use-cases/UC-SOC-04-send-friend-request.md) | Send a friend request | User |
| [UC-SOC-05](use-cases/UC-SOC-05-answer-friend-request.md) | Answer a friend request | User |
| [UC-SOC-06](use-cases/UC-SOC-06-cancel-friend-request.md) | Cancel a friend request | User |
| [UC-SOC-07](use-cases/UC-SOC-07-view-friends.md) | View my friends and requests | User |
| [UC-SOC-08](use-cases/UC-SOC-08-remove-friend.md) | Remove a friend | User |
| [UC-SOC-09](use-cases/UC-SOC-09-share-invite-link.md) | Share my invite link | User |
| [UC-SOC-10](use-cases/UC-SOC-10-accept-invite-link.md) | Accept an invite link | Visitor |
| [UC-SOC-11](use-cases/UC-SOC-11-reset-invite-link.md) | Reset my invite link | User |
| [UC-SOC-14](use-cases/UC-SOC-14-share-beer.md) | Share a beer | Visitor |

**In every use case,** if something that needs a connection fails, Hoppd says so, keeps what the person entered and offers to try again. What works offline on Android, and how changes made there are sent later, is in [ADR 0009](../../adr/0009-offline-first-and-realtime.md).

## Privacy
- **Export:** only the User's profile information (username, avatar, bio and country) and its visibility. Friends, friend requests and the invite link are not exported.
- **Account deletion:** deletes the User's friendships, friend requests and invite link.

## References
- [ADR 0007: public instance](../../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0008: documentation strategy](../../adr/0008-documentation-strategy.md)
- [Catalog spec](../catalog/README.md), [ratings spec](../ratings/README.md), [collections spec](../collections/README.md), [shelves spec](../shelves/README.md) and [accounts spec](../accounts/README.md)
- Old use cases and domain constraints (C25 to C27, C33 to C36, C39, C46, C54, C74), not published
