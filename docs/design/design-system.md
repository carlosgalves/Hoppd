# Design system

Status: Draft (2026-12-26). No code exists yet.

How Hoppd looks: colours, themes, type, shapes and the first shared widgets. How screens change with the window is in [responsive and adaptive](responsive-and-adaptive.md), and the drawn screens are in [mockups](mockups.md).

Once `packages/design_system` exists, its theme is the source of truth for every value here ([ADR 0008](../adr/0008-documentation-strategy.md)). The tables of values are then replaced by links to it.

## Principles

- **The theme is a beer.** Light is a pilsner with white foam, dark a stout with tan foam. Both have the same amber for what matters most.
- **One look everywhere.** Android and the web have the same widgets, designed for Hoppd rather than following Material or a platform (decided 2026-12-26).
- **Amber means "do this".** It fills the main button and marks what is chosen. A screen has one amber button at most.
- **The pour is the one decoration**, and it belongs to the screens for signing in and up. Elsewhere, beers and people bring the colour.
- **Colour is never the only sign.** An error also has an icon and text ([WCAG 1.4.1](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html)).

## Colours

Named by use, not by shade, so that a screen never needs to know which theme is on.

| Name | Light | Dark | Use |
|---|---|---|---|
| `background` | `#FFFFFF` | `#1D130D` | The screen |
| `surface` | `#F6F3EE` | `#2A1D15` | Fields, cards, what stands apart from the screen |
| `text` | `#2A1A10` | `#F7EDE2` | Text and icons |
| `textMuted` | `#6B5646` | `#C7B3A0` | Hints and secondary text |
| `divider` | `#E3DBD0` | `#443227` | Lines that only separate |
| `outline` | `#8C7765` | `#9C8571` | Borders of fields and checkboxes |
| `primary` | `#F5AE1B` | `#F5AE1B` | The main button, what is chosen |
| `primaryPressed` | `#D89A1D` | `#D89A1D` | The main button while pressed |
| `onPrimary` | `#2A1A10` | `#2A1A10` | Text and icons on `primary` |
| `link` | `#8A5100` | `#F9C04D` | Links, and the ring around what has focus |
| `error` | `#B42318` | `#FF9C8F` | Errors, and actions that destroy |
| `errorSurface` | `#FDECE9` | `#43201A` | Behind an error about the whole form |
| `success` | `#2F6B2F` | `#9CCB8E` | What is right or saved |
| `picture` | `#F1ECE4` | `#BFA583` | Behind a photo. Tan in dark, because brown bottles vanish on brown. |
| `onPicture` | `#2A1A10` | `#2A1A10` | Icons on `picture` |

Only for the pour:

| Name | Light | Dark | Use |
|---|---|---|---|
| `glass` | `#FBE6B8` | `#3A281C` | The empty part |
| `beer` | `#F5AE1B` | `#0E0704` | The beer |
| `bubble` | `#FFD477` | `#3A2212` | Bubbles |
| `foam` | `#FFFFFF` | `#DDBF96` | The foam |
| `onBeer` | `#2A1A10` | `#F0D9B8` | The name on the beer |

### Contrast
Hoppd aims for WCAG AA (NFR-25): [4.5 to 1 for text](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html), and [3 to 1 for borders and icons](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html) needed to recognise a control. [`contrast.py`](../../tool/contrast.py) calculated these on 2026-12-26, and every pair passes in both themes.

| Pair | Light | Dark |
|---|---:|---:|
| `text` on `background` | 16.75 | 15.78 |
| `textMuted` on `surface` | 6.23 | 8.08 |
| `link` on `surface` | 5.82 | 9.86 |
| `error` on `errorSurface` | 5.75 | 7.13 |
| `success` on `surface` | 5.81 | 8.83 |
| `onPrimary` on `primary` | 8.74 | 8.74 |
| `onPrimary` on `primaryPressed` | 6.83 | 6.83 |
| `onPicture` on `picture` | 14.24 | 7.12 |
| `outline` on `surface` | 3.84 | 4.67 |

**Amber on white is only 1.92 to 1.** So in the light theme, amber is never used for text, thin icons or the only border of a control. `link` is the darker amber for those, including the edge of a ticked checkbox. The amber button is recognised by its label.

