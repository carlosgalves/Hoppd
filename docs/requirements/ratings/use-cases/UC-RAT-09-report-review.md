# UC-RAT-09: Report a review

- **Primary actor:** User
- **Goal:** Have an Admin look at a review that doesn't belong in Hoppd.
- **Preconditions:** The User is signed in and can see another User's review that isn't hidden.
- **Trigger:** The User chooses to report it.

## Main flow
1. Hoppd asks for the reason: spam, offensive or not about the beer.
2. The User chooses one and sends the report.
3. Hoppd checks that the review can still be reported.
4. Hoppd saves the report, puts it in the Backoffice queue and tells the User that an Admin will look at it.

## Alternative flows

**2a. The User cancels**
1. Nothing is reported.

**4a. Other Users have already reported the review**
1. Hoppd adds the report to theirs. An Admin settles them together.

## Exception flows

**3a. The review was removed or hidden in the meantime**
1. Hoppd saves nothing and says there is nothing left to report.

**3b. The User already reported it on another device**
1. Hoppd saves nothing and says it was already reported.

## Postconditions
- **Success:** the report waits for an Admin. The review stays visible until then, and its author isn't told about the report.
- **Failure:** nothing is reported.

An Admin's decision, and what the author is told, follow R-RAT-40 to R-RAT-45.

## Links
- **Rules:** R-RAT-39 to R-RAT-45
- **Stories:** US-RAT-08
- [Ratings spec](../README.md)
