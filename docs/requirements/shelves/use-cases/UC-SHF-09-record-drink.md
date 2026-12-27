# UC-SHF-09: Record a drink

- **Primary actor:** User (the owner, or a member with permission to record drinks)
- **Goal:** Record who drank which beer.
- **Preconditions:** The User is signed in and may record drinks on the Shelf.
- **Trigger:** The User chooses a beer on a Shelf and says it was drunk, or accepts Hoppd's offer after rating it ([UC-RAT-01](../../ratings/use-cases/UC-RAT-01-rate-beer.md)).

## Main flow
1. Hoppd asks how many units, who drank them and when, with 1 unit, the User and today already chosen.
2. The User changes what they want to: units up to what is left, one or more members, and today or an earlier date.
3. Hoppd shows the cost and each person's share.
4. The User saves.
5. Hoppd checks the drink.
6. Hoppd records it, takes the units off the Shelf and confirms.
7. Hoppd notifies everyone named, except the User.

## Alternative flows

**1a. The User came from rating the beer, and the Shelf has several purchases of it**
1. Hoppd asks which one, with the oldest already chosen. Continue at step 1.

**1b. It is a personal or return Shelf**
1. Hoppd asks only for the units and the date, and shows no shares. Step 7 doesn't apply.

**2a. People drank different amounts**
1. Hoppd says that units are shared equally by everyone named, and that different amounts are recorded as separate drinks.

**3a. The beer has no price**
1. Hoppd leaves out the cost.

**4a. The User leaves without saving**
1. If they changed anything, Hoppd asks them to confirm that it will be lost. Nothing is recorded.

**6a. The User is named, hasn't rated the beer and may rate it**
1. Hoppd offers to rate it ([UC-RAT-01](../../ratings/use-cases/UC-RAT-01-rate-beer.md)), unless they came from there.

## Exception flows

**5a. Fewer units are left than the User chose**
1. Hoppd records nothing and shows how many are left. Continue at step 2, or end if there are none.

**5b. Someone named left the Shelf in the meantime**
1. Hoppd says who and keeps everything else. Continue at step 2.

**5c. The User may no longer record drinks, or the Shelf is gone**
1. Hoppd records nothing and says so. The use case ends.

## Postconditions
- **Success:** the drink is in the Shelf's history, and the units are no longer on the Shelf.
- **Failure:** the Shelf is unchanged, and nobody is notified.

## User flow

```mermaid
flowchart TD
    Shelf[Choose a beer on a Shelf] --> Form[Units, who drank and when]
    Rated[Offer after rating] --> Many{Several purchases?}
    Many -->|Yes| Pick[Choose one]
    Pick --> Form
    Many -->|No| Form
    Form --> Save[Save]
    Save --> Left{Enough units left?}
    Left -->|No| Form
    Left -->|Yes| Done[Recorded, others notified]
    Done --> Offer{Named, not rated yet?}
    Offer -->|Yes| Rate[Offer to rate it]
    Offer -->|No| End[Back to the Shelf]
```

## Links
- **Rules:** R-SHF-15 to R-SHF-18, R-SHF-22, R-SHF-36, R-SHF-38, R-SHF-53, R-RAT-14, R-RAT-18, R-RAT-19
- **Stories:** US-SHF-01, US-SHF-06
- [Shelves spec](../README.md)
