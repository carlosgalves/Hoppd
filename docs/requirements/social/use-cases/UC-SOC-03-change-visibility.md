# UC-SOC-03: Change who sees my profile

- **Primary actor:** User
- **Goal:** Share their profile with more people, or with fewer.
- **Preconditions:** The User is signed in.
- **Trigger:** The User chooses to change their profile's visibility, in Settings, on their profile or from a built-in collection.

## Main flow
1. Hoppd shows the current choice and what public, friends only and private mean. It says that the choice also covers ratings, reviews and built-in collections, and that scores always count, unnamed, in averages.
2. The User chooses another.
3. Hoppd saves it, applies it at once and confirms.

## Alternative flows

**2a. The User chooses public**
1. Hoppd points out that everyone, with or without an account, will see their profile and everything they have rated so far, and asks them to confirm.
2. The User confirms and continues at step 3, or doesn't and nothing changes.

**2b. The User chooses private**
1. Hoppd points out that friends won't see their profile either, and that their scores leave friends' averages. Continue at step 3.

**2c. The User keeps the current choice**
1. Nothing changes.

**3a. The User has custom collections that more people can see than the profile**
1. Hoppd says that they keep their own visibility, and offers to open the User's collections ([UC-COL-02](../../collections/use-cases/UC-COL-02-view-my-collections.md)).

## Exception flows

**3b. The change can't be saved**
1. Hoppd says so, keeps showing the previous choice as the current one, and offers to try again.

## Postconditions
- **Success:** only the people the new visibility allows see the profile, named ratings, reviews and built-in collections. Friendships are unchanged, and nobody is notified.
- **Failure:** the visibility is unchanged.

## Links
- **Rules:** R-SOC-01, R-SOC-02, R-SOC-05 to R-SOC-07, R-RAT-24, R-RAT-25, R-COL-17
- **Stories:** US-SOC-03
- [Social spec](../README.md)
