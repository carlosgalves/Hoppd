# Shelves (`SHF`)

Status: Accepted on 2026-12-24 (on 2026-12-27 group Shelves got an optional image, R-SHF-56)

How Users keep track of the beer they have, alone or as a group: what is there, who bought it, what it cost and who drank it. Buyers can send the cost to Splitwise. Supports BO-2 and BO-4 in the [vision](../vision-and-scope.md). Terms follow the [glossary](../../../GLOSSARY.md).

**Covered elsewhere:**
- Why Hoppd keeps no debts or balances: [ADR 0005](../../adr/0005-shelves-track-beer-splitwise-handles-money.md).
- Linking and unlinking a Splitwise account: [accounts spec](../accounts/README.md), R-ACC-36 and R-ACC-37.
- Pending beers, merging duplicates and notification settings: [Catalog spec](../catalog/README.md).
- Rating a beer: [ratings spec](../ratings/README.md).
- Friendships: [social spec](../social/README.md).

## Data

### Shelf

| Field | Required | Notes |
|---|:---:|---|
| Kind | ✓ | Personal, group or return. Can't be changed. |
| Name | ✓ | Up to 50 characters. Fixed for personal and return Shelves. |
| Owner | ✓ | One User |
| Members | | Group Shelves only. Any number, each with their own permissions. |
| Currency | ✓ | One per Shelf |
| Image | | Group Shelves only (R-SHF-56) |

### Purchase

Units of one beer, added to a Shelf together.

| Field | Required | Notes |
|---|:---:|---|
| Beer | ✓ | Can't be changed afterwards |
| Units | ✓ | 1 to 999 |
| Added by, date added | ✓ | The name is empty once that person deletes their account |
| Buyer | ✓ | The member who paid for it. The person adding it, unless they choose another. |
| Price | | Above 0, per unit or for all the units |
| Notes | | Up to 500 characters |

### Drink

| Field | Required | Notes |
|---|:---:|---|
| Purchase | ✓ | Which units were drunk |
| Units | ✓ | A whole number |
| Drunk by | ✓ | One or more members |
| Date | ✓ | Today by default, never in the future |
| Recorded by | ✓ | |

A group Shelf also has a **removal log**, and a record of what was sent to Splitwise.

Not included: debts, balances and currency conversion ([ADR 0005](../../adr/0005-shelves-track-beer-splitwise-handles-money.md)), public or friends-only Shelves, sharing a Shelf by link, searching inside a Shelf, best-before dates, storage places, and reasons for removing beer.

## Rules

### Shelves
- **R-SHF-01** Every User has one personal Shelf from the moment they have an account. Only they can see it. It can't be renamed, shared, left or deleted.
- **R-SHF-02** A User can create any number of group Shelves, and owns the ones they create. Names don't have to be unique.
- **R-SHF-03** Only its members, including the owner, can see a Shelf. It has no visibility setting and appears on nobody's profile. Anyone else gets the same message as if it didn't exist.
- **R-SHF-04** Each Shelf has one currency, euro unless another is chosen. The owner can change it until a beer on the Shelf gets a price or is returned (R-SHF-26). After that it is fixed for good. Hoppd never converts currencies.
- **R-SHF-56** A group Shelf can have an image. Only the owner can add, change or remove it, and only people on the Shelf see it. Without an image, the Shelf shows up to three of its beers, newest added first. Deleting the Shelf deletes its image.

### Beer on a Shelf
- **R-SHF-05** Every time beer is added, it becomes its own purchase. The same beer bought twice is listed twice, because the buyer, price and notes can differ.
- **R-SHF-06** Verified beers can be added, and so can the User's own pending beers. Rejected beers can't. What other members see of a pending beer, and what happens if it is rejected, follows R-CAT-24.
- **R-SHF-07** For R-CAT-21 and R-CAT-23, a beer is "on a group Shelf" as long as that Shelf has a purchase of it, even one that is finished. So is a beer on the personal or return Shelf of someone other than its submitter. The removal log doesn't count: it keeps the name of a beer that no longer exists. Withdrawing a pending beer deletes its purchases on the submitter's personal and return Shelves.
- **R-SHF-08** The price is optional and entered per unit or as a total. Hoppd keeps what was entered and works out the other. Costs are calculated from exact values and rounded only when shown or sent.
- **R-SHF-09** Beer belongs to its buyer, whoever added it. Every member sees each purchase's units left, buyer, price and notes, and who added it.
- **R-SHF-10** The buyer, and the person who added a purchase, can change its units, buyer, price and notes. The owner, and members with permission, can change its price and notes. The units can't go below what has already been drunk. The buyer can't be changed once they have left the Shelf or deleted their account.
- **R-SHF-11** A purchase with no units left leaves the list, and stays in the history with its drinks.
- **R-SHF-12** Purchases are shown newest added first whenever a Shelf is opened. The viewer can sort by date added, name, average rating, ABV or unit price, in either direction. Purchases without that value come last, and ties are sorted by name.
- **R-SHF-13** When duplicate beers are merged (R-CAT-26), their purchases stay separate, each with its own price, notes and drinks.
- **R-SHF-14** In the Catalog's filters (R-CAT-36), "my Shelves" means beers with units left on any Shelf the User owns or is a member of.

