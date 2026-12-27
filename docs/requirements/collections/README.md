# Collections (`COL`)

Status: Accepted on 2026-12-24 (on 2026-12-27 custom collections got an optional image, R-COL-41)

How Users keep, share and build collections of beers, alone or with friends. Supports BO-1 in the [vision](../vision-and-scope.md). Terms follow the [glossary](../../../GLOSSARY.md).

**Covered elsewhere:**
- Adding and deleting ratings, which is what fills Rated Beers: [ratings spec](../ratings/README.md), R-RAT-16 and R-RAT-17.
- Beer status, merging duplicates and notification settings: [Catalog spec](../catalog/README.md).
- Profile visibility, friendships and sharing a beer: [social spec](../social/README.md).
- Shelves, which are not collections: [shelves spec](../shelves/README.md).

## Data

### Collection

| Field | Required | Notes |
|---|:---:|---|
| Kind | ✓ | Rated Beers, Wishlist, Favourites or custom. Can't be changed. |
| Owner | ✓ | One User |
| Name | ✓ | Up to 50 characters. Fixed for built-in collections. |
| Description | | Up to 500 characters. Custom collections only. |
| Image | | Custom collections only (R-COL-41) |
| Visibility | ✓ | Public, friends only or private. Built-in collections use the profile's. |
| Members | | Custom collections only. Any number, each with their own permissions. |

### Beer in a collection

| Field | Required | Notes |
|---|:---:|---|
| Beer | ✓ | Once per collection |
| Date added | ✓ | In Rated Beers, the date of the latest tasting |
| Added by | | Custom collections only. Empty once that person deletes their account. |

Not included: notes on beers, arranging beers by hand, searching or filtering inside a collection, searching for other people's collections, and reporting a collection.

## Rules

### Built-in collections
- **R-COL-01** Every User has one Rated Beers, one Wishlist and one Favourites from the moment they have an account. These can't be renamed, described or deleted, and can't have members.
- **R-COL-02** Rated Beers holds exactly the beers the User has rated. It changes only when ratings are added or deleted, never by hand.
- **R-COL-03** The Wishlist can hold any number of beers, including ones the User has already rated. Rating a beer takes it off the Wishlist (R-RAT-16) but not out of custom collections. Undoing that restores its original date added.
- **R-COL-04** Favourites holds at most 5 beers. Only beers the User has rated can be chosen. A beer leaves it when the User's last rating of it is deleted (R-RAT-17).
- **R-COL-40** Favourites isn't shown as a collection. It is a section of the User's profile with each of its beers, newest added first, for whoever sees the full profile (R-SOC-03). It isn't in lists of collections, and has no page, link or sorting of its own.

### Custom collections
- **R-COL-05** A User can own any number of custom collections, each with any number of beers. An empty one is allowed.
- **R-COL-06** A collection's name is unique among those its owner owns, ignoring case and accents. It can't be the name of a built-in collection in any of the app's languages. Collections the User is only a member of don't count.
- **R-COL-41** A custom collection can have an image. The owner can add, change or remove it, and so can members with permission to edit the name and description. Everyone who may see the collection sees it. Without an image, the collection shows its last three beers. Deleting the collection deletes its image.
- **R-COL-07** Deleting a collection removes it for its members too. The beers and everyone's ratings are unaffected.

### Beers in a collection
- **R-COL-08** A beer appears at most once in a collection.
- **R-COL-09** Verified beers can be added, and so can the User's own pending beers. Rejected beers can't.
- **R-COL-10** A pending beer in a collection is seen and counted only by its submitter. Not even the collection's owner or other members see it. Once verified, it appears to everyone who can see the collection, with its original date added.
- **R-COL-11** When a beer is rejected, it leaves every collection except its submitter's Rated Beers. It doesn't return if it is verified later.
- **R-COL-12** When duplicate beers are merged (R-CAT-26) and a collection has both, the surviving beer stays once, with the earlier date added and the person who added it then. In Rated Beers the date still follows R-COL-15.
- **R-COL-13** In a collection with members, the owner and members see who added each beer, and who the members are. Other viewers see only the owner.

