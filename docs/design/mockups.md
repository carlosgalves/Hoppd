# Mockups

Status: Draft (2026-12-26). What isn't drawn yet is [listed below](#not-drawn-yet).

What the screens look like. The rules behind them are in the [design system](design-system.md) and [responsive and adaptive](responsive-and-adaptive.md), and what they do is in the [use cases](../requirements/overview.md#use-case-diagram).

## Where they are

**[Hoppd in Figma](https://www.figma.com/design/U9cygrYTCnMdn8QzUbms2b)**, in the free plan ([ADR 0008](../adr/0008-documentation-strategy.md)):

| Page | What it has |
|---|---|
| Foundations | The colours of both themes, type, space, corners and the [app icon](design-system.md#app-icon) |
| Components | The [widgets](design-system.md#first-widgets), each in light and dark |
| Screens | The screens below, made from those components |
| Backoffice | The screens of the [Backoffice](../requirements/backoffice/README.md) |

- **Changes are made in Figma** from now on. A component changed there changes on every screen.
- **Two sets of colours:** the free plan allows one [mode](https://help.figma.com/hc/en-us/articles/15343816063383-Modes-for-variables) in each set, so light and dark are separate, with the same names. Components have a Theme option instead.
- **Images** of the screens are in [`mockups/`](mockups/). Except for the first versions below, they are exported from Figma: phones at twice their size, tablets and computers at normal size.
- **First versions:** the images in the first tables of signing in and up were drawn before the ones in Figma, so spacing differs from Figma by a few pixels.
- **The Catalog screens show real beers** from the old app, with their photos, countries and average ratings. Super Bock Original has the average of the worked example instead. The User's own ratings are invented. Many photos aren't in the copy used here, so more beers show the bottle without a label than will in Hoppd. The website and description of the brewery are placeholders, because the old data has neither.
- **Sizes and themes:** every screen is drawn for phones in light. Only the main ones are also drawn in dark or for wider windows. The rest follow the rules of the [design system](design-system.md) and [responsive and adaptive](responsive-and-adaptive.md).
- **The screens show the complete app**, for a signed-in User. Until a part is built, its place is left out ([order of work](../requirements/overview.md#order-of-work)). Figma also keeps the beer's page as it is in the first release, under "First release".

## Interactive flow

**[Open the flow](https://www.figma.com/proto/U9cygrYTCnMdn8QzUbms2b/Hoppd?page-id=1%3A66&node-id=84-20455&starting-point-node-id=84%3A20455&scaling=scale-down)** to walk through the app on a phone, in light. It starts at signing in. It can also start at [Home](https://www.figma.com/proto/U9cygrYTCnMdn8QzUbms2b/Hoppd?page-id=1%3A66&node-id=84-20523&starting-point-node-id=84%3A20523&scaling=scale-down), [Add a missing beer](https://www.figma.com/proto/U9cygrYTCnMdn8QzUbms2b/Hoppd?page-id=1%3A66&node-id=84-21533&starting-point-node-id=84%3A21533&scaling=scale-down), [Scan a beer](https://www.figma.com/proto/U9cygrYTCnMdn8QzUbms2b/Hoppd?page-id=1%3A66&node-id=84-21991&starting-point-node-id=84%3A21991&scaling=scale-down) or [Shelves](https://www.figma.com/proto/U9cygrYTCnMdn8QzUbms2b/Hoppd?page-id=1%3A66&node-id=84-22131&starting-point-node-id=84%3A22131&scaling=scale-down).

- **What works:** the navigation and the Add menu, filters, search, a beer and its brewery, whose ratings it shows, rating, adding a beer or brewery, scanning, Shelves, the profile, collections, friends and Settings.
- **Pressing somewhere without a link** makes Figma flash the places that have one.
- **It follows one example.** Among the beers, only Super Bock Original opens. Among the Shelves, only "Casa do Hilário" does.
- **Nothing is really typed or saved.** Pressing any star fills in all three scores, and pressing the search field searches for "bock".
- **Scanning:** pressing the barcode shows one that Hoppd doesn't know. Typing the digits finds a known one. When choosing a beer to rate, both find a known one and open its rating.
- **Its screens are copies**, named "Flow / …" and below the mockups in Figma. They are as high as a phone, so that they scroll under the navigation. A change to a component reaches them, but any other change to a mockup must be repeated in its copy.

## Sign in

[UC-ACC-03](../requirements/accounts/use-cases/UC-ACC-03-sign-in-with-email.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/sign-in-phone-light.png" width="260" alt="Sign-in on a phone, light: amber beer with foam above the form"> | <img src="mockups/sign-in-phone-dark.png" width="260" alt="Sign-in on a phone, dark: stout with tan foam above the form"> |
| Computer | <img src="mockups/sign-in-desktop-light.png" width="420" alt="Sign-in on a computer, light: beer on the left, form on the right"> | <img src="mockups/sign-in-desktop-dark.png" width="420" alt="Sign-in on a computer, dark: stout on the left, form on the right"> |

| Wrong address or password | Tablet | Phone on its side |
|---|---|---|
| <img src="mockups/sign-in-phone-error.png" width="240" alt="One message above the fields says that the address or password is wrong"> | <img src="mockups/sign-in-tablet.png" width="240" alt="Sign-in on a tablet, with the form centred"> | <img src="mockups/sign-in-phone-sideways.png" width="300" alt="Sign-in in a low window, with a thin bar of beer"> |

The message is the same whatever was wrong (R-ACC-18), so neither field is marked.

| Too many attempts | Admin account | No connection | Account removed |
|---|---|---|---|
| <img src="mockups/sign-in-phone-too-many.png" width="200" alt="A message asks to wait a while and try again"> | <img src="mockups/sign-in-phone-admin.png" width="200" alt="A message says that Admin accounts can't be used here"> | <img src="mockups/sign-in-phone-offline.png" width="200" alt="A message says to check the connection"> | <img src="mockups/account-phone-removed.png" width="200" alt="The account no longer exists, with buttons to look at beers and to create an account"> |

### Reset the password

[UC-ACC-04](../requirements/accounts/use-cases/UC-ACC-04-recover-access.md)

| Ask | Sent | New password | Link not valid |
|---|---|---|---|
| <img src="mockups/reset-phone-ask.png" width="200" alt="A field for the email address, and Google as another way in"> | <img src="mockups/reset-phone-sent.png" width="200" alt="The link is on its way, with what to do if it doesn't arrive"> | <img src="mockups/reset-phone-new.png" width="200" alt="A field for the new password"> | <img src="mockups/reset-phone-invalid.png" width="200" alt="The link no longer works, with a button to send a new one"> |

- "Sent" says the same whether or not the address has an account, so it doesn't reveal who uses Hoppd.

### While Hoppd starts

| Light | Dark | Unexpected error |
|---|---|---|
| <img src="mockups/start-phone-light.png" width="200" alt="Only the name Hoppd in the middle"> | <img src="mockups/start-phone-dark.png" width="200" alt="Only the name Hoppd in the middle, dark"> | <img src="mockups/start-phone-error.png" width="200" alt="Hoppd ran into a problem, with a reference and buttons to try again and to report it"> |

- An unexpected error can happen on any screen, not only at the start. Its reference helps to find it ([ADR 0015](../adr/0015-error-handling.md)).

## Sign up

[UC-ACC-01](../requirements/accounts/use-cases/UC-ACC-01-sign-up-with-email.md), [UC-ACC-02](../requirements/accounts/use-cases/UC-ACC-02-continue-with-google.md) and [UC-ACC-05](../requirements/accounts/use-cases/UC-ACC-05-link-google.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/sign-up-phone-light.png" width="260" alt="Completed sign-up on a phone, light, with a full glass"> | <img src="mockups/sign-up-phone-dark.png" width="260" alt="Completed sign-up on a phone, dark, with a full glass"> |
| Computer | <img src="mockups/sign-up-desktop-light.png" width="420" alt="Completed sign-up on a computer, light, with space for the CAPTCHA"> | <img src="mockups/sign-up-desktop-dark.png" width="420" alt="Completed sign-up on a computer, dark, with space for the CAPTCHA"> |

| Empty | Errors | 320 px, `pt-PT` | Text at twice its size |
|---|---|---|---|
| <img src="mockups/sign-up-phone-empty.png" width="200" alt="Empty sign-up, with a low level of beer"> | <img src="mockups/sign-up-phone-error.png" width="200" alt="Sign-up with an error under each field"> | <img src="mockups/sign-up-phone-320-pt.png" width="200" alt="Sign-up in Portuguese on the narrowest phone"> | <img src="mockups/sign-up-phone-large-text.png" width="200" alt="Sign-up with text at twice its normal size"> |

| Finish with Google | Link Google | CAPTCHA failed |
|---|---|---|
| <img src="mockups/sign-up-phone-google.png" width="200" alt="Only a username and the 18 or older box are left"> | <img src="mockups/sign-up-phone-link-google.png" width="200" alt="An offer to add Google as another way in, or not now"> | <img src="mockups/sign-up-phone-check-failed.png" width="200" alt="A message above the button says that nothing typed was lost"> |

- The CAPTCHA is only on the web (R-ACC-09). The dashed box keeps its place, because Cloudflare draws it.
- The cross closes the screen and returns to looking around without an account (R-ACC-29).

## Home

[UC-CAT-01](../requirements/catalog/use-cases/UC-CAT-01-find-beers.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/home-phone-light.png" width="260" alt="Three rows of beers to slide sideways, then the list of all beers, light"> | <img src="mockups/home-phone-dark.png" width="260" alt="Three rows of beers to slide sideways, then the list of all beers, dark"> |
| Computer | <img src="mockups/home-desktop-light.png" width="420" alt="Three rows of beers and then all beers as cards, with filters at the side, light"> | <img src="mockups/home-desktop-dark.png" width="420" alt="Three rows of beers and then all beers as cards, with filters at the side, dark"> |

| Filtered | Nothing found | Loading | No connection |
|---|---|---|---|
| <img src="mockups/home-phone-filtered.png" width="170" alt="Three filters in use, each with a cross to remove it"> | <img src="mockups/home-phone-none.png" width="170" alt="No beers match, with a button to clear the filters"> | <img src="mockups/home-phone-loading.png" width="170" alt="Shapes in place of the beers"> | <img src="mockups/home-phone-offline.png" width="170" alt="The beers couldn't be loaded, with a button to try again"> |

| 320 px, `pt-PT` | Text at twice its size | Tablet |
|---|---|---|
| <img src="mockups/home-phone-320-pt.png" width="200" alt="Filtered beers in Portuguese on the narrowest phone"> | <img src="mockups/home-phone-large-text.png" width="200" alt="Home with text at twice its normal size: names wrap, and each card grows"> | <img src="mockups/home-tablet.png" width="280" alt="Home on a tablet, with the navigation at the side and the beers in two columns"> |

- The three [highlights](../../GLOSSARY.md) come before all beers, and are hidden while filtering (R-CAT-46 to R-CAT-50). Someone without friends doesn't see Rated by friends. Which beers are in each is invented.
- The images of Home are taller than a screen, to show the start of the list.
- With large text, the labels of the navigation, the bell and the small icons stay small in the image. In Hoppd they grow too ([NFR-27](../requirements/non-functional.md)).
- A card shows everyone's average, and the User's own if they rated the beer.
- The button beside the number of beers changes the order. It starts at name, and in search at best match (R-CAT-38).
- The button before it switches between a list and a grid (R-CAT-51). Its icon shows the view it leads to.
- "Nothing found" also offers to add the missing beer (UC-CAT-01, 2a).

### Search

Search is in the navigation, and not on Home (decided 2026-12-26). It is a screen of its own, like Home (R-CAT-52 to R-CAT-56).

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/search-phone-light.png" width="260" alt="Search for bock, with one brewery and then the beers, light"> | <img src="mockups/search-phone-dark.png" width="260" alt="Search for bock, with one brewery and then the beers, dark"> |
| Computer | <img src="mockups/search-desktop-light.png" width="420" alt="Search for bock, with one brewery and then the beers as cards, light"> | <img src="mockups/search-desktop-dark.png" width="420" alt="Search for bock, with one brewery and then the beers as cards, dark"> |

| Beers | Beers as a grid | Breweries | Before typing | Nothing found |
|---|---|---|---|---|
| <img src="mockups/search-phone-beers.png" width="170" alt="Only beers, with filters, view and order"> | <img src="mockups/search-phone-beers-grid.png" width="170" alt="Only beers, in two columns of small cards"> | <img src="mockups/search-phone-breweries.png" width="170" alt="Only breweries, each with its country and number of beers"> | <img src="mockups/search-phone-empty.png" width="170" alt="An empty search field, and what can be typed"> | <img src="mockups/search-phone-none.png" width="170" alt="Nothing found, with a button to add a missing beer"> |

<img src="mockups/search-desktop-beers-list.png" width="420" alt="Only beers on a computer, as a list with filters at the side">

- All, Beers and Breweries say how many match, so nobody has to look in each.
- Breweries come first in All because there are few. With more than 3, a link leads to the rest. It isn't drawn.
- A brewery without an image shows its first letter.
- The cross in the field clears the text.
- On a phone, the icon at the end of the field scans a barcode ([UC-CAT-05](../requirements/catalog/use-cases/UC-CAT-05-scan-barcode.md)). Computers don't have it (R-CAT-57).
- On a computer, the filters are at the side under Beers only, because breweries have none.
- Loading and no connection look as on Home.

### Add

The plus in the navigation opens a menu, with three choices on a phone and two on a computer (decided 2026-12-26).

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/add-phone-light.png" width="260" alt="The plus is now a cross, with a menu above it: rate a beer, add a missing beer, scan a beer, light"> | <img src="mockups/add-phone-dark.png" width="260" alt="The plus is now a cross, with a menu above it: rate a beer, add a missing beer, scan a beer, dark"> |
| Computer | <img src="mockups/add-desktop-light.png" width="420" alt="The menu below the plus in the top bar, without scanning"> | |

- **Rate a beer** first asks [which beer](#choose-the-beer), and then opens [the rating](#rate-a-beer) ([UC-RAT-01](../requirements/ratings/use-cases/UC-RAT-01-rate-beer.md)).
- **Add a missing beer** opens [the form for a new beer](#add-a-beer).
- **Scan a beer** is only on phones and tablets. It opens [the camera](#scan-a-beer).
- The cross, a press outside, Escape and Android's back close the menu.

### Filters

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/filters-phone-light.png" width="260" alt="Sheet with the filters, light"> | <img src="mockups/filters-phone-dark.png" width="260" alt="Sheet with the filters, dark"> |

- The button says how many beers will show, so nobody chooses their way to an empty list by surprise.
- Styles appear once a family is chosen.
- ABV and rating are chosen with the [slider](design-system.md#first-widgets), or typed in the fields below it.
- For a rating, the visitor first chooses whose and which score (R-CAT-35). Friends, Mine, and the filters for friends and Shelves are only for signed-in Users (R-CAT-36, R-CAT-42).

### Styles

[UC-CAT-02](../requirements/catalog/use-cases/UC-CAT-02-browse-by-style.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/styles-phone-light.png" width="260" alt="The families of styles, each with how many it has, light"> | <img src="mockups/styles-phone-dark.png" width="260" alt="The families of styles, each with how many it has, dark"> |

| A family | A style | No beers |
|---|---|---|
| <img src="mockups/styles-phone-family.png" width="240" alt="A description, the styles of the family, others that also belong here, and its beers"> | <img src="mockups/styles-phone-style.png" width="240" alt="A description, typical ABV, bitterness and colour, similar styles and beers"> | <img src="mockups/styles-phone-none.png" width="240" alt="No beers of this style yet, with a button to add a missing one"> |

- "Also here" has styles whose main family is another one.
- The descriptions and typical values are only examples.

## A beer

[UC-CAT-03](../requirements/catalog/use-cases/UC-CAT-03-view-beer.md), [UC-RAT-05](../requirements/ratings/use-cases/UC-RAT-05-view-my-ratings.md) and [UC-RAT-06](../requirements/ratings/use-cases/UC-RAT-06-view-ratings.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/beer-phone-rated-light.png" width="260" alt="A beer with its facts, a choice between Everyone, Friends and You, everyone's averages and a friend's review, light"> | <img src="mockups/beer-phone-rated-dark.png" width="260" alt="A beer with its facts, a choice between Everyone, Friends and You, everyone's averages and a friend's review, dark"> |
| Computer | <img src="mockups/beer-desktop-rated-light.png" width="420" alt="A beer beside the list it was opened from, with ratings and reviews, light"> | <img src="mockups/beer-desktop-rated-dark.png" width="420" alt="A beer beside the list it was opened from, with ratings and reviews, dark"> |

| Friends | You | No friend rated it |
|---|---|---|
| <img src="mockups/beer-phone-ratings-friends.png" width="240" alt="Friends is chosen: their average of 4.50 and one friend's rating"> | <img src="mockups/beer-phone-ratings-you.png" width="240" alt="You is chosen: the User's average of 3.67 and their two ratings, each with a link to edit it"> | <img src="mockups/beer-phone-ratings-no-friends.png" width="240" alt="Friends is chosen, and a text says there are no ratings from friends yet"> |

| No ratings | No photo, brewed together | Not available |
|---|---|---|
| <img src="mockups/beer-phone-no-ratings.png" width="240" alt="A beer that nobody rated, with a button to rate it"> | <img src="mockups/beer-phone-short.png" width="240" alt="A beer by two breweries, with a bottle without a label, the ABV and the country"> | <img src="mockups/beer-phone-gone.png" width="240" alt="The beer isn't available, with a button to search"> |

- The scores are those of the [worked example](../requirements/ratings/README.md#worked-example), seen by Ana, who is a friend of Rui. They aren't Super Bock's real ones. The review and its tags are invented.
- **Everyone, Friends and You** choose whose ratings show (R-RAT-48). The page starts on Everyone.
- The averages by vessel, such as bottle or can, open and close with their link.
- The three dots open a menu, where adding to collections and sharing are (R-SOC-31).
- Favourite appears only once the User has rated the beer (R-COL-04).
- The example has no IBU and no property tags, so neither shows. Its description is translated from the Portuguese one in the old app. What it comes in was given by the maintainer.
- On a computer, the list is the search it was opened from.
- "Not available" is the same whether the beer doesn't exist or is hidden (US-CAT-03).

[UC-SOC-14](../requirements/social/use-cases/UC-SOC-14-share-beer.md) and [UC-RAT-09](../requirements/ratings/use-cases/UC-RAT-09-report-review.md):

| Menu | Share | Report a review |
|---|---|---|
| <img src="mockups/beer-phone-menu.png" width="240" alt="A sheet to add the beer to collections or share it"> | <img src="mockups/beer-phone-share.png" width="240" alt="The share card with the beer and its average, and buttons to share, copy the link or save the picture"> | <img src="mockups/review-phone-report.png" width="240" alt="Three reasons to report a review: spam, offensive or not about the beer"> |

## A brewery

[UC-CAT-04](../requirements/catalog/use-cases/UC-CAT-04-view-brewery.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/brewery-phone-light.png" width="260" alt="A brewery with its beers and collaborations, light"> | <img src="mockups/brewery-phone-dark.png" width="260" alt="A brewery with its beers and collaborations, dark"> |
| Computer | <img src="mockups/brewery-desktop-light.png" width="420" alt="A brewery at the side, with its beers as cards, light"> | <img src="mockups/brewery-desktop-dark.png" width="420" alt="A brewery at the side, with its beers as cards, dark"> |

| With a logo, light | With a logo, dark | With a logo, on a computer |
|---|---|---|
| <img src="mockups/brewery-phone-logo-light.png" width="200" alt="A brewery with its logo above its name, light"> | <img src="mockups/brewery-phone-logo-dark.png" width="200" alt="A brewery with its logo above its name, dark"> | <img src="mockups/brewery-desktop-logo.png" width="420" alt="A brewery with its logo at the side"> |

- Whatever is missing is left out, as here the city, website, description and collaborations.
- With a single beer there is no Filters button.

## Rate a beer

[UC-RAT-01](../requirements/ratings/use-cases/UC-RAT-01-rate-beer.md), [UC-RAT-02](../requirements/ratings/use-cases/UC-RAT-02-write-review.md), [UC-RAT-03](../requirements/ratings/use-cases/UC-RAT-03-edit-rating.md), [UC-RAT-04](../requirements/ratings/use-cases/UC-RAT-04-delete-rating.md) and [UC-RAT-07](../requirements/ratings/use-cases/UC-RAT-07-suggest-tag.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/rate-phone-light.png" width="260" alt="Three scores given with stars, the overall score, the date and the vessel, light"> | <img src="mockups/rate-phone-dark.png" width="260" alt="Three scores given with stars, the overall score, the date and the vessel, dark"> |
| Computer | <img src="mockups/rate-desktop-light.png" width="420" alt="The same form in a dialog over the beer, light"> | <img src="mockups/rate-desktop-dark.png" width="420" alt="The same form in a dialog over the beer, dark"> |

| New | Score missing | 320 px, `pt-PT` |
|---|---|---|
| <img src="mockups/rate-phone-new.png" width="200" alt="The form before any score is given"> | <img src="mockups/rate-phone-missing.png" width="200" alt="A note below aftertaste asks for its score"> | <img src="mockups/rate-phone-320-pt.png" width="180" alt="The form in Portuguese on the narrowest phone"> |

| Edit | Delete | Delete the last one | Leave unsaved |
|---|---|---|---|
| <img src="mockups/rate-phone-edit.png" width="200" alt="The form filled in, with a review, tags and a button to delete the rating"> | <img src="mockups/rate-phone-delete.png" width="200" alt="A sheet says that the beer stays in Rated Beers, because there are other ratings"> | <img src="mockups/rate-phone-delete-last.png" width="200" alt="A sheet says that the beer also leaves Rated Beers and Favourites"> | <img src="mockups/rate-phone-leave.png" width="200" alt="A sheet asks whether to keep rating or lose the scores and the review"> |

| Tags | Suggest a tag | Too many suggestions |
|---|---|---|
| <img src="mockups/rate-phone-tags.png" width="240" alt="The chosen tags, then all the others"> | <img src="mockups/rate-phone-tag-suggest.png" width="240" alt="No tag has that name, with a button to suggest it"> | <img src="mockups/rate-phone-tag-limit.png" width="240" alt="10 suggestions are waiting, and the other tags can still be used"> |

- Tags appear once the review has text, because they can't be added without it (R-RAT-20). "Edit" shows them.

### Choose the beer

What "Rate a beer" in the Add menu opens (UC-RAT-01, 1b). It works like Search, but choosing a beer opens the rating at once (decided 2026-12-26).

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/rate-choose-phone-light.png" width="260" alt="A search field with a scan icon, then beers on the User's Shelves and on their Wishlist, light"> | <img src="mockups/rate-choose-phone-dark.png" width="260" alt="A search field with a scan icon, then beers on the User's Shelves and on their Wishlist, dark"> |
| Computer | <img src="mockups/rate-choose-desktop-light.png" width="420" alt="The same in a dialog, without scanning, light"> | <img src="mockups/rate-choose-desktop-dark.png" width="420" alt="The same in a dialog, without scanning, dark"> |

| Typed | Nothing found | Nothing to suggest | Typed, on a computer |
|---|---|---|---|
| <img src="mockups/rate-choose-phone-typed.png" width="200" alt="Beers that match, with a button at the bottom to add a missing one"> | <img src="mockups/rate-choose-phone-not-found.png" width="200" alt="Nothing found, with a button to add a missing beer"> | <img src="mockups/rate-choose-phone-no-suggestions.png" width="200" alt="An empty glass, and a text that says to type part of the name"> | <img src="mockups/rate-choose-desktop-typed.png" width="420" alt="The matching beers in the dialog, with the same button at the bottom"> |

- Only beers are listed, because breweries can't be rated.
- Before anything is typed, it suggests beers the User hasn't rated yet (R-RAT-50).
- On a computer, the dialog then becomes the rating.

## Add a beer

[UC-CAT-06](../requirements/catalog/use-cases/UC-CAT-06-submit-beer.md) and [UC-CAT-07](../requirements/catalog/use-cases/UC-CAT-07-submit-brewery.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/add-beer-phone-light.png" width="260" alt="The form for a missing beer: name, brewery, family, style, ABV and country, then the optional details, light"> | <img src="mockups/add-beer-phone-dark.png" width="260" alt="The form for a missing beer: name, brewery, family, style, ABV and country, then the optional details, dark"> |
| Computer | <img src="mockups/add-beer-desktop-light.png" width="420" alt="The same form in a dialog with two columns, light"> | <img src="mockups/add-beer-desktop-dark.png" width="420" alt="The same form in a dialog with two columns, dark"> |

| Similar names | Family changed | Details missing | Leaving |
|---|---|---|---|
| <img src="mockups/add-beer-phone-similar.png" width="200" alt="Three beers with similar names below the name"> | <img src="mockups/add-beer-phone-family.png" width="200" alt="A note below the family says that it changed, and why"> | <img src="mockups/add-beer-phone-missing.png" width="200" alt="Notes below brewery, ABV and country say what to do"> | <img src="mockups/add-beer-phone-leave.png" width="200" alt="A sheet asks whether to leave and lose what was filled in"> |

| Choose a brewery | Add a brewery | Added | 10 waiting |
|---|---|---|---|
| <img src="mockups/add-beer-phone-brewery.png" width="200" alt="Breweries found by name, with a button to add a missing one"> | <img src="mockups/add-brewery-phone.png" width="200" alt="The form for a missing brewery"> | <img src="mockups/add-beer-phone-added.png" width="200" alt="The new beer, with a note that it is waiting to be checked, and a button to rate it"> | <img src="mockups/add-beer-phone-limit.png" width="200" alt="The limit is reached, with a button to see the submissions"> |

| Photo chosen | Photo not possible | Similar breweries | 320 px, `pt-PT` |
|---|---|---|---|
| <img src="mockups/add-beer-phone-photo.png" width="200" alt="The form with a photo, and buttons to change or remove it"> | <img src="mockups/add-beer-phone-photo-failed.png" width="200" alt="A message says that the photo is too large, and that the beer can be added without it"> | <img src="mockups/add-brewery-phone-similar.png" width="200" alt="Below the name, a brewery that may be the same"> | <img src="mockups/add-beer-phone-320-pt.png" width="200" alt="The form in Portuguese on the narrowest phone, with ABV above country"> |

| Choose the family | Choose the style | Choose the country |
|---|---|---|
| <img src="mockups/add-beer-phone-choose-family.png" width="240" alt="A list of families with one chosen"> | <img src="mockups/add-beer-phone-style.png" width="240" alt="The styles of the family, starting with: I don't know"> | <img src="mockups/add-beer-phone-country.png" width="240" alt="A search field and countries with their flags"> |

- What is needed comes first. Everything below "More, if you know it" is optional.
- Similar beers show while the name is typed, and never block (R-CAT-39). Pressing one opens it.
- After a scan, the barcode is filled in, and the name if it is known.
- Going back from the brewery keeps everything typed for the beer.
- The example beers are treated as missing. Sagres Bohemia is from the old app, its description is shortened, and Letra Berliner is invented.

### Beers you added

[UC-CAT-08](../requirements/catalog/use-cases/UC-CAT-08-edit-submission.md), [UC-CAT-09](../requirements/catalog/use-cases/UC-CAT-09-view-my-submissions.md) and [UC-CAT-10](../requirements/catalog/use-cases/UC-CAT-10-withdraw-submission.md)

| All of them | One that waits | Its menu | Withdraw |
|---|---|---|---|
| <img src="mockups/added-phone-list.png" width="200" alt="Beers and breweries the User added, each waiting, accepted, already here or not accepted"> | <img src="mockups/added-phone-beer.png" width="200" alt="A beer with a note that only the User can see it until it is checked"> | <img src="mockups/added-phone-menu.png" width="200" alt="A sheet to edit the beer, add it to collections or withdraw it"> | <img src="mockups/added-phone-withdraw.png" width="200" alt="A sheet says that the beer and the User's ratings of it are deleted"> |

- Editing opens the form above, filled in.

## Scan a beer

[UC-CAT-05](../requirements/catalog/use-cases/UC-CAT-05-scan-barcode.md), only on phones and tablets (R-CAT-57)

| Camera | Type the digits | Not valid | No camera |
|---|---|---|---|
| <img src="mockups/scan-phone-camera.png" width="200" alt="The camera pointed at the barcode of a bottle, with a button to type the digits"> | <img src="mockups/scan-phone-digits.png" width="200" alt="A field for the digits, with a button to go back to the camera"> | <img src="mockups/scan-phone-digits-invalid.png" width="200" alt="A note below the digits says that they aren't a valid barcode"> | <img src="mockups/scan-phone-no-camera.png" width="200" alt="Hoppd can't use the camera, with a field for the digits"> |

| Unknown barcode, light | Unknown barcode, dark | No name found | Confirm the beer |
|---|---|---|---|
| <img src="mockups/scan-phone-unknown-light.png" width="200" alt="Beers that match the product's name, with a button to add a missing one, light"> | <img src="mockups/scan-phone-unknown-dark.png" width="200" alt="Beers that match the product's name, with a button to add a missing one, dark"> | <img src="mockups/scan-phone-no-name.png" width="200" alt="An empty search field, and a button to add a missing beer"> | <img src="mockups/scan-phone-confirm.png" width="200" alt="A sheet asks whether the barcode belongs to the chosen beer"> |

| Tablet | Without an account |
|---|---|
| <img src="mockups/scan-tablet.png" width="240" alt="The camera on a tablet, with a button to type the digits"> | <img src="mockups/scan-phone-signed-out.png" width="240" alt="The barcode is unknown, with buttons to sign in, create an account or scan another"> |

- A known barcode opens its beer at once, so it has no screen here.
- The camera screen is dark in both themes, so that the picture stands out.
- The search is filled in with the product's name from Open Food Facts (R-CAT-31).
- The barcode in the examples is invented.

## Profile

[UC-SOC-02](../requirements/social/use-cases/UC-SOC-02-view-profile.md) and [UC-ACC-09](../requirements/accounts/use-cases/UC-ACC-09-edit-profile.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/profile-phone-light.png" width="260" alt="The User's own profile, with friends, favourites, collections and ratings, light"> | <img src="mockups/profile-phone-dark.png" width="260" alt="The User's own profile, with friends, favourites, collections and ratings, dark"> |
| Computer | <img src="mockups/profile-desktop-light.png" width="420" alt="The User at the side, with favourites, collections and ratings beside them, light"> | <img src="mockups/profile-desktop-dark.png" width="420" alt="The User at the side, with favourites, collections and ratings beside them, dark"> |

| A friend | Hidden | Edit profile |
|---|---|---|
| <img src="mockups/profile-phone-friend.png" width="240" alt="A friend's profile, with their five favourites, collections and ratings"> | <img src="mockups/profile-phone-hidden.png" width="240" alt="A username, a button to add them, and one collection they share"> | <img src="mockups/profile-phone-edit.png" width="240" alt="A form with photo, username, bio and country"> |

| Choose favourites | Five chosen | From a beer's page, with five |
|---|---|---|
| <img src="mockups/favourites-phone-edit.png" width="240" alt="The beers the User rated, with three ticked"> | <img src="mockups/favourites-phone-full.png" width="240" alt="Five beers ticked, and the rest without a box"> | <img src="mockups/favourites-phone-replace.png" width="240" alt="A sheet that asks which favourite to replace"> |

- Favourites are a section of the profile and not a collection card. Each beer is shown, at most 5, and opens its page (R-COL-40).
- They are chosen only from beers the User rated ([UC-COL-16](../requirements/collections/use-cases/UC-COL-16-choose-favourites.md)). "Add" and "Edit" open the same screen, and show only on one's own profile.
- The profile shows ratings, newest added first (R-SOC-03), so a beer rated twice appears twice.
- "Hidden" doesn't say whether the profile is friends only or private (R-SOC-04).
- Removing a friend is in the three dots.
- People, dates and reviews are invented. The scores are those shown in the other mockups.

### Notifications

[UC-ACC-14](../requirements/accounts/use-cases/UC-ACC-14-view-notifications.md). The bell at the top of Home opens them.

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/notifications-phone-light.png" width="260" alt="Three new notifications with a dot and bold text, then those already read, light"> | <img src="mockups/notifications-phone-dark.png" width="260" alt="Three new notifications with a dot and bold text, then those already read, dark"> |

| None | Gone |
|---|---|
| <img src="mockups/notifications-phone-none.png" width="240" alt="Nothing new yet, and what shows up here"> | <img src="mockups/notifications-phone-gone.png" width="240" alt="What the notification was about is no longer available"> |

### Collections

All of the [Collections use cases](../requirements/collections/README.md), UC-COL-01 to UC-COL-15

| All of them | In dark | Rated Beers | New |
|---|---|---|---|
| <img src="mockups/collections-phone.png" width="200" alt="An invitation, then the User's collections, then those shared with them"> | <img src="mockups/collections-phone-dark.png" width="200" alt="The same list in dark"> | <img src="mockups/collection-phone-rated-beers.png" width="200" alt="Beer cards with the date each was added"> | <img src="mockups/collection-phone-new.png" width="200" alt="A form with name, description and who can see it"> |

| With members | In dark | Someone else's | Empty |
|---|---|---|---|
| <img src="mockups/collection-phone-members.png" width="200" alt="A collection with members, and who added each beer"> | <img src="mockups/collection-phone-members-dark.png" width="200" alt="The same collection in dark"> | <img src="mockups/collection-phone-other.png" width="200" alt="A collection seen by a visitor, with its owner and without members"> | <img src="mockups/collection-phone-empty.png" width="200" alt="An empty glass and a button to add a beer"> |

| Add a beer | Beer removed | Menu | Share |
|---|---|---|---|
| <img src="mockups/collection-phone-add.png" width="200" alt="A beer and the collections it can be added to, with one marked as already having it"> | <img src="mockups/collection-phone-removed.png" width="200" alt="The collection without the beer, and a bar at the bottom to undo"> | <img src="mockups/collection-phone-menu.png" width="200" alt="A sheet to edit, change who can see it, share, hand over or delete"> | <img src="mockups/collection-phone-share.png" width="200" alt="A sheet with the link and who can open it"> |

| Members | A member | Invite | Invitation |
|---|---|---|---|
| <img src="mockups/collection-phone-member-list.png" width="200" alt="Members with what they can do, and an open invitation"> | <img src="mockups/collection-phone-member.png" width="200" alt="Four switches, one for each permission, and a way to remove the member"> | <img src="mockups/collection-phone-invite.png" width="200" alt="Friends to choose, and what they will be able to do"> | <img src="mockups/collection-phone-invitation.png" width="200" alt="An invitation with the collection, its members and what the User may do"> |

| Hand over | Delete |
|---|---|
| <img src="mockups/collection-phone-hand-over.png" width="200" alt="A sheet to choose the next owner"> | <img src="mockups/collection-phone-delete.png" width="200" alt="A sheet that says what is lost and offers to hand over instead"> |

| Edit | Name taken | Who can see it | Make it public |
|---|---|---|---|
| <img src="mockups/collection-phone-edit.png" width="200" alt="A form with the name and the description"> | <img src="mockups/collection-phone-edit-taken.png" width="200" alt="A note below the name says that the User already has a collection called that"> | <img src="mockups/collection-phone-visibility.png" width="200" alt="Private, friends only and public"> | <img src="mockups/collection-phone-public.png" width="200" alt="A sheet asks to confirm, because everyone will see it with the User's username"> |

| Menu of a beer | A beer that waits | Remove a member | Leave |
|---|---|---|---|
| <img src="mockups/collection-phone-beer-menu.png" width="200" alt="A sheet to see the beer or remove it from the collection"> | <img src="mockups/collection-phone-waiting.png" width="200" alt="A beer with a line that says only the User sees it here"> | <img src="mockups/collection-phone-remove-member.png" width="200" alt="A sheet says that the beers they added stay"> | <img src="mockups/collection-phone-leave.png" width="200" alt="A sheet says that coming back needs an invitation"> |

<img src="mockups/collections-desktop-light.png" width="420" alt="The list of collections on a computer, beside the profile"> <img src="mockups/collections-desktop-dark.png" width="420" alt="The same list in dark">

<img src="mockups/collection-desktop-members.png" width="420" alt="A collection on a computer, with its members at the side and its beers as cards"> <img src="mockups/collection-desktop-members-dark.png" width="420" alt="The same collection in dark">

- A collection uses the beer card, with a line for the date added and, if it has members, who added the beer (R-COL-13).
- The three dots only show what the person may do. A member sees "Leave" instead of handing over and deleting (R-COL-31).
- The three dots of a beer remove it from the collection. They show only on beers the User may remove, and never in Rated Beers.
- A collection that already has the beer can't be chosen, and says so.
- Permissions are saved as soon as a switch changes.
- Deleting with members says how many lose the collection, and offers to hand it over ([UC-COL-06](../requirements/collections/use-cases/UC-COL-06-delete-collection.md)).

### Friends

[UC-SOC-01](../requirements/social/use-cases/UC-SOC-01-find-user.md), [UC-SOC-07](../requirements/social/use-cases/UC-SOC-07-view-friends.md), [UC-SOC-08](../requirements/social/use-cases/UC-SOC-08-remove-friend.md) and [UC-SOC-09](../requirements/social/use-cases/UC-SOC-09-share-invite-link.md)

| Friends | Find people | Invite link | No friends yet |
|---|---|---|---|
| <img src="mockups/friends-phone.png" width="200" alt="Requests received and sent, then three friends"> | <img src="mockups/friends-phone-find.png" width="200" alt="People whose username has the typed letters, with friends first"> | <img src="mockups/friends-phone-invite.png" width="200" alt="A QR code, the link, and buttons to share and copy it"> | <img src="mockups/friends-phone-none.png" width="200" alt="Buttons to find people and to share the invite link"> |

| Menu of a friend | Remove a friend |
|---|---|
| <img src="mockups/friend-phone-menu.png" width="240" alt="A sheet to share the profile or remove the friend"> | <img src="mockups/friend-phone-remove.png" width="240" alt="A sheet says what both lose and what stays"> |

<img src="mockups/friends-desktop.png" width="420" alt="Friends on a computer, beside the User's profile">

- The QR code is always dark on white, in both themes, so that every camera can read it. The address in it is only an example.

### Settings

[UC-SOC-03](../requirements/social/use-cases/UC-SOC-03-change-visibility.md), [UC-ACC-06](../requirements/accounts/use-cases/UC-ACC-06-unlink-google.md), [UC-ACC-07](../requirements/accounts/use-cases/UC-ACC-07-change-password.md), [UC-ACC-08](../requirements/accounts/use-cases/UC-ACC-08-sign-out.md), [UC-ACC-10](../requirements/accounts/use-cases/UC-ACC-10-link-splitwise.md), [UC-ACC-11](../requirements/accounts/use-cases/UC-ACC-11-unlink-splitwise.md), [UC-ACC-12](../requirements/accounts/use-cases/UC-ACC-12-change-language-or-theme.md), [UC-ACC-13](../requirements/accounts/use-cases/UC-ACC-13-choose-push-notifications.md), [UC-ACC-15](../requirements/accounts/use-cases/UC-ACC-15-export-data.md), [UC-ACC-16](../requirements/accounts/use-cases/UC-ACC-16-delete-account.md), [UC-ACC-17](../requirements/accounts/use-cases/UC-ACC-17-read-privacy-policy.md) and [UC-ACC-18](../requirements/accounts/use-cases/UC-ACC-18-report-problem.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/settings-phone-light.png" width="260" alt="Settings in groups: app, privacy, account and help, light"> | <img src="mockups/settings-phone-dark.png" width="260" alt="Settings in groups: app, privacy, account and help, dark"> |

| Who can see your profile | Push notifications | Sign out | Delete account |
|---|---|---|---|
| <img src="mockups/settings-phone-visibility.png" width="200" alt="Public, friends only and private, and what the choice covers"> | <img src="mockups/settings-phone-push.png" width="200" alt="A switch for the device, and five for what to send"> | <img src="mockups/settings-phone-sign-out.png" width="200" alt="A sheet that asks whether to sign out here or everywhere"> | <img src="mockups/settings-phone-delete.png" width="200" alt="What goes, what stays, and a field to type the username"> |

<img src="mockups/settings-desktop.png" width="420" alt="Settings at the side of a computer screen, with the open one beside them">

| Make it public | Password | Language | Theme |
|---|---|---|---|
| <img src="mockups/settings-phone-public.png" width="200" alt="A sheet asks to confirm, because everyone will see the profile and its ratings"> | <img src="mockups/settings-phone-password.png" width="200" alt="The current password and the new one"> | <img src="mockups/settings-phone-language.png" width="200" alt="English or Portuguese, only on this device"> | <img src="mockups/settings-phone-theme.png" width="200" alt="Same as the device, light or dark"> |

| Google | Google is the only way in | Export your data | The file is ready |
|---|---|---|---|
| <img src="mockups/settings-phone-google-linked.png" width="200" alt="Google is linked, with a button to unlink it"> | <img src="mockups/settings-phone-google-only.png" width="200" alt="Google can't be unlinked, because it is the only way into the account"> | <img src="mockups/settings-phone-export.png" width="200" alt="What the file has and leaves out, with a button to prepare it"> | <img src="mockups/settings-phone-export-ready.png" width="200" alt="The name and size of the file, with a button to save it"> |

| Link Splitwise | Splitwise linked | Unlink Splitwise |
|---|---|---|
| <img src="mockups/settings-phone-splitwise-link.png" width="240" alt="What Hoppd keeps and what Splitwise gets, with a button to agree"> | <img src="mockups/settings-phone-splitwise-linked.png" width="240" alt="Splitwise is linked, with a button to unlink it"> | <img src="mockups/settings-phone-splitwise-unlink.png" width="240" alt="A sheet says that sends can no longer be undone from Hoppd"> |

| Privacy policy | The policy changed | Report a problem |
|---|---|---|
| <img src="mockups/settings-phone-privacy.png" width="240" alt="The policy in short sections"> | <img src="mockups/privacy-phone-changed.png" width="240" alt="A sheet says what is new, with buttons to read it or close"> | <img src="mockups/settings-phone-report.png" width="240" alt="What the email starts with, and the address for those without an email app"> |

- Choosing Public asks to confirm first (UC-SOC-03, 2a).
- The text of the privacy policy is only a sketch. What it must say is in R-ACC-45. The contact address is an example, because the real one isn't decided.

### Updates

Only on Android ([ADR 0016](../adr/0016-versioning-and-changelog.md))

| Available | Needed | Downloading |
|---|---|---|
| <img src="mockups/update-phone-available.png" width="240" alt="A sheet over Home with what is new, and buttons to update or wait"> | <img src="mockups/update-phone-needed.png" width="240" alt="A screen that asks to update before going on, with what is new"> | <img src="mockups/update-phone-downloading.png" width="240" alt="The same screen while the update downloads"> |

## Shelves

[UC-SHF-01](../requirements/shelves/use-cases/UC-SHF-01-view-my-shelves.md), [UC-SHF-03](../requirements/shelves/use-cases/UC-SHF-03-create-shelf.md) and [UC-SHF-13](../requirements/shelves/use-cases/UC-SHF-13-answer-invitation.md)

| Light | Dark | On a computer |
|---|---|---|
| <img src="mockups/shelves-phone-light.png" width="240" alt="An invitation, the personal Shelf, two group Shelves and returned beer, light"> | <img src="mockups/shelves-phone-dark.png" width="240" alt="An invitation, the personal Shelf, two group Shelves and returned beer, dark"> | <img src="mockups/shelves-desktop.png" width="420" alt="The same Shelves on a computer, in rows of up to three"> |

| New Shelf | An invitation |
|---|---|
| <img src="mockups/shelf-phone-new.png" width="240" alt="A form with a name and a currency"> | <img src="mockups/shelf-phone-invitation.png" width="240" alt="Who is on the Shelf, what the User will be able to do, and buttons to join or decline"> |

### A Shelf

[UC-SHF-02](../requirements/shelves/use-cases/UC-SHF-02-view-shelf.md) and [UC-SHF-08](../requirements/shelves/use-cases/UC-SHF-08-remove-beer.md)

| | Light | Dark |
|---|---|---|
| Phone | <img src="mockups/shelf-phone-light.png" width="260" alt="A group Shelf with its members, history and four purchases, light"> | <img src="mockups/shelf-phone-dark.png" width="260" alt="A group Shelf with its members, history and four purchases, dark"> |
| Computer | <img src="mockups/shelf-desktop-light.png" width="420" alt="A group Shelf with its members at the side and its purchases beside them, light"> | <img src="mockups/shelf-desktop-dark.png" width="420" alt="A group Shelf with its members at the side and its purchases beside them, dark"> |

| Empty | Remove beer |
|---|---|
| <img src="mockups/shelf-phone-empty.png" width="240" alt="A Shelf without beer, with buttons to add beer and invite friends"> | <img src="mockups/shelf-phone-remove.png" width="240" alt="A sheet that asks how many units, and says that they go back to their buyer"> |

- The owner sees it here. Members see only the buttons for what they may do (R-SHF-36).
- A purchase shows only the units left, not how many were bought (decided 2026-12-26).
| Personal, light | Personal, dark | Returned beer | Move it |
|---|---|---|---|
| <img src="mockups/shelf-phone-personal.png" width="200" alt="The personal Shelf, without members or Splitwise, light"> | <img src="mockups/shelf-phone-personal-dark.png" width="200" alt="The personal Shelf, without members or Splitwise, dark"> | <img src="mockups/shelf-phone-returned.png" width="200" alt="Beer that came back from a Shelf the User left, with a button to move it"> | <img src="mockups/shelf-phone-move.png" width="200" alt="Units and the Shelf to move them to"> |

| Move, other currency | Menu | Rename | Delete |
|---|---|---|---|
| <img src="mockups/shelf-phone-move-currency.png" width="200" alt="The new Shelf is in pounds, so the form asks for a new price"> | <img src="mockups/shelf-phone-menu.png" width="200" alt="A sheet to rename the Shelf, or hand it over and leave"> | <img src="mockups/shelf-phone-rename.png" width="200" alt="The name, and a currency that can't change any more"> | <img src="mockups/shelf-phone-delete.png" width="200" alt="A sheet says that the Shelf, its beer and its history go for good"> |

[UC-SHF-04](../requirements/shelves/use-cases/UC-SHF-04-edit-shelf.md), [UC-SHF-05](../requirements/shelves/use-cases/UC-SHF-05-delete-shelf.md) and [UC-SHF-18](../requirements/shelves/use-cases/UC-SHF-18-move-returned-beer.md) are here too.

- The three dots of a purchase have editing, seeing the beer and removing. Those of the Shelf have renaming, then handing over or leaving. Deleting shows only when nobody else is on the Shelf.
- Purchases, prices and drinks are invented, and agree with each other: 12 Super Bock less two drinks of 2 leaves 8.

### Adding and drinking

[UC-SHF-06](../requirements/shelves/use-cases/UC-SHF-06-add-beer.md), [UC-SHF-07](../requirements/shelves/use-cases/UC-SHF-07-edit-purchase.md), [UC-SHF-09](../requirements/shelves/use-cases/UC-SHF-09-record-drink.md), [UC-SHF-10](../requirements/shelves/use-cases/UC-SHF-10-correct-drink.md) and [UC-SHF-11](../requirements/shelves/use-cases/UC-SHF-11-view-history.md)

| Add beer | Record a drink | Drinks | Removed |
|---|---|---|---|
| <img src="mockups/shelf-phone-add.png" width="200" alt="The chosen beer, then units, price, buyer and notes"> | <img src="mockups/shelf-phone-drink.png" width="200" alt="Units, who drank them, the date and what each owes"> | <img src="mockups/shelf-phone-history.png" width="200" alt="Drinks by day, with who drank, the cost and who recorded them"> | <img src="mockups/shelf-phone-removed.png" width="200" alt="Beer that was removed or returned, with whose it was"> |

| Choose the beer | Menu of a purchase | Edit | Edit, after sending |
|---|---|---|---|
| <img src="mockups/shelf-phone-choose.png" width="200" alt="Beers that match, with scanning in the field and a button to add a missing one"> | <img src="mockups/shelf-phone-beer-menu.png" width="200" alt="A sheet to edit, see the beer or remove it"> | <img src="mockups/shelf-phone-edit-beer.png" width="200" alt="Units, price, buyer and notes, with what changing the price does"> | <img src="mockups/shelf-phone-edit-beer-sent.png" width="200" alt="Price and buyer can't change until the send is undone"> |

| Correct a drink | A drink that was sent | Delete a drink |
|---|---|---|
| <img src="mockups/shelf-phone-edit-drink.png" width="240" alt="Units, who drank and the date, with a button to delete the drink"> | <img src="mockups/shelf-phone-drink-sent.png" width="240" alt="The drink can't change, with a button to undo the send"> | <img src="mockups/shelf-phone-delete-drink.png" width="240" alt="A sheet says that the beer goes back to the Shelf"> |

- Adding beer starts with choosing it. Then comes the form.

### Members and Splitwise

[UC-SHF-12](../requirements/shelves/use-cases/UC-SHF-12-invite-friend.md), [UC-SHF-14](../requirements/shelves/use-cases/UC-SHF-14-change-permissions.md), [UC-SHF-16](../requirements/shelves/use-cases/UC-SHF-16-leave-shelf.md), [UC-SHF-17](../requirements/shelves/use-cases/UC-SHF-17-hand-over-shelf.md), [UC-SHF-19](../requirements/shelves/use-cases/UC-SHF-19-send-to-splitwise.md) and [UC-SHF-20](../requirements/shelves/use-cases/UC-SHF-20-undo-send.md)

| A member | Send to Splitwise |
|---|---|
| <img src="mockups/shelf-phone-member.png" width="240" alt="Five switches for what the member can do, and a row to remove them"> | <img src="mockups/shelf-phone-splitwise.png" width="240" alt="The drinks, what is in the expense, and what is settled by hand"> |

| Invite | Hand over | Leave |
|---|---|---|
| <img src="mockups/shelf-phone-invite.png" width="200" alt="Friends to choose, and what they will be able to do"> | <img src="mockups/shelf-phone-hand-over.png" width="200" alt="A sheet to choose the next owner, with a warning about drinks still to send"> | <img src="mockups/shelf-phone-leave.png" width="200" alt="A sheet says that beer the User bought comes back to them"> |

| Sent | Undo a send |
|---|---|
| <img src="mockups/shelf-phone-sent.png" width="240" alt="What was sent to Splitwise, and who owes what"> | <img src="mockups/shelf-phone-undo-send.png" width="240" alt="A sheet says that the expense is deleted in Splitwise for everyone"> |

- "Sent" in the history lists the User's expenses, where a send is undone (UC-SHF-20). It shows only if they sent any.

## Backoffice

Its own app, only in English and only on a computer ([ADR 0006](../adr/0006-admin-role-and-localhost-backoffice.md)). The menu is at the side, with how many entries wait in each queue. What it shows is invented.

### Sign in and overview

[UC-BO-01](../requirements/backoffice/use-cases/UC-BO-01-sign-in.md) and [UC-BO-03](../requirements/backoffice/use-cases/UC-BO-03-view-overview.md)

| Sign in | Dark |
|---|---|
| <img src="mockups/backoffice-signin-light.png" width="400" alt="Email, password and a button, with no Google and no sign-up"> | <img src="mockups/backoffice-signin-dark.png" width="400" alt="Signing in, dark"> |

| Wrong email or password | Not an Admin |
|---|---|
| <img src="mockups/backoffice-signin-wrong.png" width="400" alt="A message that does not say which of the two is wrong"> | <img src="mockups/backoffice-signin-not-admin.png" width="400" alt="A message that this account can not use the Backoffice"> |

| Overview | Dark |
|---|---|
| <img src="mockups/backoffice-overview-light.png" width="400" alt="Four queues with how many wait and since when, then five totals"> | <img src="mockups/backoffice-overview-dark.png" width="400" alt="The overview, dark"> |

| Nothing waiting |
|---|
| <img src="mockups/backoffice-overview-nothing.png" width="400" alt="An empty glass and a line that nothing is waiting, above the totals"> |

- Personal Shelves equal Users, because every User has one (R-SHF-01).

| Too many attempts |
|---|
| <img src="mockups/backoffice-signin-too-many.png" width="400" alt="A message to wait before trying again"> |

### Beers and breweries

[UC-BO-04](../requirements/backoffice/use-cases/UC-BO-04-review-beer.md), [UC-BO-05](../requirements/backoffice/use-cases/UC-BO-05-review-brewery.md) and [UC-BO-06](../requirements/backoffice/use-cases/UC-BO-06-reject-all-from-user.md)

| Review a beer | Dark |
|---|---|
| <img src="mockups/backoffice-beer-light.png" width="400" alt="The queue, then the beer with its pending brewery, and the buttons at the bottom"> | <img src="mockups/backoffice-beer-dark.png" width="400" alt="Reviewing a beer, dark"> |

| Barcode in use | Brewery rejected |
|---|---|
| <img src="mockups/backoffice-beer-barcode.png" width="400" alt="A message, two possible duplicates, and buttons to merge, move the barcode or take it off"> | <img src="mockups/backoffice-beer-brewery-rejected.png" width="400" alt="Why the beer can not be verified, and a button to choose another brewery"> |

| Changed meanwhile | Review a brewery |
|---|---|
| <img src="mockups/backoffice-beer-changed.png" width="400" alt="A message that nothing was decided, with the new ABV marked"> | <img src="mockups/backoffice-brewery.png" width="400" alt="The brewery, and the beer that uses it"> |

| Reject a beer | Reject a brewery |
|---|---|
| <img src="mockups/backoffice-reject-beer.png" width="400" alt="An optional reason, which the submitter sees"> | <img src="mockups/backoffice-reject-brewery.png" width="400" alt="The same, with a box to also reject its pending beer"> |

| Reject everything from a User |
|---|
| <img src="mockups/backoffice-reject-user.png" width="400" alt="The three entries of one User, with one reason"> |

- "See all from" a User shows only if more than one of their entries is waiting. It opens the list from which all can be rejected.

### Suggested tags

[UC-BO-07](../requirements/backoffice/use-cases/UC-BO-07-decide-suggested-tag.md)

| A tag | Name taken |
|---|---|
| <img src="mockups/backoffice-tag.png" width="400" alt="The corrected name, an optional Portuguese name and similar tags"> | <img src="mockups/backoffice-tag-taken.png" width="400" alt="A note that the name exists, and buttons to merge or reject"> |

### Barcode links

[UC-BO-08](../requirements/backoffice/use-cases/UC-BO-08-decide-barcode-link.md)

| Different beers | One beer |
|---|---|
| <img src="mockups/backoffice-barcode-different.png" width="400" alt="Two beers to choose from, with who linked each"> | <img src="mockups/backoffice-barcode-one.png" width="400" alt="The beer and who linked it"> |

### Reviews

[UC-BO-09](../requirements/backoffice/use-cases/UC-BO-09-settle-reported-review.md) and [UC-BO-10](../requirements/backoffice/use-cases/UC-BO-10-restore-review.md)

| Reported | Hide |
|---|---|
| <img src="mockups/backoffice-review.png" width="400" alt="The review, its author, and how many people gave each reason"> | <img src="mockups/backoffice-review-hide.png" width="400" alt="Three reasons, with the most reported one chosen"> |

| Hidden |
|---|
| <img src="mockups/backoffice-review-hidden.png" width="400" alt="A hidden review that its author changed, and a button to restore it"> |

### An empty queue

| Nothing left |
|---|
| <img src="mockups/backoffice-queue-empty.png" width="400" alt="An empty glass, a line that no tags are waiting, and a link to the next queue"> |

### Finding beers and breweries

[UC-BO-11](../requirements/backoffice/use-cases/UC-BO-11-find-beer-or-brewery.md)

| Beers | Dark |
|---|---|
| <img src="mockups/backoffice-beers-light.png" width="400" alt="A search, five filters, and a table with what each beer is missing"> | <img src="mockups/backoffice-beers-dark.png" width="400" alt="The table of beers, dark"> |

| Nothing found | Breweries |
|---|---|
| <img src="mockups/backoffice-beers-nothing.png" width="400" alt="An empty glass, which filter is on, and buttons to clear the filters or add the beer"> | <img src="mockups/backoffice-breweries.png" width="400" alt="The same table for breweries"> |

| A beer | A brewery |
|---|---|
| <img src="mockups/backoffice-catalog-beer.png" width="400" alt="Its details and ratings, with Edit, Merge and Delete at the top"> | <img src="mockups/backoffice-catalog-brewery.png" width="400" alt="Its details, then a table of its beers"> |

### Adding and editing

[UC-BO-12](../requirements/backoffice/use-cases/UC-BO-12-add-beer.md), [UC-BO-13](../requirements/backoffice/use-cases/UC-BO-13-add-brewery.md) and [UC-BO-14](../requirements/backoffice/use-cases/UC-BO-14-edit-beer-or-brewery.md)

| Add a beer | Details to fix |
|---|---|
| <img src="mockups/backoffice-add-beer.png" width="400" alt="The form, with possible duplicates and help from AI beside it"> | <img src="mockups/backoffice-add-beer-problems.png" width="400" alt="Three fields in red, each with what to do"> |

| Add its brewery | Leave without saving |
|---|---|
| <img src="mockups/backoffice-add-brewery.png" width="400" alt="The brewery form, which returns to the beer"> | <img src="mockups/backoffice-leave.png" width="400" alt="A dialog that says what is typed will be lost"> |

| Changed meanwhile |
|---|
| <img src="mockups/backoffice-edit-changed.png" width="400" alt="Both versions of what someone else changed, to choose from"> |

### Help from AI

[UC-AI-01](../requirements/ai/use-cases/UC-AI-01-fill-in-from-web.md), [UC-AI-02](../requirements/ai/use-cases/UC-AI-02-read-label.md), [UC-AI-03](../requirements/ai/use-cases/UC-AI-03-draft-description.md) and [UC-AI-04](../requirements/ai/use-cases/UC-AI-04-clean-up-image.md)

| Suggestions | Clean up an image |
|---|---|
| <img src="mockups/backoffice-edit-ai.png" width="400" alt="Suggestions below their fields, each with its source and links to use or dismiss it"> | <img src="mockups/backoffice-clean-up.png" width="400" alt="The original beside the result, and a switch to remove the background"> |

### Merging and deleting

[UC-BO-15](../requirements/backoffice/use-cases/UC-BO-15-merge-duplicates.md) and [UC-BO-16](../requirements/backoffice/use-cases/UC-BO-16-delete-beer-or-brewery.md)

| Choose the other | Merge a beer |
|---|---|
| <img src="mockups/backoffice-merge-choose.png" width="400" alt="A search, and possible duplicates to choose from"> | <img src="mockups/backoffice-merge-beer.png" width="400" alt="The two beers side by side, which goes and which stays, and what happens"> |

| Merge a brewery | Delete |
|---|---|
| <img src="mockups/backoffice-merge-brewery.png" width="400" alt="The two breweries side by side, with a link to keep the other one instead"> | <img src="mockups/backoffice-delete-beer.png" width="400" alt="A dialog that says it can not be undone"> |

| In use | Brewery with beers |
|---|---|
| <img src="mockups/backoffice-delete-in-use.png" width="400" alt="A dialog that offers merging instead"> | <img src="mockups/backoffice-delete-has-beers.png" width="400" alt="A dialog that links to its beers"> |

- A pending beer always goes, so its comparison has no link to keep it instead (R-BO-31).
- "In use" doesn't say by whom, because Admins don't see that (R-BO-06).

### Import

[UC-BO-17](../requirements/backoffice/use-cases/UC-BO-17-import-csv.md)

| Choose files | File not read |
|---|---|
| <img src="mockups/backoffice-import-files.png" width="400" alt="Beers or breweries, the CSV file, its images and an empty template"> | <img src="mockups/backoffice-import-not-read.png" width="400" alt="A message that names the missing column"> |

| Check | Done |
|---|---|
| <img src="mockups/backoffice-import-check.png" width="400" alt="Each row is ready, a possible duplicate or has an error, with what to do about it"> | <img src="mockups/backoffice-import-done.png" width="400" alt="How many were added, and why three rows were left out"> |

### Reference data

[UC-BO-18](../requirements/backoffice/use-cases/UC-BO-18-add-or-edit-reference-data.md), [UC-BO-19](../requirements/backoffice/use-cases/UC-BO-19-delete-reference-data.md) and [UC-BO-20](../requirements/backoffice/use-cases/UC-BO-20-merge-tags.md)

| Styles | Dark |
|---|---|
| <img src="mockups/backoffice-styles-light.png" width="400" alt="Styles below their main family, and those without a Portuguese name marked"> | <img src="mockups/backoffice-styles-dark.png" width="400" alt="The styles, dark"> |

| Review tags | Edit a style |
|---|---|
| <img src="mockups/backoffice-review-tags.png" width="400" alt="Each tag with its Portuguese name"> | <img src="mockups/backoffice-edit-style.png" width="400" alt="Names, families, descriptions, typical values and similar styles"> |

| Move a style | Already suggested |
|---|---|
| <img src="mockups/backoffice-move-style.png" width="400" alt="A dialog that says four beers move with it"> | <img src="mockups/backoffice-tag-suggested.png" width="400" alt="A name that Users already suggested, with a link to review it"> |

| Tag in use | Merge tags |
|---|---|
| <img src="mockups/backoffice-tag-in-use.png" width="400" alt="A dialog that offers merging instead"> | <img src="mockups/backoffice-merge-tags.png" width="400" alt="Which tag takes its place, and a link to keep the other instead"> |

| Delete |
|---|
| <img src="mockups/backoffice-delete-style.png" width="400" alt="A dialog that says no beer uses the style"> |

- Families, property tags, vessels and countries look like the review tags.

### Accounts

[UC-BO-21](../requirements/backoffice/use-cases/UC-BO-21-remove-account.md)

| Find an account | Not found |
|---|---|
| <img src="mockups/backoffice-accounts.png" width="400" alt="A field for the whole username"> | <img src="mockups/backoffice-accounts-not-found.png" width="400" alt="A message that no User has this username"> |

| Remove it | Removed |
|---|---|
| <img src="mockups/backoffice-remove-account.png" width="400" alt="What is deleted and what stays, a reason, and the username to confirm"> | <img src="mockups/backoffice-account-removed.png" width="400" alt="A message that the account was removed, without its username"> |

### History

[UC-BO-22](../requirements/backoffice/use-cases/UC-BO-22-view-history.md)

| History | Dark |
|---|---|
| <img src="mockups/backoffice-history-light.png" width="400" alt="When, who, what they did, the item and the reason"> | <img src="mockups/backoffice-history-dark.png" width="400" alt="The history, dark"> |

| An edit | Several items |
|---|---|
| <img src="mockups/backoffice-history-entry.png" width="400" alt="What changed, before and after"> | <img src="mockups/backoffice-history-several.png" width="400" alt="The beers that one import added"> |

| Nothing found |
|---|
| <img src="mockups/backoffice-history-nothing.png" width="400" alt="An empty glass, which filter is on, and a button to clear it"> |

### At 1,024 px

| Overview | Review a beer |
|---|---|
| <img src="mockups/backoffice-overview-1024.png" width="400" alt="The queues in two columns instead of four"> | <img src="mockups/backoffice-beer-1024.png" width="400" alt="A narrower list, and the details in one column"> |


## Not drawn yet

- Verifying the email address: the page for the code, and the reminder ([UC-ACC-19](../requirements/accounts/use-cases/UC-ACC-19-verify-email.md))
- What opens from an invite link: confirming, already friends, one's own link and a link that isn't valid ([UC-SOC-10](../requirements/social/use-cases/UC-SOC-10-accept-invite-link.md))
- A collection's own image, and choosing it (R-COL-41)
- A group Shelf's own image, and choosing it (R-SHF-56)
- The filter by brewery, and sorting by ABV and brewery (R-CAT-58, R-CAT-37)
- In the Backoffice: what Admins see while something loads, when there is no connection or when AI can't help, reading a label, adjusting a crop, and the lists that look like the review tags
- The interactive flow on a computer and in dark, and the screens added after it was made

## Assumptions to confirm

1. Google comes before email, because it is the shorter way.
2. The texts, in both languages, and the line "Remember every beer"
3. Closing returns to where the visitor was.
4. The filters: family, style, ABV, country, what it comes in, and tags. The Catalog spec says how filters combine, but not which ones there are.
5. Every family is shown at once in the filters, instead of behind a "more" button.
6. A beer is described in lists by its style, or by its family if it has no style.
7. "Rate again" always adds a rating, and each rating has its own Edit link. That is how Hoppd asks whether to add or update (UC-RAT-01, 1a).
8. In Portuguese, vessel is "Recipiente", aftertaste "Final de boca", review "Crítica" and Shelves "Prateleiras". On a beer card, everyone is "Todos" and you is "Tu".
9. A beer card names the two ratings "Everyone" and "You".
10. Tablets can scan too. A phone's browser can as well, not only the Android app.
11. Highlights have at most 10 beers, and are hidden while filtering.
12. Newly added counts from when a beer was verified, not from when it was submitted.
13. Visitors without an account also see Newly added and Recently rated.
14. The switch between list and grid is on Home and in search, and not on a brewery's page or beside an open beer. Phones start with the list, and computers with the grid.
15. On a phone, the grid leaves out style, ABV and country, because two columns have little room.
16. Search ignores the filters chosen on Home, and has its own under Beers. Breweries have no filters or order.
17. All shows at most 3 breweries, before the beers.
18. After a beer is opened from search on a computer, the results stay in the list beside it.
19. Before anything is typed, search shows no earlier searches or suggestions.
20. A profile has favourites first, then collections, then ratings. It shows only the first three collections until "See all".
21. A collection card shows the last three beers added.
22. A collection uses the full beer card, with style and country too.
23. Push notifications have five switches: friends, your reviews, collections, Shelves and what you submitted. Confirmed on 2026-12-27 (R-CAT-40).
24. On a computer, Friends opens beside the profile, and each setting beside the list of settings.
25. A friend shows the date the friendship began, as does their profile.
26. Shelves come in three groups: "Just yours", "With others" and "Returned to you". A return Shelf is named after the Shelf it came from.
27. In a send, every other person's share is rounded down, also those settled by hand. That is why the example is €5.74 and not €5.73. R-SHF-46 only describes shares in the expense.
28. The history has three parts: Drinks, Removed and Sent. Drinks are grouped by day.
29. On a phone, the three dots, sharing, handing over and deleting are sheets from the bottom.
30. Choosing the next owner and confirming it are one step, with the consequences above the choice.
31. An invitation is answered with "Join" or "Decline".
32. A member's permissions are summed up under their name, as in "Can add beers and invite".
33. Favourites are in the order they were added, newest first, and can't be arranged by hand.
34. Favourites show the picture and the name, without the score.
35. "Add to collections" leaves Favourites out, because a beer's page has its own Favourite button.
36. Search has its name under the icon, like the other items in the navigation, and comes second.
37. Search keeps what was typed, and Home its place and filters, when someone goes from one to the other.
38. On a phone, scanning is in the Add menu and in the field of Search. The fields that search only friends or rated beers don't have it.
39. On a phone, a page with an arrow back has no navigation bar, so search and the plus are reached by going back.
40. The plus is dark in light mode and light in dark mode. Amber already marks the current place, and two amber shapes side by side would compete.
41. On a phone, the plus has "Add" under it, like the other items.
42. Visitors without an account see the plus too. Rating and adding ask them to sign in, and scanning doesn't.
43. The plus arrives with ratings, and opens Rate a beer directly until submissions bring the other two.
44. The form for a beer is one long page, not steps, because only five details are needed.
45. The form has one barcode. Others are added by scanning them.
46. Other names are typed in one field, separated by commas.
47. The description has one field, and English or Portuguese chooses which one is being written.
48. Users read "waiting to be checked", not "pending" or "verified by an Admin".
49. The limit of 10 shows when the form opens, before anything is typed.
50. Choosing a beer for an unknown barcode has its own screen, not the one of Search, so that it is clear what the choice is for.
51. The camera has no button for the light.
52. A beer's page always opens on Everyone, also when the User has rated the beer, and doesn't remember the last choice.
53. The choice changes the single ratings and reviews too, not only the averages.
54. Averages by vessel and tag counts show only under Everyone.
55. Friends and You stay in place when they have nothing to show, and say so. A beer that nobody rated has no choice.
56. Without an account there is no choice, only everyone's ratings.
57. Beers to rate are suggested only if the User hasn't rated them, at most 5 from Shelves and 5 from the Wishlist. Rated ones are found by typing.
58. Only Shelves where the User may record drinks count, and only beers that are left on them.
59. Choosing a beer to rate has no filters, order or grid.
60. Closing the rating returns to choosing the beer, with what was typed.
61. The Backoffice opens a queue with its oldest entry already open, and keeps the list beside it.
62. The menu of the Backoffice shows how many entries wait in each queue. Like the overview, it changes only when a page is opened or refreshed.
63. Beers and breweries share one queue, in the order they were submitted, and are told apart by a line below the name.
64. Verifying, approving and restoring ask nothing more. Rejecting a beer or brewery and hiding a review open a dialog, because they take a reason. Rejecting a tag or a barcode link happens at once.
65. When a beer changed in the meantime, the old value shows beside the new one.
66. When a barcode is linked to different beers, the one most people chose is chosen already.
67. Rejecting a brewery doesn't reject its pending beers unless the Admin ticks the box.
68. Lists in the Backoffice are tables. The one of beers says what each is missing.
69. Beers can be filtered by status, what is missing, brewery, family and style.
70. Editing, merging and importing have their own pages. Only a question that must be answered opens a dialog.
71. Possible duplicates and help from AI stay beside the form, and never cover it.
72. What AI suggests appears below its field, and enters it only when the Admin chooses "Use it". There is no "Use all".
73. Buttons that can't be undone have a red border, not a red background.
74. An import shows possible duplicates and errors together with the rows that are ready, and can show only one kind.
75. Styles are listed below their main family. Everything else is one list by English name.
76. An item without a Portuguese name is marked in words, and doesn't stop anything.
77. After an account is removed, the message doesn't repeat its username.
78. At 1,024 px, the overview has two columns, and the list of a queue is 272 wide.
79. While Hoppd starts, it shows only its name on the background.
80. Each setting that is changed or unlinked has its own page. Only a question that must be answered is a sheet.
81. Notifications are one list, newest first, with "Mark all as read". A new one has a dot, bold text and the word "New".
82. A notification about something that is gone opens a page that says so.
83. "Beers you added" also lists breweries, and can show only those waiting, accepted or not accepted.
84. "Beers you added" is opened from the profile. This isn't drawn there yet.
85. The menu of a beer that waits also has editing and withdrawing.
86. In a collection, the three dots of a beer also lead to its page.
87. The share card is amber, with the picture, name, brewery, style, ABV, country, everyone's average and the name Hoppd.
88. Review tags have their own page with a search. Suggesting a tag appears only when none has the name that was typed.
89. Deleting a rating is at the bottom of "Edit rating".
90. Families show how many styles they have, and not how many beers.
91. The menu of a Shelf with members says that it can be deleted once nobody else is on it.
92. Family, style and country each open a page to choose from. Style starts with "I don't know".
93. On a phone 320 px wide, ABV and country are one above the other.
94. On a tablet, the navigation at the side has the same order as on a phone, with the plus in the middle.
95. The example tags, typical values of styles, version, notes of the update, export file, reference of the error and contact address are invented.

## References

- [ADR 0008: Documentation strategy](../adr/0008-documentation-strategy.md)
- [Figma pricing](https://www.figma.com/pricing/) and [variable modes](https://help.figma.com/hc/en-us/articles/15343816063383-Modes-for-variables)
- [circle-flags](https://github.com/HatScripts/circle-flags)
- [Accounts spec](../requirements/accounts/README.md), [Catalog spec](../requirements/catalog/README.md), [Ratings spec](../requirements/ratings/README.md), [Collections spec](../requirements/collections/README.md), [Shelves spec](../requirements/shelves/README.md), [Social spec](../requirements/social/README.md) and [Backoffice spec](../requirements/backoffice/README.md)