### Drinks
- **R-SHF-15** A drink takes one or more whole units from one purchase, up to what is left, and names the members who drank them. On a personal or return Shelf that is always the User.
- **R-SHF-16** A member who may record drinks can record them for any member, even if they didn't drink themselves.
- **R-SHF-17** Everyone named in a drink shares its units and cost equally. If people drank different amounts, each amount is recorded as its own drink.
- **R-SHF-18** A drink costs its units times the unit price, and follows changes to that price until it is sent to Splitwise. Without a price it has no cost.
- **R-SHF-19** The person who recorded a drink, anyone named in it and the Shelf's owner can change its units, people and date, or delete it, as long as they are on the Shelf. They don't need permission to record drinks.
- **R-SHF-20** Units that a correction gives back return to the Shelf. If their buyer has left it, they go to the buyer's return Shelf.
- **R-SHF-21** A drink that was sent to Splitwise can't be changed or deleted until the sender undoes the send. Neither can the price or buyer of its purchase.
- **R-SHF-22** Recording a drink never adds a rating by itself. Hoppd offers one after the other as in R-RAT-18 and R-RAT-19.

### Removing and returning beer
- **R-SHF-23** A purchase's buyer, the owner, and members with permission can remove some or all of its units that are left. Hoppd asks for no reason. Drunk units can't be removed, only corrected (R-SHF-19).
- **R-SHF-24** Units removed by their buyer are gone. Units removed by anyone else, including the person who added them, go to the buyer's return Shelf. If the buyer's account no longer exists, the units are gone.
- **R-SHF-25** Whoever removes beer can undo it straight afterwards. The log entry and the notification are made once it can no longer be undone.
- **R-SHF-26** A person has at most one return Shelf for each group Shelf. Hoppd creates it when it is first needed and reuses it afterwards. It has the group Shelf's currency, and its name as of the last return. Returned units keep their price and notes. R-CAT-24 also applies there to beers that aren't verified.
- **R-SHF-27** Only that person sees their return Shelf. They can record drinks, edit and remove beer there, but not add beer, rename it or share it. It is hidden while it is empty, and stays if the group Shelf is deleted.
- **R-SHF-28** From a return Shelf, the person can move beer, whatever its status, to their personal Shelf or a group Shelf where they may add beer. They stay its buyer, and the notes are kept. The price is kept only if the currency is the same.
- **R-SHF-29** Every removal from a group Shelf is logged: the beer, the units, whose it was, who removed it and when. So is beer returned because someone left. All members can see the log, and nobody can edit it.

### Members and invitations
- **R-SHF-30** The owner, and members with permission to invite, can invite their own friends to a group Shelf. An invited person becomes a member only by accepting.
- **R-SHF-31** A person can have one open invitation per Shelf. Someone who declined, let it expire, left or was removed can be invited again.
- **R-SHF-32** The person who sent an invitation, or the owner, can cancel it. It expires 7 days after it was sent. It also ends if, before it is answered:
  - the two are no longer friends
  - the sender may no longer invite, or is no longer on the Shelf
  - the Shelf is deleted
- **R-SHF-33** Before answering, the invited person sees the Shelf's name, currency, owner and members, who invited them and what they will be allowed to do. They don't see its beer.
- **R-SHF-34** Ending a friendship removes nobody from a Shelf (R-SOC-19).
- **R-SHF-35** Members can leave at any time, and the owner can remove them. Either way, the units left of what they bought go to their return Shelf. Units that were already drunk, their drinks and the log stay on the Shelf with their name.