### Sorting
- **R-COL-14** Beers are shown newest added first whenever a collection is opened. The viewer can choose another order from the table, in either direction. Nobody can arrange beers by hand.

  | Sort by | Available in |
  |---|---|
  | Date added | All |
  | Name | All |
  | Average rating | All |
  | ABV | All |
  | Owner's overall, aroma, taste or aftertaste score | Rated Beers |

- **R-COL-15** The date added in Rated Beers is the date of the latest tasting. Beers tasted on the same date are ordered by when the rating was added.
- **R-COL-16** "Average rating" is everyone's overall average (R-RAT-04). The owner's scores are their own ratings for the beer (R-RAT-03). In either direction, beers without a score come last, and ties are sorted by name.

### Visibility and links
- **R-COL-17** Built-in collections always have the profile's visibility, and change with it at once.
- **R-COL-18** Each custom collection has its own visibility, private by default. It doesn't depend on the profile's: a public collection on a private profile is visible to everyone.
- **R-COL-19** The owner and members always see the collection. Who else does depends on its visibility:

  | Visibility | Who else sees it |
  |---|---|
  | Private | Nobody |
  | Friends only | The owner's friends. Members' friends don't. |
  | Public | Everyone, with or without an account |

- **R-COL-21** The owner's profile shows the collections the viewer may see, even if the rest of the profile is hidden from them. A collection never appears on the profiles of its other members.
- **R-COL-22** Every collection except Favourites has one link, which stays the same if the collection is renamed or its visibility changes. It opens only for people who may see the collection, so knowing the link gives no extra access.
- **R-COL-23** Someone who opens a collection they may not see gets the same message as if it didn't exist.

### Members and invitations
- **R-COL-24** The owner, and members with permission to invite, can invite their own friends to a custom collection. An invited person becomes a member only by accepting.
- **R-COL-25** A person can have one open invitation per collection. Someone who declined, let it expire, left or was removed can be invited again.
- **R-COL-27** Before answering, the invited person sees the collection's name, description, owner and members, and who invited them. They see its beers only if its visibility already allows it.
- **R-COL-28** The person who sent an invitation, or the owner, can cancel it. It expires 7 days after it was sent. It also ends if, before it is answered:
  - the two are no longer friends
  - the sender may no longer invite, or is no longer in the collection
  - the collection is deleted
- **R-COL-29** Members can leave at any time. The beers they added stay, still with their name, and so do those of a member the owner removes.
- **R-COL-30** Ending a friendship removes nobody from a collection.

### Permissions
- **R-COL-31** Each member has four permissions, all off by default. The owner can do everything.

  | Action | Owner | Member |
  |---|:---:|:---:|
  | See the collection, its members and who added each beer | ✓ | ✓ |
  | Remove beers they added themselves | ✓ | ✓ |
  | Leave | By handing it over | ✓ |
  | Add beers | ✓ | With permission |
  | Remove any beer | ✓ | With permission |
  | Edit the name and description | ✓ | With permission |
  | Invite their friends | ✓ | With permission |
  | Change visibility | ✓ | |
  | Change permissions | ✓ | |
  | Remove members | ✓ | |
  | Hand over the collection | ✓ | |
  | Delete the collection | ✓ | |

- **R-COL-32** A member can always remove beers they added themselves, even without permission to remove or add beers.
- **R-COL-33** The owner can choose the new member's permissions when inviting. Someone invited by a member starts with none. Permissions aren't kept if a person leaves or is removed and joins again.
- **R-COL-34** Changes to permissions and membership apply at once. An action that is no longer allowed isn't saved.

### Changing owner
- **R-COL-35** The owner can leave a collection only by handing it over to a member of their choice. Without members, they can only keep it or delete it.
- **R-COL-36** When the owner's account is deleted, the member who has belonged longest becomes the owner. If there are no members, the collection is deleted, even if invitations are open.
- **R-COL-37** When ownership changes:
  - A friends-only collection becomes private, because the new owner has different friends. Public and private ones stay as they are.
  - If the new owner already has a collection with that name, a number is added to it.
  - The other members keep their permissions.

