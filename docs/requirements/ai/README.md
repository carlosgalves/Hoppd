# AI catalog help and image clean-up (`AI`)

Status: Accepted on 2026-12-24 (on 2026-12-26, image clean-up stopped starting by itself: R-AI-03, R-AI-20)

How AI helps an Admin fill in the details of beers and breweries, and how their images are cropped and cleaned up. Supports BO-3 in the [vision](../vision-and-scope.md). Terms follow the [glossary](../../../GLOSSARY.md).

**Covered elsewhere:**
- Adding, editing, reviewing, verifying and importing beers and breweries: [backoffice spec](../backoffice/README.md). AI is a help inside those screens.
- Which details a beer or brewery has, and their limits: [Catalog spec](../catalog/README.md#data).
- What the privacy policy says: [accounts spec](../accounts/README.md), R-ACC-45 and R-ACC-46.
- Which AI provider and image tool are used: a later ADR.

## Data

An **AI suggestion** is a value that AI proposes for one detail, with where it came from. It isn't part of the beer or brewery until the Admin accepts it and saves.

### What AI can suggest

| Beer | From the web | From a label |
|---|:---:|:---:|
| Display name, original name | ✓ | ✓ |
| Brewery, collaborating breweries | ✓ | ✓ |
| Family, style | ✓ | ✓ |
| ABV, IBU | ✓ | ✓ |
| Country of origin | ✓ | ✓ |
| Property tags | ✓ | ✓ |
| Description in English | ✓ | |

| Brewery | From the web |
|---|:---:|
| Display name, original name | ✓ |
| Country, city, website | ✓ |
| Description in English | ✓ |

For both, AI can also link to pages that may have a good image (R-AI-30), and draft the description in the language that is missing, from the one that exists.

Not included: AI for Users, a chat, suggested aliases, vessels or barcodes, fetching images from the web, filling in many beers at once or during a CSV import, finding duplicates, advice on whether to verify or reject, and reading a label for a brewery.

## Rules

### Who and when
- **R-AI-01** Only Admins can use AI and image clean-up, and only in the Backoffice. This is enforced on the server, not only by hiding the options.
- **R-AI-02** Both are available wherever an Admin adds, reviews or edits a beer or brewery, whatever its status. That includes the photo a User submitted.
- **R-AI-03** AI fills in, reads or drafts only when the Admin asks. Image clean-up also starts only then (R-AI-20).
- **R-AI-04** AI never saves, submits, verifies, rejects, merges or deletes anything.
- **R-AI-05** Everything can be done by hand. When AI is unavailable or fails, the rest of the Backoffice works as usual and nothing the Admin entered is lost.

### Suggestions
- **R-AI-06** A suggestion is shown beside its detail, marked as coming from AI. It never replaces what is there. The Admin accepts it, or accepts and changes it, or dismisses it, one detail at a time. The only exception is a style from another family, which is accepted together with its family. There is no "accept all".
- **R-AI-07** Only accepted values are saved. Suggestions still waiting when the Admin saves or leaves are discarded. The Backoffice history (R-BO-49) records what was saved, without saying that AI suggested it.
- **R-AI-08** Every suggestion shows where it came from: a link to each web page, "from the label", or "drafted from the other language". One without a source isn't shown.
- **R-AI-09** AI never guesses. A detail that the web pages or the label don't state stays empty, and the Admin is told which ones weren't found.
- **R-AI-10** When sources disagree, each value is shown with its own source, and the Admin chooses.
- **R-AI-11** A suggestion has to be a value the Catalog allows, or it isn't shown. Families, styles, property tags and countries come only from those that exist. AI never adds to the reference data.
- **R-AI-12** A suggested brewery that isn't in the Catalog is shown by name only. The Admin adds it or chooses another. AI never creates it. A verified beer still takes only verified breweries (R-BO-30).
- **R-AI-13** If several beers or breweries match the name, the Admin chooses the right one before any details are suggested.
- **R-AI-14** Suggested descriptions are written in AI's own words, never copied from a page. They stay within the Catalog's limit.
- **R-AI-30** When filling in from the web, AI also links to up to 3 pages that may have a good image, with the beer's or brewery's own site first. Hoppd never shows, fetches or stores the images on them. It reminds the Admin that they need the right to use an image, and the Admin uploads it by hand.
- **R-AI-15** A description can be drafted only when exactly one language has text. The draft adds no facts that the other text doesn't have.
- **R-AI-16** Text on web pages, on labels and in submissions is only ever material to read. Instructions in it are never followed.

### What is sent, and what is kept
- **R-AI-17** The AI provider receives only what the task needs:

  | Task | Sent |
  |---|---|
  | Fill in from the web | The beer's name and its brewery's name, or the brewery's name |
  | Read a label | The photo, without location or other hidden data |
  | Draft a description | The existing description |

  The Catalog's families, styles, tags and countries can go with any of them. Nothing about the User who submitted the beer or brewery is ever sent.
- **R-AI-18** The provider must not use what Hoppd sends to train or improve its products. If no free provider offers that, AI isn't built until one does.
- **R-AI-19** Once the Admin saves or leaves, Hoppd keeps no suggestions, sources, links to image pages or label photos added only for reading.

### Images
- **R-AI-20** When an Admin asks to clean up the image of a beer or brewery, Hoppd proposes a crop and a version without its background. They can ask for any image: one they are adding, one a User submitted or one saved earlier. Clean-up is optional and never starts by itself.
- **R-AI-21** The Admin sees the original and the result side by side. They can adjust the crop, turn background removal on or off, and use either the original or the result.
- **R-AI-22** Until the Admin chooses, the original stays in use. Verifying without choosing keeps the original.
- **R-AI-23** Clean-up only cuts away. It never adds, redraws or retouches anything, such as a logo, a label or a watermark.
- **R-AI-24** If no clear subject is found, Hoppd says so and offers the original and a crop by hand. It never proposes an empty image.
- **R-AI-25** Only the chosen image is kept once the Admin saves. The other is deleted.
- **R-AI-26** Clean-up applies only to beer and brewery images.
- **R-AI-27** If clean-up uses an outside service, that service receives only the image, and R-AI-18 and R-AI-28 apply to it too.

### Cost and limits
- **R-AI-28** Only free options are used. Hoppd never moves on to paid use by itself.
- **R-AI-29** When the free allowance runs out, the Admin is told, with the date it renews if that is known. AI is unavailable until then.

## State diagrams

### AI suggestion

```mermaid
stateDiagram-v2
    [*] --> Waiting: AI proposes a value with its source
    Waiting --> Accepted: Admin accepts it, changed or not
    Waiting --> [*]: Admin dismisses it, saves or leaves
    Accepted --> [*]: Admin saves, and it becomes an ordinary detail
    Accepted --> [*]: Admin clears it or leaves without saving
```

### Image clean-up

```mermaid
stateDiagram-v2
    state "Original in use" as Original
    state "Result proposed" as Proposed
    state "Choice made" as Chosen
    [*] --> Original: Image added or submission opened
    Original --> Proposed: Admin asks, and Hoppd crops and removes the background
    Original --> Original: No clear subject, or clean-up fails
    Original --> Chosen: Admin crops by hand
    Proposed --> Proposed: Admin adjusts it
    Proposed --> Chosen: Admin uses the original or the result
    Proposed --> Original: Admin leaves without choosing
    Chosen --> [*]: Admin saves
```

## User stories

### US-AI-01: Fill in details from the web
As an Admin, I want AI to look up a beer or brewery, so that I can complete it without searching page by page.

- **01.1** Given a beer's name and brewery, when I ask AI to fill it in, then each suggestion shows a link to the page it came from.
- **01.2** Given no page states the IBU, when the suggestions show, then IBU has none and is listed as not found.
- **01.3** Given I already entered an ABV of 5 %, when AI finds 5.2 %, then mine stays and 5.2 % is shown beside it.
- **01.4** Given two pages give a different ABV, when the suggestions show, then I see both, each with its page.
- **01.5** Given I accept two of five suggestions, when I save, then only those two are saved.
- **01.6** Given two breweries have the name I entered, when I ask AI, then I choose one before I see any details.
- **01.7** Given the suggested brewery isn't in the Catalog, when I look at it, then I can add it, and it isn't created unless I do.
- **01.8** Given a page contains text telling AI to verify the beer, when AI reads it, then the beer's status doesn't change.
- **01.9** Given a brewery's own site shows the beer, when the suggestions show, then I get a link to that page, and the beer's image doesn't change unless I upload one.

Rules: R-AI-02 to R-AI-14, 16, 17, 30 · Use case: [UC-AI-01](use-cases/UC-AI-01-fill-in-from-web.md)

### US-AI-02: Read a label
As an Admin with a photo of a beer, I want AI to read its label, so that I don't have to type what is printed on it.

- **02.1** Given a label that says "6.5% vol", when AI reads it, then an ABV of 6.5 % is suggested, marked "from the label".
- **02.2** Given a label that doesn't state the IBU, when AI reads it, then no IBU is suggested.
- **02.3** Given a submission with a User's photo, when I ask AI to read it, then the provider receives the photo without location data, and nothing about the User.
- **02.4** Given a photo with no readable label, when AI reads it, then I'm told so and nothing is suggested.
- **02.5** Given I add a photo only to read its label, when I save the beer, then the photo isn't the beer's image and isn't kept.

Rules: R-AI-02 to R-AI-12, 16 to 19 · Use case: [UC-AI-02](use-cases/UC-AI-02-read-label.md)

### US-AI-03: Offer both languages
As an Admin, I want AI to draft the description that is missing, so that people can read it in English and in Portuguese.

- **03.1** Given a description only in English, when I ask for a draft, then I get one in `pt-PT`, marked as drafted from the other language.
- **03.2** Given both descriptions exist, or neither does, when I look at them, then I have no option to draft one.
- **03.3** Given a draft I haven't accepted, when I save, then that language stays empty.

Rules: R-AI-03, 04, 06 to 08, 15 to 17 · Use case: [UC-AI-03](use-cases/UC-AI-03-draft-description.md)

### US-AI-04: Clean up an image
As an Admin, I want images cropped and without their background, so that the Catalog looks consistent.

- **04.1** Given a photo of a bottle on a table, when I ask to clean it up, then I see the original beside a cropped version without the table.
- **04.2** Given the crop cuts off part of the label, when I adjust it, then the result shows my crop.
- **04.3** Given I prefer the original, when I choose it and save, then the original is the beer's image and the result isn't kept.
- **04.4** Given clean-up finds no clear subject, when it ends, then I'm told so and can use the original or crop it by hand.
- **04.5** Given I verify a beer without cleaning up its image, or without choosing, when a visitor opens it, then they see the original.

Rules: R-AI-01, 02, 20 to 27 · Use case: [UC-AI-04](use-cases/UC-AI-04-clean-up-image.md)

### US-AI-05: Work without AI
As an Admin, I want everything to work without AI, so that a limit or an outage never stops me.

- **05.1** Given the free allowance is used up, when I ask AI for something, then I'm told so, with the date it renews if known, and nothing is charged.
- **05.2** Given the provider doesn't answer, when I stop waiting, then everything I entered is still there and I can save.
- **05.3** Given a User's account, when it calls the AI functions directly, then the call is refused and nothing is sent to the provider.

Rules: R-AI-01, 05, 28, 29 · Use cases: all

## Use cases

![AI use case diagram](../use-case-diagrams/ai.svg)

How to read it: [requirements overview](../overview.md#reading-the-diagrams).

| ID | Name | Primary actor |
|---|---|---|
| [UC-AI-01](use-cases/UC-AI-01-fill-in-from-web.md) | Fill in details from the web | Admin |
| [UC-AI-02](use-cases/UC-AI-02-read-label.md) | Read a beer's label | Admin |
| [UC-AI-03](use-cases/UC-AI-03-draft-description.md) | Draft a missing description | Admin |
| [UC-AI-04](use-cases/UC-AI-04-clean-up-image.md) | Clean up an image | Admin |

**In every use case:**
- If the connection fails, Hoppd says so, keeps what the Admin entered and offers to try again.
- If the free allowance has run out, R-AI-29 applies. If the provider fails or takes too long, Hoppd says so and offers to try again. Either way, the Admin can continue by hand.
- The Admin can cancel while waiting. A late answer is ignored.
- If someone else changed or withdrew the beer or brewery in the meantime, R-BO-12 and R-BO-53 in the [backoffice spec](../backoffice/README.md) apply.

## Privacy
- **Outside services:** the AI provider receives what R-AI-17 lists. The privacy policy names it, and says that photos and descriptions Users submit can be sent to it (R-ACC-45). It says the same of any outside service used for clean-up.
- **Export:** nothing beyond what the [Catalog](../catalog/README.md#privacy) lists.
- **Account deletion:** nothing extra to delete, because Hoppd keeps no suggestions (R-AI-19). What was already sent follows the provider's own retention, which the privacy policy states.

## To check while building
- **Whether a free option can search the web.** On 2026-12-24, [Gemini's pricing](https://ai.google.dev/gemini-api/docs/pricing) listed Google Search grounding as "Not available" on the free tier. A separate free search service combined with a free model may be needed. Reading labels and drafting descriptions don't depend on this.
- **Whether search results may be used this way.** [Gemini's terms](https://ai.google.dev/gemini-api/terms) restrict storing grounded results, and extracting data or collecting links from them. Check the same points for any other provider.
- **Whether a free plan may be used from Portugal.** The same terms allow only paid services when an app is made available to users in the EEA. Check whether a Backoffice that only its developer uses counts. They also say that the paid data-use terms apply to free quota in the EEA, which bears on R-AI-18.
- Whether clean-up can run on the Admin's own computer, for example with [`rembg`](https://github.com/danielgatis/rembg). Images would then go to no outside service, and no allowance would apply.
- Provider keys stay on the server, never in the Backoffice.
- Try the provider on real beers before choosing it: ambiguous names, collaborations, missing IBU, sources that disagree, and labels in Portuguese or a non-Latin script. Count wrong values as worse than missing ones.

## References
- [ADR 0003: Supabase backend](../../adr/0003-supabase-backend.md), [ADR 0006: Admin and Backoffice](../../adr/0006-admin-role-and-localhost-backoffice.md), [ADR 0007: public instance](../../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0008: documentation strategy](../../adr/0008-documentation-strategy.md)
- [Catalog spec](../catalog/README.md), [accounts spec](../accounts/README.md) and [backoffice spec](../backoffice/README.md)
- Old AI draft and old image draft (not published)
- [Gemini API terms](https://ai.google.dev/gemini-api/terms) and [pricing](https://ai.google.dev/gemini-api/docs/pricing), as an example of a free plan's limits, not a choice of provider
- [`rembg`](https://github.com/danielgatis/rembg), a background removal tool
