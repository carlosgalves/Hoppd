# UC-CAT-07: Submit a brewery

- **Primary actor:** User
- **Goal:** Add a brewery that is missing, so that a beer can be submitted.
- **Preconditions:** The User is submitting or editing a beer and is choosing a brewery.
- **Trigger:** The User can't find the brewery and chooses to add it.

## Main flow
1. Hoppd asks for the brewery's details.
2. The User types the name.
3. Hoppd suggests existing breweries with similar names.
4. The User sees that none is the same and fills in the country and any other details.
5. The User saves the brewery.
6. Hoppd checks the details.
7. Hoppd saves the brewery as pending and chooses it for the beer.

## Alternative flows

**3a. One of the suggestions is the same brewery**
1. The User chooses it.
2. Hoppd uses it for the beer and creates nothing.

**5a. The User cancels**
1. Hoppd returns to the beer with everything kept and no brewery added.

## Exception flows

**1a. The User already has 10 pending submissions, or the beer would then exceed the limit**
1. Hoppd explains the limit. The User chooses an existing brewery or cancels.

**6a. The name or country is missing, or a value isn't allowed**
1. Hoppd points out each problem. Continue at step 4.

## Postconditions
- **Success:** the brewery exists as pending and is chosen for the beer. The beer can't be verified before the brewery is.
- **Failure:** no brewery is created, and the beer's details are kept.

## Links
- **Rules:** R-CAT-09, R-CAT-11, R-CAT-13, R-CAT-15, R-CAT-22, R-CAT-39
- **Stories:** US-CAT-06
- [Catalog spec](../README.md)
