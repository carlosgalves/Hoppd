# UC-CAT-06: Submit a beer

- **Primary actor:** User
- **Goal:** Add a beer that is missing from the Catalog.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to add a missing beer, in the Add menu or when a search or a scan doesn't find it.

## Main flow
1. Hoppd asks for the beer's details.
2. The User types the name.
3. Hoppd suggests existing beers with similar names.
4. The User sees that none is the same beer and fills in the remaining details, choosing the brewery from the Catalog.
5. The User submits the beer.
6. Hoppd checks the details.
7. Hoppd saves the beer as pending and tells the User that only they can see it until an Admin verifies it.
8. Hoppd opens the beer and offers to rate it.

## Alternative flows

**1a. The User came from a scan**
1. Hoppd fills in the name, if known, and the barcode.

**3a. One of the suggestions is the same beer**
1. The User chooses it.
2. Hoppd opens that beer and submits nothing. If the User came from a scan, Hoppd offers to link the barcode to it.

**4a. The brewery, or a collaborating one, isn't in the Catalog**
1. Continue with [UC-CAT-07](UC-CAT-07-submit-brewery.md), then return to step 4 with everything kept.

**4b. The User changes the family after choosing a style**
1. Hoppd clears the style if the new family isn't its main one.

**4c. The User chooses a style whose main family is another**
1. Hoppd changes the family to the style's main one and shows the change (R-CAT-43).

**4d. The User leaves before submitting**
1. Hoppd asks them to confirm that the details will be lost.

## Exception flows

**1b. The User already has 10 pending submissions**
1. Hoppd explains the limit and offers to open My submissions ([UC-CAT-09](UC-CAT-09-view-my-submissions.md)). The use case ends.

**6a. A required detail is missing or a value isn't allowed**
1. Hoppd points out each problem and keeps everything else. Continue at step 4.

**6b. The chosen brewery has been rejected or removed in the meantime**
1. Hoppd asks the User to choose another. Continue at step 4.

**7a. The image can't be uploaded**
1. Hoppd offers to try again or submit without it.

## Postconditions
- **Success:** the beer exists as pending, is visible only to the User and is in the Backoffice queue.
- **Failure:** nothing is submitted.

## User flow

```mermaid
flowchart TD
    Start[Add a beer] --> Name[Type the name]
    Name --> Same{Already in the Catalog?}
    Same -->|Yes| Open[Open the existing beer]
    Same -->|No| Details[Fill in the details]
    Details --> Brewery{Brewery in the Catalog?}
    Brewery -->|No| New[Add the brewery]
    New --> Details
    Brewery -->|Yes| Submit[Submit]
    Submit --> Valid{Details valid?}
    Valid -->|No| Details
    Valid -->|Yes| Pending[Saved as pending, offer to rate]
```

## Links
- **Rules:** R-CAT-02, R-CAT-09 to R-CAT-11, R-CAT-15, R-CAT-17, R-CAT-22, R-CAT-30, R-CAT-39
- **Stories:** US-CAT-06
- [Catalog spec](../README.md)
