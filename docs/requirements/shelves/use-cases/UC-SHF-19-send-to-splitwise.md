# UC-SHF-19: Send to Splitwise

- **Primary actor:** User (a member who bought beer, including the owner)
- **Goal:** Have the people who drank their beer pay their share, in Splitwise.
- **Preconditions:** The User is signed in, is on the group Shelf and bought beer that was drunk there.
- **Trigger:** The User chooses to send to Splitwise.

## Main flow
1. Hoppd lists the drinks it will send: all those with a price, of beer the User bought, that weren't sent yet and that someone else took part in.
2. Hoppd shows what each person owes, the User's own share, the total, and the expense's name and notes.
3. The User changes what someone owes, if they want to, and Hoppd changes the User's own share to match.
4. The User sends.
5. Hoppd checks that nothing changed since step 1.
6. Hoppd creates one expense in Splitwise, paid by the User.
7. Splitwise confirms it.
8. Hoppd marks the drinks as sent, and shows the amounts sent.

## Alternative flows

**1a. The User hasn't linked Splitwise**
1. Hoppd offers to link it ([UC-ACC-10](../../accounts/use-cases/UC-ACC-10-link-splitwise.md)) and then continues at step 1. If the User declines, the use case ends.

**1b. There is nothing to send**
1. Hoppd says so, and why, for example that the drinks have no price. The use case ends.

**2a. Someone who drank hasn't linked Splitwise**
1. Hoppd shows their share apart, as an amount to settle by hand that won't be in the expense. Continue at step 3.

**2b. Nobody else who drank has linked Splitwise**
1. Hoppd shows the amounts to settle by hand, says that there is nothing to send, and marks nothing as sent. The use case ends.

**2c. Someone who drank has deleted their account**
1. Hoppd leaves out their share and says so. Continue at step 3.

**4a. The User leaves without sending**
1. Nothing is sent, and changed amounts aren't kept.

**8a. Some shares have to be settled by hand**
1. Hoppd shows them again, and says that it doesn't keep track of whether they are paid.

## Exception flows

**5a. A drink or price changed, or someone linked or unlinked Splitwise, in the meantime**
1. Hoppd sends nothing, says so and continues at step 1 with the new amounts.

**5b. The User is no longer on the Shelf**
1. Hoppd sends nothing and says that the Shelf isn't available. The use case ends.

**7a. Splitwise refuses the expense**
1. Hoppd marks nothing as sent, says so and offers to try again.

**7b. The User's access to Splitwise no longer works**
1. Hoppd marks nothing as sent, and offers to link Splitwise again ([UC-ACC-10](../../accounts/use-cases/UC-ACC-10-link-splitwise.md)).

**7c. Splitwise doesn't answer**
1. Hoppd looks for the expense in Splitwise. If it is there, continue at step 8. If it isn't, Hoppd offers to send again.
2. If Hoppd can't tell, it says so, and checks again before it lets the User send.

**7d. The User reached Splitwise's daily limit of expenses**
1. Hoppd marks nothing as sent, says so and suggests trying again the next day. The use case ends.

## Postconditions
- **Success:** Splitwise has one new expense, and its drinks can't be changed or sent again unless the send is undone.
- **Failure:** no drink is marked as sent, and the Shelf works as before.

## User flow

```mermaid
flowchart TD
    Start[Send to Splitwise] --> Linked{Splitwise linked?}
    Linked -->|No| Link[Link it]
    Link --> Any
    Linked -->|Yes| Any{Drinks to send?}
    Any -->|No| Nothing[Say why there is nothing]
    Any -->|Yes| Others{Has anyone else linked it?}
    Others -->|No| Hand[Show amounts to settle by hand]
    Others -->|Yes| Review[Check and change amounts]
    Review --> Send[Send]
    Send --> Answer{Did Splitwise confirm?}
    Answer -->|Yes| Sent[Marked as sent]
    Answer -->|Refused| Review
    Answer -->|No answer| Look{Is the expense there?}
    Look -->|Yes| Sent
    Look -->|No| Review
```

## Links
- **Rules:** R-SHF-18, R-SHF-21, R-SHF-43 to R-SHF-48, R-SHF-50 to R-SHF-52, R-SHF-54, R-SHF-55, R-ACC-36
- **Stories:** US-SHF-12
- [Shelves spec](../README.md)