### Notifications
- **R-COL-38** A User is notified when they are invited to a collection, when they become its owner, and when a beer is removed from a collection they own or are a member of (R-COL-39). Nothing else in this spec sends a notification, including answered or expired invitations, removed members, changed permissions and added beers.
- **R-COL-39** Whenever someone removes a beer from a collection with members, the owner and every member except the person who removed it are told which beer, from which collection and by whom. It doesn't matter who added the beer. The notification is sent once the removal can no longer be undone. Removing a beer that is still pending notifies nobody, because only its submitter could see it (R-COL-10). Beers that leave because they were rejected or merged, or because the collection was deleted, don't count.

Notifications follow R-CAT-40 and R-CAT-41.

## State diagram

### Membership of a collection

```mermaid
stateDiagram-v2
    [*] --> Invited: Owner or permitted member invites a friend
    Invited --> Member: Invited person accepts
    Invited --> [*]: Invited person declines
    Invited --> [*]: Expires after 7 days
    Invited --> [*]: Cancelled, or ended by R-COL-28
    Member --> Owner: Owner hands it over
    Member --> Owner: Owner's account is deleted, longest-standing member
    Member --> [*]: Leaves, is removed or deletes their account
    [*] --> Owner: User creates the collection
    Owner --> [*]: Hands it over or deletes their account
```

Deleting the collection ends every state.

## User stories

"Visitor" means anyone, with or without an account.

### US-COL-01: Look back at what I drank
As a User, I want every beer I rate kept in one place, so that I can look back at what I've tried.

- **01.1** Given I haven't rated a beer, when I rate it, then it is in my Rated Beers without my adding it.
- **01.2** Given I rated beer A with a tasting date of 1 May and again of 10 June, and beer B of 20 May, when I open Rated Beers, then A comes before B.
- **01.3** Given I sort Rated Beers by my taste score, highest first, when it shows, then the beers are in that order, with ties sorted by name.
- **01.4** Given a beer in Rated Beers, when I look for ways to remove it, then I can only delete my ratings of it.
- **01.5** Given my submitted beer was rejected and I rated it, when I open Rated Beers, then I see it there, and nobody else does.

Rules: R-COL-01, 02, 11, 14 to 16 · Use cases: [UC-COL-01](use-cases/UC-COL-01-view-collection.md), [UC-COL-02](use-cases/UC-COL-02-view-my-collections.md), [UC-COL-08](use-cases/UC-COL-08-remove-beer.md)

### US-COL-02: Remember beers to try
As a User, I want to save beers to my Wishlist, so that I remember them when I'm choosing what to drink.

- **02.1** Given a beer isn't on my Wishlist, when I add it, then it is at the top of my Wishlist.
- **02.2** Given I already rated a beer, when I add it to my Wishlist, then it is added.
- **02.3** Given a beer is on my Wishlist and in a custom collection, when I rate it, then it leaves only the Wishlist.
- **02.4** Given a beer left my Wishlist because I rated it, when I undo that, then it is back with its original date added.

Rules: R-COL-03, 08, 09, 14 · Use cases: [UC-COL-07](use-cases/UC-COL-07-add-beer.md), [UC-COL-08](use-cases/UC-COL-08-remove-beer.md)

### US-COL-03: Show my favourites
As a User, I want to pick my five favourite beers, so that friends can see at a glance what I like most.

- **03.1** Given I haven't rated a beer, when I try to add it to Favourites, then it isn't added and I'm offered to rate it first.
- **03.2** Given I have 4 favourites, when I add a beer I rated, then I have 5.
- **03.3** Given I have 5 favourites, when I add another, then I'm asked which one to replace; and if I choose none, nothing changes.
- **03.4** Given a favourite, when I delete my last rating of it, then it leaves Favourites.
- **03.5** Given I have 3 favourites, when a friend opens my profile, then they see each of the 3 beers there, without opening anything.
- **03.6** Given I edit my favourites, when I look for a beer I haven't rated, then it isn't among the ones to choose from.
- **03.7** Given I have favourites, when I open my collections, then Favourites isn't in the list.

