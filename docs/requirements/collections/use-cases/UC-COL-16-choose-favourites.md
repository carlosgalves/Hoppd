# UC-COL-16: Choose my favourites

- **Primary actor:** User
- **Goal:** Show on their profile the beers they like most.
- **Preconditions:** The User is signed in.
- **Trigger:** The User edits the favourites on their profile, or chooses Favourite on a beer's page.

## Main flow
1. Hoppd shows the beers the User has rated, each with the User's score. The current favourites come first, already chosen, and the rest follow from highest to lowest score.
2. The User chooses beers or removes them, up to 5. They can search among the beers they rated.
3. The User saves.
4. Hoppd checks that every chosen beer is still rated by the User.
5. Hoppd saves the favourites, with today as the date added of the new ones, and shows them on the profile.

## Alternative flows

**1a. The User hasn't rated any beer**
1. Hoppd explains that favourites are chosen from rated beers, and offers to find one to rate ([UC-CAT-01](../../catalog/use-cases/UC-CAT-01-find-beers.md)). The use case ends.

**1b. The User started from the page of a beer they rated**
1. If they have fewer than 5 favourites, Hoppd adds the beer and confirms.
2. If they have 5, Hoppd shows them and asks which one to replace. The User chooses one, and Hoppd replaces it. If they choose none, nothing changes.
3. The use case ends.

**1c. The User started from the page of a beer they haven't rated**
1. Hoppd explains that favourites must be rated, and offers to rate it ([UC-RAT-01](../../ratings/use-cases/UC-RAT-01-rate-beer.md)).
2. Once the User has rated it, continue at 1b. If they don't, nothing changes.

**1d. The User started from the page of a beer that is already a favourite**
1. Hoppd removes it ([UC-COL-08](UC-COL-08-remove-beer.md)). The use case ends.

**2a. The User has chosen 5**
1. Hoppd says that one has to be removed before another can be chosen.

**3a. The User leaves without saving**
1. If they changed anything, Hoppd asks them to confirm that it will be lost. Nothing is saved.

## Exception flows

**4a. The User's last rating of a chosen beer was deleted in the meantime**
1. Hoppd leaves that beer out, says so and saves the others.

## Postconditions
- **Success:** the User's profile shows the chosen beers, at most 5, to whoever may see the full profile.
- **Failure:** the favourites are unchanged.

## Links
- **Rules:** R-COL-01, R-COL-04, R-COL-17, R-COL-40, R-RAT-17, R-SOC-03
- **Story:** US-COL-03
- [Collections spec](../README.md)