### Permissions
- **R-SHF-36** Each member has five permissions. Recording drinks is on by default, and the others are off. The owner can do everything.

  | Action | Owner | Member |
  |---|:---:|:---:|
  | See the Shelf, its members, history and removal log | ✓ | ✓ |
  | Edit beer they bought or added | ✓ | ✓ |
  | Remove beer they bought | ✓ | ✓ |
  | Correct drinks they recorded or are named in | ✓ | ✓ |
  | Send the cost of beer they bought to Splitwise | ✓ | ✓ |
  | Leave | By handing it over | ✓ |
  | Record drinks | ✓ | On by default |
  | Add beer | ✓ | With permission |
  | Remove other people's beer | ✓ | With permission |
  | Edit the notes and price of other people's beer | ✓ | With permission |
  | Invite their friends | ✓ | With permission |
  | Correct any drink | ✓ | |
  | Rename the Shelf, or change its currency or image | ✓ | |
  | Change permissions and remove members | ✓ | |
  | Hand over or delete the Shelf | ✓ | |

- **R-SHF-37** The owner can choose a new member's permissions when inviting. Someone invited by a member starts with the defaults. Permissions aren't kept if a person leaves or is removed and joins again.
- **R-SHF-38** Changes to permissions and membership apply at once. An action that is no longer allowed isn't saved.

### Changing owner and deleting
- **R-SHF-39** The owner can leave a Shelf that has members only by handing it over. Hoppd suggests the member who has belonged longest, and the owner can choose another. Choosing to delete a Shelf that has members does the same: the Shelf stays, and the owner leaves it.
- **R-SHF-40** Only a group Shelf without members can be deleted. Its purchases, drinks, log and open invitations go with it. Expenses already sent stay in Splitwise.
- **R-SHF-41** When the owner's account is deleted, the member they chose becomes the owner, or otherwise the one who has belonged longest. If there are no members, the Shelf is deleted, even if invitations are open.
- **R-SHF-42** When ownership changes, the other members keep their permissions.

### Send to Splitwise
- **R-SHF-43** Sending is optional, and everything else on a Shelf works without it. Only the person who bought the beer can send its cost, from a group Shelf, with their own linked Splitwise account (R-ACC-36).
- **R-SHF-44** The buyer sends when they want to, never automatically. Each send makes one expense, however many beers and people it covers, from every drink of beer they bought on that Shelf that hasn't been sent yet. Drinks without a price, and drinks that only the buyer had, are left out. Beer bought by two people therefore makes two expenses, one sent by each buyer.
- **R-SHF-45** The expense includes only the buyer and the people who have linked Splitwise. The other people's shares are left out of it, and shown to the buyer as amounts to settle by hand. Hoppd doesn't record whether those were paid.
- **R-SHF-46** In the expense, the buyer paid everything and each person owes their share. Other people's shares are rounded down to two decimals, and the buyer's own share is what is left.
- **R-SHF-47** Before sending, the buyer can change what each other person owes. Their own share changes to match, so the total stays the same and nobody's share goes below 0.
- **R-SHF-48** Sending marks every drink in it as sent, including those with shares to settle by hand. A drink is never sent twice.
- **R-SHF-49** The sender can undo a send while they are on the Shelf and haven't unlinked Splitwise since (R-ACC-37). This deletes the expense and reopens its drinks. If the expense was already deleted in Splitwise, undoing only reopens the drinks.
- **R-SHF-50** If Splitwise doesn't confirm a send, Hoppd looks for the expense there before it lets the buyer send again, so that it isn't made twice. If Splitwise fails, nothing on the Shelf changes. If it refuses because the sender reached their daily limit of expenses, Hoppd says so and suggests trying again the next day.
- **R-SHF-51** Someone who leaves or is removed can no longer send or undo. Hoppd warns them, or the owner removing them, if they have drinks to send. People who drank and then left are still included in the buyer's next send.
- **R-SHF-52** Splitwise receives only the expense and the Splitwise IDs of the people included. Hoppd fills it in like this, in the language the sender uses Hoppd in:

  | Part | Content |
  |---|---|
  | Name | Each beer with its units, most units first, such as "4 × Super Bock, 2 × IPA". If that is too long, the last beers become "+ 3 more". |
  | Date | The day it is sent |
  | Amounts | The total, who paid and what each person owes (R-SHF-46) |
  | Notes | The Shelf's name, then one line per drink: date, units, beer, unit price and who drank it. People who aren't in the expense are only counted, such as "and 1 other". Amounts the buyer changed (R-SHF-47) are pointed out. |

  Everyone in the expense can read all of it. Hoppd doesn't follow changes made in Splitwise afterwards.