Rules: R-COL-01, 04, 40 · Use cases: [UC-COL-16](use-cases/UC-COL-16-choose-favourites.md), [UC-SOC-02](../social/use-cases/UC-SOC-02-view-profile.md)

### US-COL-04: Organise beers my way
As a User, I want to create my own collections, so that I can group beers by an occasion or idea of my own.

- **04.1** Given I create a collection and change nothing but its name, when it is saved, then it is private and empty, and I own it.
- **04.2** Given I own "Verão", when I name another collection "verao", then it isn't saved and I'm told I already use that name.
- **04.3** Given the app is in Portuguese, when I name a collection "Wishlist" or its Portuguese name, then it isn't saved and I'm told the name is taken.
- **04.4** Given I'm a member of a friend's collection called "Porto trip", when I create one with that name, then it is saved.
- **04.5** Given a collection with members, when I choose to delete it, then I'm told that it will disappear for them too; and when I confirm, it does.
- **04.6** Given I delete a collection, when I open a beer that was in it, then the beer and my ratings are unchanged.
- **04.7** Given a built-in collection, when I open it, then I have no option to rename or delete it.
- **04.8** Given a collection of mine with 4 beers and no image, when I see it in my collections, then it shows the last 3 beers added.
- **04.9** Given a collection with an image, when I remove the image, then it shows its last beers again.

Rules: R-COL-01, 05 to 07, 18, 41 · Use cases: [UC-COL-03](use-cases/UC-COL-03-create-collection.md), [UC-COL-04](use-cases/UC-COL-04-edit-collection.md), [UC-COL-06](use-cases/UC-COL-06-delete-collection.md)

### US-COL-05: Fill a collection
As a User, I want to add and remove beers in my collections, so that they stay useful.

- **05.1** Given a beer is already in a collection, when I choose where to add it, then that collection is marked as having it, and I can't add it twice.
- **05.2** Given my pending beer is in my public collection, when someone else opens the collection, then they neither see it nor find it counted.
- **05.3** Given that beer is then verified, when they open the collection again, then they see it.
- **05.4** Given that beer is rejected instead, when I open the collection, then it isn't there.
- **05.5** Given a collection has two beers that are merged, when I open it, then the surviving beer is there once, with the earlier date added.
- **05.6** Given I remove a beer from a custom collection, when I open my other collections, then they are unchanged.

Rules: R-COL-08 to R-COL-12 · Use cases: [UC-COL-07](use-cases/UC-COL-07-add-beer.md), [UC-COL-08](use-cases/UC-COL-08-remove-beer.md)

### US-COL-06: Decide who sees a collection
As a User, I want to choose who can see each collection, so that I share some and keep others to myself.

- **06.1** Given my profile is private, when I make a custom collection public, then someone without an account can open its link.
- **06.2** Given my profile changes from public to friends only, when a stranger opens my Wishlist's link, then they can't see it, and my public custom collections are still visible.
- **06.3** Given a friends-only collection, when a member's friend who isn't mine opens its link, then they can't see it.
- **06.4** Given I make a public collection private, when a former viewer opens its link, then they get the same message as for a collection that doesn't exist; its members still see it.
- **06.5** Given I share a private collection, when I ask for its link, then I'm told that only its members can open it.

Rules: R-COL-17 to R-COL-19, 22, 23 · Use cases: [UC-COL-05](use-cases/UC-COL-05-change-visibility.md), [UC-COL-09](use-cases/UC-COL-09-share-collection.md)

### US-COL-07: Explore someone's collections
As a visitor, I want to see collections other people share, so that I find beers worth trying.

