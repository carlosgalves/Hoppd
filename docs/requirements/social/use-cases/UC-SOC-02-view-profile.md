# UC-SOC-02: View a profile

- **Primary actor:** Visitor (with or without an account)
- **Goal:** See who someone is and what they drink.
- **Preconditions:** None.
- **Trigger:** The visitor chooses a person's name in Hoppd, or opens the link to their profile.

## Main flow
1. Hoppd checks what the visitor may see.
2. Hoppd shows the username, avatar, bio and country.
3. Hoppd shows each of the person's favourite beers, their ratings and reviews, newest added first, and the collections the visitor may see.
4. The visitor opens a beer or a collection.
5. Hoppd opens it ([UC-CAT-03](../../catalog/use-cases/UC-CAT-03-view-beer.md) or [UC-COL-01](../../collections/use-cases/UC-COL-01-view-collection.md)).

## Alternative flows

**2a. The visitor may not see the full profile**
1. Hoppd shows only the username, the avatar and the custom collections the visitor may see. It says that the rest is hidden, but not whether the profile is friends only or private.

**2b. It is the User's own profile**
1. Hoppd shows it in full, with its current visibility, and offers to change that ([UC-SOC-03](UC-SOC-03-change-visibility.md)) edit the profile ([accounts spec](../../accounts/README.md)) or choose favourites ([UC-COL-16](../../collections/use-cases/UC-COL-16-choose-favourites.md)).

**2c. The visitor is signed in, and it is someone else's profile**
1. Hoppd shows how the two are connected and offers what applies:
   - not connected: send a request ([UC-SOC-04](UC-SOC-04-send-friend-request.md))
   - request received: answer it ([UC-SOC-05](UC-SOC-05-answer-friend-request.md))
   - request sent: cancel it ([UC-SOC-06](UC-SOC-06-cancel-friend-request.md))
   - friends: remove the friend ([UC-SOC-08](UC-SOC-08-remove-friend.md))

**3a. The person has no ratings yet**
1. Hoppd says so.

**3b. The person has no favourites**
1. Hoppd leaves that part out. On the User's own profile, it offers to choose some.

## Exception flows

**1a. The person doesn't exist or deleted their account**
1. Hoppd says the profile isn't available, with the same message in both cases. The use case ends.

## Postconditions
- **Success:** the visitor sees everything about the person that they are allowed to see.
- **Failure:** nothing about a hidden profile is revealed.

## Links
- **Rules:** R-SOC-02 to R-SOC-04, R-SOC-08, R-SOC-17, R-RAT-25, R-COL-21
- **Stories:** US-SOC-02
- [Social spec](../README.md)