### Notifications
- **R-SHF-53** A User is notified when:
  - they are invited to a Shelf, or become its owner
  - someone else records a drink that names them
  - someone else changes or deletes a drink that they recorded or that names them, before or after the change
  - someone else adds beer with them as the buyer, or makes them the buyer
  - someone else removes beer they bought, or removes them from a Shelf where they had beer left
- **R-SHF-54** Nothing else in this spec sends a notification, including answered or expired invitations, other added beer, changed permissions or prices, people leaving, and sends to Splitwise.

Notifications follow R-CAT-40 and R-CAT-41.

### Account deletion
- **R-SHF-55** When a User deletes their account, their personal Shelf, return Shelves, memberships and invitations are deleted. On group Shelves:
  - their purchases, drinks and log entries stay without their name, and so does the beer they bought that hasn't been drunk
  - the notes on purchases they added are deleted
  - drinks of beer they bought can no longer be sent
  - drinks they shared are still split by the same number of people, and their share is left out of any send

### Worked example

On a Shelf in euros, Ana buys 6 cans for €10.00 in total. Rui has linked Splitwise and Eva hasn't.

| Drink | Units | Drunk by | Cost | Each |
|---|---:|---|---:|---:|
| First | 2 | Ana, Rui, Eva | €3.33 | €1.11 |
| Second | 1 | Rui | €1.67 | €1.67 |

- Three units cost €5.00. Rui's exact share is €2.777…, sent as **€2.77**. Eva's is €1.111…, shown as **€1.11**. Ana's is what is left, **€1.12**.
- The expense is **€3.89**: Ana paid all of it, Rui owes €2.77, and €1.12 is Ana's own.
- Its name is "3 × " and the beer's name. Its notes list both drinks, the first as drunk by "Ana, Rui and 1 other".
- Ana is told that Eva's €1.11 has to be settled by hand.
- Three cans are left on the Shelf.

## State diagrams

### Units of beer on a group Shelf

```mermaid
stateDiagram-v2
    state "On the Shelf" as On
    state "On the return Shelf" as Back
    [*] --> On: Added
    On --> Drunk: Drink recorded
    Drunk --> On: Drink corrected or deleted
    Drunk --> Back: Same, but the buyer has left
    On --> [*]: Removed by the buyer
    On --> Back: Removed by someone else
    On --> Back: The buyer leaves
    Back --> [*]: Drunk or removed there
    Back --> [*]: Moved to another Shelf
```

### Drink

```mermaid
stateDiagram-v2
    [*] --> Recorded
    Recorded --> Recorded: Corrected
    Recorded --> [*]: Deleted
    Recorded --> Sending: Buyer sends to Splitwise
    Sending --> Sent: Splitwise confirms
    Sending --> Recorded: The expense wasn't made
    Sent --> Recorded: Sender undoes the send
```

A drink can't be changed, deleted or sent again while it is sending or sent.

### Splitwise expense

```mermaid
stateDiagram-v2
    state "Not confirmed" as Unknown
    [*] --> Sending: Buyer sends, and its drinks are locked
    Sending --> Sent: Splitwise confirms
    Sending --> [*]: Splitwise refuses, and its drinks reopen
    Sending --> Unknown: Splitwise doesn't answer
    Unknown --> Sent: Hoppd finds the expense there
    Unknown --> [*]: It isn't there, and its drinks reopen
    Unknown --> Unknown: Hoppd can't tell, and checks again later
    Sent --> Sent: Undoing fails
    Sent --> [*]: Sender undoes the send, and its drinks reopen
```