- **07.1** Given a public collection, when I open its link without an account, then I see its name, description, owner and verified beers.
- **07.2** Given a User has one public and one private collection, when I open their profile as a stranger, then I see only the public one and no sign of the other.
- **07.3** Given a collection has members, when I open it and I'm not one of them, then I see neither who they are nor who added each beer.
- **07.5** Given I sort by average rating, lowest first, when the beers show, then those without ratings are last.

Rules: R-COL-10, 13, 14, 16, 19, 21, 23 · Use cases: [UC-COL-01](use-cases/UC-COL-01-view-collection.md), [UC-COL-09](use-cases/UC-COL-09-share-collection.md)

### US-COL-08: Build a collection with friends
As a User, I want to invite friends to a collection, so that we can put it together.

- **08.1** Given I own a custom collection, when I invite a friend, then they are notified, and they aren't a member until they accept.
- **08.2** Given I'm a member with permission to invite, when I invite a friend of mine who isn't the owner's friend, then the invitation is sent, with no permissions.
- **08.3** Given someone already has an open invitation or is a member, when I choose whom to invite, then I can't choose them.
- **08.4** Given I invited a friend, when we stop being friends before they answer, then the invitation is gone.
- **08.5** Given a built-in collection, when I open it, then I have no option to invite anyone.
- **08.6** Given I invited a friend 7 days ago and they haven't answered, when they open the invitation, then it has expired; and I can invite them again.

Rules: R-COL-01, 24, 25, 28, 33, 38 · Use case: [UC-COL-10](use-cases/UC-COL-10-invite-friend.md)

### US-COL-09: Take part in a friend's collection
As a User, I want to join and leave friends' collections, so that I contribute only where I want to.

- **09.1** Given I'm invited to a private collection, when I open the invitation, then I see its name, description, owner, members and who invited me, but not its beers.
- **09.2** Given I accept, when I open my collections, then it is there, marked with its owner's name.
- **09.3** Given I decline, when that is done, then I'm not a member and the person who invited me isn't notified.
- **09.4** Given I may add beers but not remove them, when I look at a beer I added, then I can remove it; when I look at someone else's, I can't.
- **09.5** Given I leave a private collection, when its owner opens it, then the beers I added are there with my name, and I can no longer open it.

Rules: R-COL-13, 24, 27, 29, 31, 32, 38 · Use cases: [UC-COL-11](use-cases/UC-COL-11-answer-invitation.md), [UC-COL-14](use-cases/UC-COL-14-leave-collection.md), [UC-COL-02](use-cases/UC-COL-02-view-my-collections.md), [UC-COL-08](use-cases/UC-COL-08-remove-beer.md)

### US-COL-10: Stay in charge of a shared collection
As the owner of a collection, I want to control what each member can do, so that sharing it doesn't mean losing it.

- **10.1** Given a new member I gave no permissions, when they open the collection, then they can see it but can't add beers, edit it or invite anyone.
- **10.2** Given I take away a member's permission to add beers while they are adding one, when they save, then the beer isn't added and they are told why.
- **10.3** Given I remove a member, when I open the collection, then the beers they added are still there.
- **10.4** Given a member and I stop being friends, when they open the collection, then they are still a member with the same permissions.
- **10.5** Given a member with every permission, when they open the collection, then they still can't change its visibility or permissions, remove members, hand it over or delete it.
- **10.6** Given a collection with an owner and three members, when one member removes a beer, whoever added it, and the removal can no longer be undone, then the owner and the other two members are notified of the beer, the collection and who removed it.
- **10.7** Given I remove a beer and undo it, when that is done, then nobody is notified.
- **10.8** Given I remove my own pending beer, when that is done, then nobody is notified.

Rules: R-COL-29 to R-COL-31, 33, 34, 39 · Use cases: [UC-COL-12](use-cases/UC-COL-12-change-permissions.md), [UC-COL-13](use-cases/UC-COL-13-remove-member.md), [UC-COL-04](use-cases/UC-COL-04-edit-collection.md), [UC-COL-08](use-cases/UC-COL-08-remove-beer.md)

### US-COL-11: Keep a shared collection alive
As someone who shares a collection, I want it to survive its owner leaving, so that what we built together isn't lost.

