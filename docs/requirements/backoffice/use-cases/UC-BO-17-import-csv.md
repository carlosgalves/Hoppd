# UC-BO-17: Import from a CSV file

- **Primary actor:** Admin
- **Goal:** Add many beers or breweries at once.
- **Preconditions:** The Admin is signed in. For beers, their breweries and reference data are already in the Catalog.
- **Trigger:** The Admin chooses to import beers or breweries.

## Main flow
1. The Backoffice asks for the CSV file and any images it names, and offers an empty template.
2. The Admin chooses the files.
3. The Backoffice reads them and shows a preview: every row, marked as ready, with errors or as a possible duplicate, and how many there are of each.
4. The Admin checks it and confirms the import of the rows that are ready.
5. The Backoffice adds them all as verified.
6. The Backoffice says how many were added and which rows were left out.

## Alternative flows

**3a. Some rows are possible duplicates**
1. The Backoffice shows each beside the beer, brewery or other row it resembles.
2. The Admin includes the ones that are different. The rest are left out. Continue at step 4.

**3b. A brewery's name fits more than one brewery**
1. The Backoffice lists them with their countries.
2. The Admin chooses one. Continue at step 4.

**3c. The Admin wants to fix rows with errors first**
1. The Admin corrects the file and chooses it again. Continue at step 3.

**4a. The Admin cancels**
1. Nothing is added.

## Exception flows

**3d. The file can't be read, lacks a required column or has more than 1,000 rows**
1. The Backoffice says what is wrong and shows no preview. Continue at step 1.

**3e. A row has errors**
1. The Backoffice says what is wrong in each field, such as an unknown brewery, a style whose main family is another, an image that wasn't chosen, or an ID that is already in the Catalog. The row can't be included.

**4b. No row is ready**
1. The Backoffice doesn't offer to import. Continue at step 1.

**5a. The Catalog changed since the preview, and a row is no longer ready**
1. The Backoffice adds nothing and updates the preview. Continue at step 3.

**5b. Something fails, including an image upload**
1. The Backoffice adds nothing, says so and offers to try again.

## Postconditions
- **Success:** the chosen rows are in the Catalog as verified, and the history has one entry listing them. What was there before is unchanged.
- **Failure:** nothing is added.

## User flow

```mermaid
flowchart TD
    Choose[Choose CSV and images] --> Read{Can it be read?}
    Read -->|No| Choose
    Read -->|Yes| Preview[Preview every row]
    Preview --> Errors{Rows with errors?}
    Errors -->|Fix them first| Choose
    Errors -->|None, or leave them out| Dups{Possible duplicates?}
    Dups -->|Yes| Pick[Include the ones that are different]
    Dups -->|No| Confirm[Confirm]
    Pick --> Confirm
    Confirm --> Saved{All saved?}
    Saved -->|Yes| Done[Summary]
    Saved -->|No| Preview
```

## Links
- **Rules:** R-BO-15, R-BO-36 to R-BO-40, R-BO-52, R-BO-54, R-CAT-02, R-CAT-09 to R-CAT-11, R-CAT-13, R-CAT-27, R-CAT-28
- **Stories:** US-BO-10
- [Backoffice spec](../README.md)