"Not confirmed" is still stored as `sending` ([ERD](../../domain/erd/erd.md#kinds-and-statuses)). The rules are R-SHF-48 to R-SHF-50, and the steps are in [UC-SHF-19](use-cases/UC-SHF-19-send-to-splitwise.md) and [UC-SHF-20](use-cases/UC-SHF-20-undo-send.md).

### Membership of a group Shelf

```mermaid
stateDiagram-v2
    [*] --> Owner: User creates the Shelf
    [*] --> Invited: Owner or permitted member invites a friend
    Invited --> Member: Accepts
    Invited --> [*]: Declines, or 7 days pass
    Invited --> [*]: Cancelled, or ended by R-SHF-32
    Member --> Owner: Owner hands it over or deletes their account
    Member --> [*]: Leaves, is removed or deletes their account
    Owner --> [*]: Hands it over or deletes their account
```

Deleting the Shelf ends every state.

## User stories

### US-SHF-01: Keep track of my own beer
As a User, I want a Shelf of my own, so that I know which beers I have at home.

- **01.1** Given I just signed up, when I open My Shelves, then I have an empty personal Shelf.
- **01.2** Given my personal Shelf, when I open it, then I have no option to rename, share, leave or delete it.
- **01.3** Given I have 4 units of a beer, when I record that I drank 1, then 3 are left, and nobody is notified.
- **01.4** Given I add my own pending beer to my personal Shelf, when I later withdraw it, then it is gone from the Shelf.

Rules: R-SHF-01, 03, 06, 07, 15 · Use cases: [UC-SHF-01](use-cases/UC-SHF-01-view-my-shelves.md), [UC-SHF-02](use-cases/UC-SHF-02-view-shelf.md), [UC-SHF-06](use-cases/UC-SHF-06-add-beer.md), [UC-SHF-09](use-cases/UC-SHF-09-record-drink.md)

### US-SHF-02: Start a Shelf for a group
As a User, I want to create a Shelf for my group, so that we can all see the beer we share.

- **02.1** Given I create a Shelf called "Beach house" and change nothing else, when it is saved, then I own it, it is empty and its currency is the euro.
- **02.2** Given no beer on it has had a price, when I change the currency, then it is saved; and once one has, I can't change it.
- **02.3** Given I'm not a member of a Shelf, when I open its address, then I get the same message as for one that doesn't exist.
- **02.4** Given my Shelf has no members, when I delete it and confirm, then it and its history are gone.
- **02.5** Given a group Shelf of mine with 4 beers and no image, when I see it in My Shelves, then it shows the 3 beers added last.
- **02.6** Given a group Shelf with an image, when I remove the image, then it shows its beers again.
- **02.7** Given I'm a member of a Shelf but don't own it, when I open it, then I see its image and have no option to change it.

Rules: R-SHF-02 to R-SHF-04, 40, 56 · Use cases: [UC-SHF-03](use-cases/UC-SHF-03-create-shelf.md), [UC-SHF-04](use-cases/UC-SHF-04-edit-shelf.md), [UC-SHF-05](use-cases/UC-SHF-05-delete-shelf.md)

### US-SHF-03: Add beer
As a member of a Shelf, I want to add the beer that was bought, so that everyone knows what there is and what it cost.

- **03.1** Given I add 6 units for a total of €9.00, when they are saved, then the unit price shows as €1.50.
- **03.2** Given a beer is already on the Shelf at €1.50, when I add more at €1.80, then both purchases are listed, each with its own price.
- **03.3** Given I leave out the price, when I save, then the beer is added without one.
- **03.4** Given Rui bought the beer, when I add it, then I can choose Rui as the buyer, and Rui is notified.
- **03.5** Given I add my pending beer to a group Shelf, when another member opens the Shelf, then they see its name, brewery and ABV, but can't open or rate it.
- **03.6** Given I have no permission to add beer, when I open the Shelf, then I have no option to add any.

Rules: R-SHF-05, 06, 08, 09, 36 · Use case: [UC-SHF-06](use-cases/UC-SHF-06-add-beer.md)

### US-SHF-04: See what there is
As a member of a Shelf, I want to see and sort its beer, so that I can choose what to drink.

- **04.1** Given I open a Shelf, when it shows, then I see each purchase with its units left, and the newest is first.
- **04.2** Given I sort by price, lowest first, when the beers show, then those without a price are last.
- **04.3** Given the last unit of a purchase is drunk, when I open the Shelf, then the purchase isn't in the list, and its drinks are in the history.
- **04.4** Given two beers on the Shelf are merged, when I open it, then both purchases show the surviving beer, with their own prices and notes.

Rules: R-SHF-09, 11 to 13 · Use cases: [UC-SHF-02](use-cases/UC-SHF-02-view-shelf.md), [UC-SHF-11](use-cases/UC-SHF-11-view-history.md)

### US-SHF-05: Correct what was added
As a member of a Shelf, I want to correct a purchase, so that its price and details are right.

- **05.1** Given I added 6 units and 2 were drunk, when I change the units, then I can't choose fewer than 2.
- **05.2** Given I may edit notes and prices, when I open a purchase that I neither bought nor added, then I can change its price and notes, but not its units or buyer.
- **05.3** Given a drink cost €1.50 and wasn't sent, when the unit price changes to €2.00, then it costs €2.00.
- **05.4** Given one of a purchase's drinks was sent to Splitwise, when I edit the purchase, then I can't change its price or buyer, and I'm told why.

Rules: R-SHF-10, 18, 21, 36 · Use case: [UC-SHF-07](use-cases/UC-SHF-07-edit-purchase.md)

### US-SHF-06: Record what was drunk
As a member of a Shelf, I want to record who drank what, so that the Shelf stays right and the cost is fair.

- **06.1** Given 3 units are left, when I record a drink, then I can choose at most 3.
- **06.2** Given a beer costs €3.00 a unit, when I record 1 unit shared by three people, then each share is €1.00.
- **06.3** Given I record a drink for Rui, when it is saved, then Rui is notified.
- **06.4** Given I recorded that I drank a beer I haven't rated, when it is saved, then I'm offered to rate it.
- **06.5** Given one unit is left and someone else records it first, when I save mine, then it isn't saved and I'm told that none are left.
- **06.6** Given the owner turned off my permission to record drinks, when I open the Shelf, then I have no option to record one.

Rules: R-SHF-15 to R-SHF-18, 22, 36, 53 · Use case: [UC-SHF-09](use-cases/UC-SHF-09-record-drink.md)

### US-SHF-07: Correct a drink
As a member of a Shelf, I want to correct a drink that isn't right, so that I don't pay for beer I didn't drink.

- **07.1** Given Rui recorded that the two of us shared a beer, when I take myself out, then the whole cost is Rui's, and Rui is notified.
- **07.2** Given I'm the only one named in a drink, when I delete it, then its units are back on the Shelf.
- **07.3** Given I may not record drinks, when someone names me in one, then I can still correct it.
- **07.4** Given a drink was sent to Splitwise, when I try to correct it, then I can't, and I'm told who has to undo the send first.
- **07.5** Given Ana bought a beer and left the Shelf, when a drink of it is deleted, then the units go to Ana's return Shelf.
- **07.6** Given a drink that I neither recorded nor am named in, when I look at it and I'm not the owner, then I can't change it.

Rules: R-SHF-19 to R-SHF-21, 53 · Use case: [UC-SHF-10](use-cases/UC-SHF-10-correct-drink.md)

### US-SHF-08: Take beer off a Shelf
As a member of a Shelf, I want to remove beer, so that the Shelf shows only what is really there.

- **08.1** Given I bought 6 units, when I remove 2, then 4 are left, and the log shows the 2 that I removed.
- **08.2** Given the owner removes beer that I bought, when it can no longer be undone, then it is on my return Shelf with its price and notes, and I'm notified.
- **08.3** Given someone removes beer and undoes it, when I open the log, then it isn't there, and nobody was notified.
- **08.4** Given I have no permission to remove other people's beer, when I look at beer that I bought, then I can remove it; when I look at someone else's, I can't.
- **08.5** Given beer whose buyer deleted their account, when the owner removes it, then it is gone and the log doesn't name whose it was.
- **08.6** Given I added beer that Rui bought, when someone else removes it, then it goes to Rui's return Shelf, and Rui is notified, not me.

Rules: R-SHF-23 to R-SHF-26, 29, 36, 53 · Use cases: [UC-SHF-08](use-cases/UC-SHF-08-remove-beer.md), [UC-SHF-11](use-cases/UC-SHF-11-view-history.md)

### US-SHF-09: Get my beer back
As someone whose beer was returned, I want to find it in one place, so that I don't lose track of it.

- **09.1** Given beer of mine was returned twice from the same Shelf, when I open My Shelves, then there is one return Shelf for it, with both.
- **09.2** Given I have a return Shelf, when others use Hoppd, then nobody else can see it.
- **09.3** Given a return Shelf in euros, when I move beer to my personal Shelf in euros, then its price and notes are kept; and if my personal Shelf is in pounds, I'm told that the price will be lost.
- **09.4** Given the last unit on a return Shelf is gone, when I open My Shelves, then that return Shelf isn't shown.

Rules: R-SHF-26 to R-SHF-28 · Use cases: [UC-SHF-01](use-cases/UC-SHF-01-view-my-shelves.md), [UC-SHF-18](use-cases/UC-SHF-18-move-returned-beer.md)

### US-SHF-10: Bring friends in
As the owner of a Shelf, I want to invite friends and decide what each can do, so that we can share it without surprises.

- **10.1** Given I invite a friend and change nothing, when they accept, then they can record drinks but not add beer, remove or edit other people's, or invite anyone.
- **10.2** Given I'm invited, when I open the invitation, then I see the Shelf's name, currency, owner and members, but not its beer.
- **10.3** Given I invited a friend, when either of us ends the friendship before they answer, then the invitation is gone.
- **10.4** Given I invited a friend 7 days ago, when they open the invitation, then it has expired; and I can invite them again.
- **10.5** Given a member is adding beer, when I take that permission away before they save, then nothing is added and they are told why.
- **10.6** Given a member and I stop being friends, when they open the Shelf, then they are still a member.

Rules: R-SHF-30 to R-SHF-34, 36 to 38 · Use cases: [UC-SHF-12](use-cases/UC-SHF-12-invite-friend.md), [UC-SHF-13](use-cases/UC-SHF-13-answer-invitation.md), [UC-SHF-14](use-cases/UC-SHF-14-change-permissions.md)

### US-SHF-11: Leave without losing anything
As a member of a Shelf, I want leaving to be clean, so that I keep my beer and the others keep the Shelf.

- **11.1** Given I bought 6 units and 2 were drunk, when I leave, then 4 are on my return Shelf, and the 2 drunk stay in the Shelf's history with my name.
- **11.2** Given I own a Shelf with members who joined in March and May, when I leave, then the one from March is suggested as the next owner, and I can choose the other.
- **11.3** Given I own a Shelf with members, when I choose to delete it, then I'm told that it will stay for them, and I choose who gets it.
- **11.4** Given the owner removes me and I had beer left, when that is done, then I'm notified and the beer is on my return Shelf.
- **11.5** Given I deleted my account, when members open the Shelf, then my purchases, drinks and beer left are there without my name, and my notes are gone.

Rules: R-SHF-35, 39, 41, 42, 53, 55 · Use cases: [UC-SHF-05](use-cases/UC-SHF-05-delete-shelf.md), [UC-SHF-15](use-cases/UC-SHF-15-remove-member.md), [UC-SHF-16](use-cases/UC-SHF-16-leave-shelf.md), [UC-SHF-17](use-cases/UC-SHF-17-hand-over-shelf.md)

### US-SHF-12: Split the cost in Splitwise
As someone who bought beer for a Shelf, I want to send the cost to Splitwise, so that everyone pays for what they drank.

- **12.1** Given the [worked example](#worked-example), when Ana sends, then one expense of €3.89 is made, with Rui owing €2.77, and Ana is told to settle Eva's €1.11 by hand.
- **12.2** Given I sent once and more was drunk since, when I send again, then only the new drinks are in the expense.
- **12.3** Given I lower Rui's share by €1.00 before sending, when the amounts show, then mine is €1.00 higher and the total is the same.
- **12.4** Given a drink of beer without a price, when its buyer sends, then it isn't included.
- **12.5** Given I undo a send, when it is done, then the expense is gone from Splitwise and its drinks can be corrected and sent again.
- **12.6** Given Splitwise doesn't answer, when I send, then no drink is marked as sent and the Shelf still works.
- **12.7** Given I didn't buy a beer, when I look at its drinks, then I have no option to send them.
- **12.8** Given I haven't linked Splitwise, when I choose to send, then I'm offered to link it, and return to the send afterwards.
- **12.9** Given 15 beers were drunk, of which I bought 10 and Rui 5, when we each send, then Splitwise has two expenses, one for the 10 and one for the 5.
- **12.10** Given 4 Super Bocks and 2 IPAs in a send, when I open the expense in Splitwise, then its name lists both beers with their units, and its notes show each drink and who drank it.
- **12.11** Given I reached Splitwise's daily limit, when I send, then I'm told so and nothing is marked as sent.

Rules: R-SHF-43 to R-SHF-52 · Use cases: [UC-SHF-19](use-cases/UC-SHF-19-send-to-splitwise.md), [UC-SHF-20](use-cases/UC-SHF-20-undo-send.md)

## Use cases

![Shelves use case diagram](../use-case-diagrams/shelves.svg)

How to read it: [requirements overview](../overview.md#reading-the-diagrams).

| ID | Name | Primary actor |
|---|---|---|
| [UC-SHF-01](use-cases/UC-SHF-01-view-my-shelves.md) | View my Shelves | User |
| [UC-SHF-02](use-cases/UC-SHF-02-view-shelf.md) | View a Shelf | User (member) |
| [UC-SHF-03](use-cases/UC-SHF-03-create-shelf.md) | Create a group Shelf | User |
| [UC-SHF-04](use-cases/UC-SHF-04-edit-shelf.md) | Edit a Shelf's name or currency | User (owner) |
| [UC-SHF-05](use-cases/UC-SHF-05-delete-shelf.md) | Delete a group Shelf | User (owner) |
| [UC-SHF-06](use-cases/UC-SHF-06-add-beer.md) | Add beer to a Shelf | User (member) |
| [UC-SHF-07](use-cases/UC-SHF-07-edit-purchase.md) | Edit a purchase | User (member) |
| [UC-SHF-08](use-cases/UC-SHF-08-remove-beer.md) | Remove beer from a Shelf | User (member) |
| [UC-SHF-09](use-cases/UC-SHF-09-record-drink.md) | Record a drink | User (member) |
| [UC-SHF-10](use-cases/UC-SHF-10-correct-drink.md) | Correct a drink | User (member) |
| [UC-SHF-11](use-cases/UC-SHF-11-view-history.md) | View a Shelf's history | User (member) |
| [UC-SHF-12](use-cases/UC-SHF-12-invite-friend.md) | Invite a friend to a Shelf | User (member) |
| [UC-SHF-13](use-cases/UC-SHF-13-answer-invitation.md) | Answer an invitation | User |
| [UC-SHF-14](use-cases/UC-SHF-14-change-permissions.md) | Change a member's permissions | User (owner) |
| [UC-SHF-15](use-cases/UC-SHF-15-remove-member.md) | Remove a member | User (owner) |
| [UC-SHF-16](use-cases/UC-SHF-16-leave-shelf.md) | Leave a Shelf | User (member) |
| [UC-SHF-17](use-cases/UC-SHF-17-hand-over-shelf.md) | Hand over a Shelf and leave | User (owner) |
| [UC-SHF-18](use-cases/UC-SHF-18-move-returned-beer.md) | Move returned beer | User |
| [UC-SHF-19](use-cases/UC-SHF-19-send-to-splitwise.md) | Send to Splitwise | User (member) |
| [UC-SHF-20](use-cases/UC-SHF-20-undo-send.md) | Undo a send to Splitwise | User (member) |

**In every use case,** if something that needs a connection fails, Hoppd says so, keeps what the person entered and offers to try again. What works offline on Android, and how changes made there are sent later, is in [ADR 0009](../../adr/0009-offline-first-and-realtime.md).

## Privacy
- **Export:** the User's personal and return Shelves in full. For group Shelves: name, currency and the User's role and permissions, the purchases they added or bought, the drinks they recorded or are named in, their sends to Splitwise, and their open invitations. Other people's names are left out.
- **Account deletion:** see R-SHF-41 and R-SHF-55.
- **Splitwise:** gets only what R-SHF-52 lists, and only about people who linked it.

## To check while building
- Whether an expense can include people who aren't the sender's friends in Splitwise. The [documentation](https://dev.splitwise.com/) for `create_expense` asks only for each person's `user_id` and doesn't say.
- `create_expense` and `delete_expense` can answer 200 and still have failed. Hoppd has to check `errors` and `success`.
- The documentation shows no way to stop a repeated `create_expense` from making a second expense, hence R-SHF-50. Putting a reference in the expense's `details` would let Hoppd find it with `get_expenses`.
- Splitwise accepts only currencies in `get_currencies`, and amounts with at most two decimals. Offer the same currencies for Shelves.
- Free Splitwise accounts reportedly can add only a [few expenses a day](https://www.moneycrashers.com/splitwise-review/). Check with a free account whether that applies to the API, which error it gives, and whether deleted expenses count.
- The documentation gives no maximum length for an expense's name or notes. Test it, and shorten both to fit.
- Splitwise can change its rate limits at any time, and can require a Pro subscription for the API.

## References
- [ADR 0005: Shelves and Splitwise](../../adr/0005-shelves-track-beer-splitwise-handles-money.md), [ADR 0007: public instance](../../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0008: documentation strategy](../../adr/0008-documentation-strategy.md)
- [Catalog spec](../catalog/README.md), [ratings spec](../ratings/README.md), [collections spec](../collections/README.md), [social spec](../social/README.md) and [accounts spec](../accounts/README.md)
- [Splitwise API and terms of use](https://dev.splitwise.com/), and its [source](https://github.com/splitwise/api-docs)
- Old use cases and domain constraints (C51 to C71), not published