- **11.1** Given two members joined in March and May, when the owner deletes their account, then the one from March becomes the owner and is notified.
- **11.2** Given a friends-only collection, when its owner changes this way, then it is private.
- **11.3** Given the new owner already has a collection with the same name, when they become the owner, then the one they received has a number added to its name.
- **11.4** Given a collection with no members and one open invitation, when its owner deletes their account, then the collection and the invitation are gone.
- **11.5** Given a person who added beers deletes their account, when I open the collection, then their verified beers are there without a name.
- **11.6** Given I own a collection with members, when I leave it and choose the next owner, then they own it and are notified, and I'm no longer in it.
- **11.7** Given I own a collection without members, when I look for a way to leave it, then I can only delete it.

Rules: R-COL-35 to R-COL-38 · Use cases: [UC-COL-15](use-cases/UC-COL-15-hand-over-collection.md), and deleting an account, in the [accounts spec](../accounts/README.md)

## Use cases

![Collections use case diagram](../use-case-diagrams/collections.svg)

How to read it: [requirements overview](../overview.md#reading-the-diagrams).

| ID | Name | Primary actor |
|---|---|---|
| [UC-COL-01](use-cases/UC-COL-01-view-collection.md) | View a collection | Visitor |
| [UC-COL-02](use-cases/UC-COL-02-view-my-collections.md) | View my collections | User |
| [UC-COL-03](use-cases/UC-COL-03-create-collection.md) | Create a collection | User |
| [UC-COL-04](use-cases/UC-COL-04-edit-collection.md) | Edit a collection's name and description | User |
| [UC-COL-05](use-cases/UC-COL-05-change-visibility.md) | Change who sees a collection | User (owner) |
| [UC-COL-06](use-cases/UC-COL-06-delete-collection.md) | Delete a collection | User (owner) |
| [UC-COL-07](use-cases/UC-COL-07-add-beer.md) | Add a beer to collections | User |
| [UC-COL-08](use-cases/UC-COL-08-remove-beer.md) | Remove a beer from a collection | User |
| [UC-COL-09](use-cases/UC-COL-09-share-collection.md) | Share a collection's link | Visitor |
| [UC-COL-10](use-cases/UC-COL-10-invite-friend.md) | Invite a friend to a collection | User |
| [UC-COL-11](use-cases/UC-COL-11-answer-invitation.md) | Answer an invitation | User |
| [UC-COL-12](use-cases/UC-COL-12-change-permissions.md) | Change a member's permissions | User (owner) |
| [UC-COL-13](use-cases/UC-COL-13-remove-member.md) | Remove a member | User (owner) |
| [UC-COL-14](use-cases/UC-COL-14-leave-collection.md) | Leave a collection | User (member) |
| [UC-COL-15](use-cases/UC-COL-15-hand-over-collection.md) | Hand over a collection and leave | User (owner) |
| [UC-COL-16](use-cases/UC-COL-16-choose-favourites.md) | Choose my favourites | User |

**In every use case,** if something that needs a connection fails, Hoppd says so, keeps what the person entered and offers to try again. What works offline on Android, and how changes made there are sent later, is in [ADR 0009](../../adr/0009-offline-first-and-realtime.md).

## Privacy
- **Export:** the collections the User owns, with their details, beers and dates added; the collections they are a member of, with the beers they added; and invitations they sent or received that are still open.
- **Account deletion:** the User's built-in collections, memberships and invitations are deleted. Custom collections follow R-COL-36. Beers they added to other people's collections, or to a collection that gets a new owner, stay without their name, except pending beers deleted with the account (R-CAT-23).

## References
- [ADR 0007: public instance](../../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0008: documentation strategy](../../adr/0008-documentation-strategy.md)
- [Catalog spec](../catalog/README.md), [ratings spec](../ratings/README.md), [social spec](../social/README.md), [shelves spec](../shelves/README.md) and [accounts spec](../accounts/README.md)
- Old use cases and domain constraints (C21, C22, C41 to C49, C72, C73), not published