### Themes
- The theme is light, dark or the same as the device, which is the default (R-ACC-40).
- Colours don't follow the phone's wallpaper.
- Dark is brown rather than black or grey. Its surfaces get lighter as they come forward, because shadows hardly show.

## Typography

| Font | Used for | Why |
|---|---|---|
| [Sansita](https://fonts.google.com/specimen/Sansita), 700 and 800 | The name Hoppd, and titles of 20 px or more | Heavy and rounded, like lettering on a label |
| [Figtree](https://fonts.google.com/specimen/Figtree), 400 to 600 | Everything else | Clear at small sizes, and has digits of equal width |

Both have the [Open Font License](https://openfontlicense.org/) and every letter that Portuguese needs. They are bundled with the app, so they work offline and nothing is asked from Google Fonts. Their licences are included in the app.

| Style | Font | Size / line, px | Weight |
|---|---|---|---:|
| `displayTitle` | Sansita | 36 / 44, for titles in wide windows | 700 |
| `screenTitle` | Sansita | 28 / 34 | 700 |
| `sectionTitle` | Sansita | 20 / 26 | 700 |
| `body` | Figtree | 16 / 24 | 400 |
| `bodyStrong` | Figtree | 16 / 24 | 600 |
| `button` | Figtree | 16 / 21 | 600 |
| `label` | Figtree | 14 / 20 | 600 |
| `note` | Figtree | 14 / 20 | 400 |

- `displayTitle` and `screenTitle` have letters 1% closer together, because large text looks loose.
- Nothing is smaller than 14.
- Scores, prices and amounts use [digits of equal width](https://api.flutter.dev/flutter/dart-ui/FontFeature/FontFeature.tabularFigures.html), so that columns line up.
- Sentence case everywhere, never all capitals.
- **Text grows with the device's setting**, up to twice its size (NFR-27). Icons next to it grow too. The name Hoppd doesn't, because it is a logo.
- **Original names** can be in any script (Catalog spec), which neither font covers. Android uses its own fonts for them. For the web, see [below](#to-check-while-building).

## Space, shape and size

| What | Values |
|---|---|
| Space | 4, 8, 12, 16, 24, 32, 48, 64 |
| Corners | 4 for small marks · 6 for checkboxes · 12 for buttons, fields, messages and cards · 20 for sheets and dialogs. Around something with corners, add the distance: a focus ring 4 away from a button has 16. |
| Gaps in a form | 6 between a field and its label or note · 12 to 16 within a group · 24 between groups. At least twice as much between groups as inside a field. |
| Buttons and fields | 52 high, and higher if the text needs it |
| Touch areas | At least 48 × 48, above the [24 that WCAG AA asks](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html) |
| Icons | 24, or 18 beside a note. Line icons with round ends, as heavy as the text beside them: 1.5 thick next to normal text, 2 when alone or next to a title. |

There are no shadows, except under what floats over the screen: menus, sheets and dialogs.

## Motion

| What | Time |
|---|---|
| Answer to a tap | 100 ms |
| Opening a menu | 250 ms |
| Opening a sheet, dialog or panel | 350 to 450 ms |
| Closing anything | 150 ms |
| The pour reaching a new level | 500 ms |

If the device asks for [less motion](https://api.flutter.dev/flutter/widgets/MediaQueryData/disableAnimations.html), things fade instead of moving, and the pour changes at once. Everything starts fast and slows down (`Curves.easeOut`), without bouncing. Switching the theme isn't animated. Nothing moves by itself, not even bubbles.

## First widgets

Those that the sign-in and sign-up screens need. Others are added with the screens that need them.

| Widget | Looks and behaviour |
|---|---|
| **Buttons** | Four states. Focus: a 2 px `link` ring, 4 px outside. Pressed: a darker fill. Working: a progress mark in place of the label, at the same size, and a screen reader still hears the label. |
| **Main button** | `primary`, across the form |
| **Second button** | `background` with an `outline` border |
| **Google button** | Google's [own colours, logo and wording](https://developers.google.com/identity/branding-guidelines), at the size of the main button |
| **Text field** | Label above, always visible. `surface` with an `outline` border. Focus: a 2 px `link` border. Error: a 2 px `error` border. |
| **Note** | Below a field: a hint, then a tick when it is right, or an icon and what to do when it is wrong. A rule that is met keeps its words and gets the tick: "8 to 64 characters". |
| **Password field** | A text field with a button that shows what was typed (R-ACC-08) |
| **Checkbox** | 24 px. The whole row can be tapped. Ticked: `primary` with a `link` edge. |
| **Message** | `errorSurface` above the fields, for an error that belongs to no single field |
| **Pour** | See below |

Added with the Catalog screens:

| Widget | Looks and behaviour |
|---|---|
| **Beer card** | One beer in any list: photo, name, brewery, style and ABV, then the flag and country, and the ratings at the end: **Everyone** with the overall average, and **You** with the User's own average if they rated the beer. A low card on phones and beside an open beer, a tall one in wide windows, and a small one, 160 wide, in a carousel or in the grid on a phone. The small one leaves out style, ABV and country. It has a `divider` border, corners of 12, and all of it is one link. Names wrap and are never cut. The card of the open beer has a `surface` fill and a 2 px `outline` border, unlike the `link` ring of focus. Ratings come in 0.3.0. They are left out when nobody rated the beer, and in the form for rating it. In a collection, three dots at the bottom right open its menu, but only if the User may remove the beer. |
| **Photo** | Whole, never cropped, on `picture`. Its empty edges are cut first, so that bottles have a similar size. |
| **Brewery logo** | Whole, on a 96 px `picture` square with corners of 12, above the name of the brewery. Without a logo, the page starts with the name: nothing takes its place. |
| **Flag** | Round, 20 px, before the name of a country or city, which is always written too. Screen readers skip it. A country whose flag is missing gets the grey question mark (`xx`). From [circle-flags](https://github.com/HatScripts/circle-flags) (MIT licence). |
| **Beer without a photo** | The same [brown bottle](https://gallery.yopriceville.com/Free-Clipart-Pictures/Drinks-PNG/Beer_Bottle_PNG_Clip_Art) without a label, for every beer |
| **Search field** | A text field with a magnifying glass, and a cross once something is typed. On phones and tablets, in Search and when choosing a beer to rate, an icon at the end scans a barcode. It stays when something is typed, with the cross before it, and their touch areas don't overlap. |
| **Small button** | 40 high, with an icon, for filters, styles, sorting, Favourite, Wishlist and adding to a Shelf. 8 between them, so each has 48 to touch. |
| **Choice** | One option in a filter. Chosen: `primary`, a `link` edge and a tick. In use above the results: a cross to remove it. |
| **Range slider** | For a lowest and a highest value, such as ABV. Two 24 px handles in `primary` with a `link` edge, each with 48 to touch. Between them the line is thicker and in `link`; the rest is in `outline`. Below it are two text fields, From and To, where the exact value can be typed. Slider and fields always show the same values. |
| **Choice field** | Opens a long list, such as countries |
| **Tag** | `surface`, without a border, because it can't be pressed |
| **Fact** | A muted name above a strong value. Missing ones are left out. |
| **Icon button** | 48 × 48 around an icon of 24, with a name for screen readers. The one that switches views is named for what it does: "Show as grid" or "Show as list". |
| **Loading** | Shapes in the place of what is coming, which don't move |
| **Nothing to show** | An empty glass, what happened, and one button that helps |

<img src="mockups/beer-card.png" width="520" alt="The four forms of the beer card, light and dark: low, chosen, tall and small, each with everyone's rating and the User's own">

<img src="mockups/brewery-card.png" width="520" alt="The brewery card with a first letter and with two logos, light and dark">

Added for ratings. They are used in [these mockups](mockups.md#rate-a-beer):

| Widget | Looks and behaviour |
|---|---|
| **Star** | Empty: an `outline` edge. Full: `primary` with a `link` edge. Half: only the left half is filled. |
| **Score picker** | For aroma, taste and aftertaste. The name and the score above five stars of 48 × 48. Tapping the left half of a star gives a half, the right half a whole. Sliding along the stars and the arrow keys work too, in steps of 0.5. Screen readers hear "Taste, 4.5 out of 5". A missing score gets a note below its stars (US-RAT-01). |
| **Overall score** | Below the three pickers. It asks for all three scores, then shows their average (R-RAT-02). It can't be pressed. |
| **Stars** | Five small stars that show a score. An average is rounded to the nearest half, so the exact number is always beside them. |
| **Average** | One star and an overall average with two decimals, on a beer card and for friends |
| **Rating summary** | The four averages with two decimals, and "3 ratings from 2 people" (R-RAT-07, R-RAT-08). Without ratings, it says so. |
| **Beer ratings** | Everyone, Friends and You, as three Choices with exactly one chosen. Below them, the Rating summary and the single ratings of whoever is chosen (R-RAT-48). For a screen reader, they are a group of radio buttons called "Whose ratings". |
| **Own rating** | Overall score, date, vessel and the three scores, with a link to edit it |
| **Vessel average** | A vessel, its average and its counts. "Not specified" comes last. |

Added for the rest of the app:

| Widget | Looks and behaviour |
|---|---|
| **Brewery card** | One brewery in search: its image on `picture`, 80 wide, or its first letter, then name, flag, country and number of beers. At least 80 high, with the border and corners of a beer card, and all of it is one link. |
| **Carousel** | A title above a row of small beer cards that slides sideways. The last card is cut by the edge, to show that there is more. It never moves by itself. In wide windows two arrows beside the title move it, for mouse and keyboard, and the one that leads nowhere is faded. All cards in a row are as high as the highest. |
| **Navigation** | Home, Search, Shelves and Profile, each an icon and its name. On phones the add button is in the middle, between Search and Shelves. The current place has a `primary` fill behind the icon, and a stronger name. On phones it is a bar at the bottom, 72 high with a `divider` line above. |
| **Navigation links** | The same four items in the top bar of wide windows, where the fill is behind icon and name. The add button comes after them, and then the bell. |
| **Add button** | A plus in a circle, filled with `text` and with its icon in `background`, so that it doesn't compete with the amber of the current place. 56 on phones, rising 20 above the bar, with "Add" under it. 44 in the top bar. The plus turns into a cross while the menu is open. |
| **Add menu** | Rows of 52, each an icon and what it does: Rate a beer, Add a missing beer and, on phones and tablets only, Scan a beer. 256 wide, with a border and no shadow. It grows from the button, above it on phones and below it in the top bar. On phones the page behind is dimmed. Arrow keys move between the rows, Escape closes it, and the focus returns to the button. |
| **Review** | The author's avatar, or their first letter on `picture` (R-ACC-34), their username, whether they are a friend, date and vessel. Then the score with stars, the text, and a heart with the number of likes. |
| **Text area** | A text field at least 96 high, which grows with its text |
| **Add a photo** | An area 96 high with a dashed `outline` border and a plus, for the photo of a beer or the logo of a brewery |
| **Notice** | A `surface` box with corners of 12, a strong line and what it means. It says something about the whole page, such as a beer that is waiting to be checked. |
| **Camera** | The picture fills the screen between the title and the button, always in the dark colours. Four `primary` corners show where the barcode goes, and the rest is dimmed. |

Added for profiles, collections and Settings. They are used in [these mockups](mockups.md#profile):

| Widget | Looks and behaviour |
|---|---|
| **Avatar** | A circle of 80 on a profile and 40 in lists. Without a photo, the username's first letter on `picture` (R-ACC-34). |
| **Person** | Avatar, username, a note, and what can be done: open, accept or decline, cancel the request, or add. Pressing the name always opens the profile. |
| **List row** | A line in Settings: a name, its current value below, and an arrow. At least 56 high, and all of it can be pressed. A row that destroys something is in `error` and says what it does. |
| **Switch** | At the end of a list row. On: `primary` with a `link` edge, and a tick in the handle. Off: an `outline` edge and a smaller handle. It saves at once. |
| **Radio button** | At the start of a list row, for one choice of a few. Chosen: `primary` with a `link` edge and a dot. |
| **Collection card** | The last three beers standing side by side on `picture`, then the name and the number of beers. Where it matters, also who can see it, its members or its owner. |
| **Notification** | What happened, and when below it. New: a dot in `link`, bold text and the word "New" before the time, so that colour isn't the only sign. The whole row can be pressed. |
| **Share card** | The picture that is shared outside Hoppd, always on `primary`: the beer on white, its name, brewery, style, ABV, flag and country, everyone's average, and the name Hoppd. |
| **Rated beer** | One rating on a profile: photo, beer, brewery, overall score with stars, date and vessel, and the review if there is one |

<img src="mockups/profile-parts.png" width="520" alt="Avatar, people, list rows with a switch and a radio button, a collection card and a rated beer, light and dark">

Added for Shelves. They are used in [these mockups](mockups.md#shelves):

| Widget | Looks and behaviour |
|---|---|
| **Shelf card** | Up to three of its beers standing on a plank, then its name, the units left and its owner. The plank tells it apart from a collection. It is `link` in light and `onPicture` in dark. |
| **Purchase** | Photo, beer, brewery and ABV, then price and buyer, who added it and when, and notes. Below, the units left, a button to record a drink, and three dots. |
| **Stepper** | A whole number between a minus and a plus, 52 high. The number can also be typed. A button that can't go further is disabled. |

<img src="mockups/shelf-parts.png" width="520" alt="A Shelf card, a purchase and a stepper, light and dark">

### Favourites
| Widget | Looks and behaviour |
|---|---|
| **Favourite** | The beer on `picture`, 96 high, with its name below in up to 2 lines. Phones have 3 in a row, and wide windows 5. With fewer than 5, the User's own profile ends with a dashed "Add". |
| **Choose a beer** | A rated beer with its picture, the User's score and a box at the end. The whole row can be pressed. Once 5 are chosen, the others lose their box and turn `textMuted`. |

<img src="mockups/favourite-parts.png" width="520" alt="A favourite, the place to add one, and a rated beer to choose: chosen, not chosen and unavailable, light and dark">

### Backoffice
| Widget | Looks and behaviour |
|---|---|
| **Backoffice menu** | At the side, 264 wide and as high as the window, with a line at its end. The current page is on `primary`. A queue has its count at the end, or nothing when it is empty. |
| **Queue card** | On `surface`: the queue, how many wait in large figures, how long the oldest has waited, and a link that opens it. |
| **Queue entry** | The name, how long it has waited and who sent it. A problem is written below in `error`. The open entry is on `surface` with a thicker border. The whole entry can be pressed. |
| **Status** | A word in a border: Pending, Verified, Rejected or Changed. The word says it, not only the colour. |
| **Table** | Headings in `textMuted`, then rows with a line below each. The name comes first, in bold, with a second line in `textMuted` if it needs one. A dash means there is nothing. |
| **AI suggestion** | On `surface`, below its field: "AI suggests", the value, where it comes from, and links to use or dismiss it. |
| **Action bar** | At the bottom of a form, with a line above it: the main action, then Cancel. |

The [Backoffice mockups](mockups.md#backoffice) show them in use.

### Undo bar
- It says what was just done, with Undo at the end: "Chimay Bleue removed". It is 56 high, 16 from the edges, and sits above the bottom of the screen.
- It is `text` on `background` turned around, so it stands out in light and in dark.
- Undo is underlined, and its target is 48 high.
- It is announced to screen readers without moving the focus.

<img src="mockups/undo-bar.png" width="520" alt="The undo bar, light and dark">

### The pour
- On sign-in, the glass is full.
- On sign-up, it **fills as the form is completed**: a quarter each for a valid address, a valid password, a free username and the 18+ box.
- It never replaces a message. Screen readers skip it.
- The name Hoppd always stands in beer, so its colour works at every level.

### Forms
- The button is always active. Pressing it shows everything that is missing and goes to the first problem. An inactive button wouldn't say why.
- A field is checked when the person leaves it, and again as they correct it. The username is checked while they type (R-ACC-05).
- What was typed is never lost because of an error.
- Password managers can fill in and save the address and password.

## App icon

A pilsner and a stout that meet: the two themes, and drinking with friends.

<img src="../../assets/icon/preview.png" width="640" alt="The app icon as a square and a circle, in one colour, and at 96, 48, 32 and 16 pixels">

- **Colours:** the pilsner has `beer` and `foam` from the light theme, the stout `background` and `foam` from the dark one. Behind them is the light theme's `link`, a dark amber. The icon is the same in both themes.
- **Always on the dark amber.** White foam disappears on white, the pilsner on amber and the stout on brown.
- **The stout has a contrast of 2.83 to 1** with the background, less than the pilsner's 3.36. Its foam, at 3.67, helps it stand out.
- **No name or letter in it.** Launchers write the name below.

| File, in [`../../assets/icon`](../../assets/icon/) | For |
|---|---|
| `icon` | Older Android versions, the web app and documents |
| `icon-foreground` | The front layer of Android's [adaptive icon](https://developer.android.com/develop/ui/views/launch/icon_design_adaptive). The layer behind is plain `#8A5100`. Everything is inside the circle of 66 that Android never cuts. |
| `icon-monochrome` | Android's themed icons, which take the wallpaper's colours, and the small icon of notifications |
| `icon-maskable` | The web app's [maskable icon](https://web.dev/articles/maskable-icon), which a device cuts to its own shape |
| `favicon` | The browser tab. Larger glasses without the rays, which are lost at that size. |

[`icon.py`](../../tool/icon.py) draws them all, so a change is made there and not in the files. Figma has a copy, the component "App icon", which is changed after it.

## In Flutter

- `design_system` has its own widgets. Inside, they can use Flutter's, including those of its Material library, for behaviour that is hard to get right, such as text selection, keyboard and screen readers. What people see comes from here.
- Colours, spacing and text styles are [theme extensions](https://api.flutter.dev/flutter/material/ThemeExtension-class.html). `ThemeData` gets the same values, so that a Flutter widget without its own design still fits.
- The ripple effect is off. A press darkens the control instead.

## To check while building

- **Fonts from Google on the web.** When a letter is missing from the bundled fonts, Flutter downloads another font from [`fonts.gstatic.com` by default](https://docs.flutter.dev/platform-integration/web/initialization), which shows Google the visitor's address. NFR-07 doesn't list that. Either `fontFallbackBaseUrl` points to copies hosted by Hoppd, or the privacy policy names it.
- **The Google button.** The mockups write it in Figtree, but Google's guidelines ask for Google Sans. Use that font for this button, or an image from Google.
- The size of both fonts in the first download on the web (NFR-15).

## Assumptions to confirm

1. Sansita for titles and Figtree for the rest.
2. The pour that fills during sign-up.
3. Dark is a brown stout, not a neutral grey.
4. Flutter's Material widgets may be used inside Hoppd's own, where nobody sees them.
5. The button of a form is never inactive, except while it is working.
6. The Backoffice uses the same theme, without the pour.
7. Every beer without a photo gets the same bottle, even one that only comes in a can.
8. The ABV slider goes from 0 to 15% in steps of 0.5. At its right end, "15%+" means no highest value. The fields take one decimal and any value up to 100%, and a value above 15% leaves the handle at the end.
9. A handle can't pass the other one. A typed From above To, or the reverse, gets a note below the fields and isn't applied.
10. A score starts empty, not at a middle value, so nobody saves one they didn't choose.
11. A beer card says nothing when a beer has no ratings, instead of "No ratings yet" on most cards.

## References

- [Ratings spec](../requirements/ratings/README.md)
- [WCAG 2.2](https://www.w3.org/TR/WCAG22/): [contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html), [non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html), [use of colour](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html) and [target size](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html)
- Fonts: [Sansita](https://fonts.google.com/specimen/Sansita), [Figtree](https://fonts.google.com/specimen/Figtree) and the [Open Font License](https://openfontlicense.org/)
- Flutter: [theme extensions](https://api.flutter.dev/flutter/material/ThemeExtension-class.html), [reduced motion](https://api.flutter.dev/flutter/widgets/MediaQueryData/disableAnimations.html) and [web initialization](https://docs.flutter.dev/platform-integration/web/initialization)
- [circle-flags](https://github.com/HatScripts/circle-flags)
- App icon: [adaptive icons](https://developer.android.com/develop/ui/views/launch/icon_design_adaptive) and [maskable icons](https://web.dev/articles/maskable-icon)
- [Google sign-in branding](https://developers.google.com/identity/branding-guidelines)
- [Non-functional requirements](../requirements/non-functional.md) and [accounts spec](../requirements/accounts/README.md)
