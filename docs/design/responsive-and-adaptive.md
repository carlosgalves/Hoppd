# Responsive and adaptive

Status: Draft (2026-12-26). No code exists yet.

How Hoppd's screens fit the window (responsive), and suit touch, mouse and keyboard (adaptive). Colours, type and widgets are in the [design system](design-system.md).

## Window sizes

The width of the **window** decides, never the kind of device. A narrow browser window on a computer gets the phone's layout. The limits are [Android's window size classes](https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes), which suit common devices and are independent of how Hoppd looks.

| Name | Width, px | Typical | Side margin | Tested at (NFR-31) |
|---|---|---|---:|---:|
| `compact` | Below 600 | Phone | 16, forms 24 | 320 |
| `medium` | 600 to 839 | Tablet upright, phone on its side | 24 | 600 |
| `expanded` | 840 to 1,199 | Tablet on its side, small window | 32 | 1,024 |
| `large` | 1,200 or more | Computer | 32 | 1,440 |

**Low windows:** below 500 px high, decoration shrinks or goes, so that content gets the space.

## What changes

| Part | `compact` | `medium` | `expanded` | `large` |
|---|---|---|---|---|
| Navigation | Bar at the bottom | Narrow bar at the side, icons with labels | As `medium` | Links in the bar at the top |
| List and detail | The detail opens over the list | As `compact` | Side by side | Side by side |
| Filters | Sheet from the bottom | Sheet from the bottom | Panel at the side | Panel at the side |
| Add menu | Above the plus, over the dimmed page | Beside the plus | As `medium` | Below the plus |
| Short choices | Sheet from the bottom | Dialog | Dialog | Menu or dialog |
| Beers, none open | 1 column of low cards | 2 columns of low cards | 2 or 3 columns of tall cards | 4 columns of tall cards |
| Beers, one open | Hidden | Hidden | 1 column of low cards, 400 wide | As `expanded` |

"Beers, none open" is what each size starts with. On Home, a button switches between a list and a grid (R-CAT-51). Search has the same button and columns. Under All it has no filters at the side, so `large` fits 5 columns.

| View | `compact` | `medium` | `expanded` | `large` |
|---|---|---|---|---|
| List | 1 column of low cards | 2 columns of low cards | 1 column of low cards | As `expanded` |
| Grid | 2 columns of small cards | 3 columns of tall cards | 2 or 3 columns of tall cards | 4 columns of tall cards |

When large text no longer fits in two columns, the grid on a phone has one.

- **Reading width:** text and forms never fill a wide window. A form is at most 400 wide, or 592 with two columns, and running text 640.
- **The address stays the same** at every size. `/beers/<id>` shows the detail alone on a phone, and beside the list on a computer.
- **Resizing or turning the device loses nothing:** not what was typed, the scroll position or what is open.

### Navigation
Four places: **Home, Search, Shelves** and **Profile**. Home is the list of beers, with highlights above it. Search is a screen of its own, and Home has no search field (both decided 2026-12-26). Without an account, Shelves and Profile ask the visitor to sign in (R-ACC-30). Until a place has something to show, it isn't there: the first release has only Home and Search.

A **plus** beside them opens a menu: rate a beer, add a missing beer or, on phones and tablets only, scan a beer (decided 2026-12-26). Scanning depends on the device and not on the width of the window, so a narrow window on a computer doesn't offer it. It isn't a place, so it is never marked as the current one. On a phone it is in the middle of the bar and rises above it.

In `large` the places are in the top bar, because a wide bar at the side would take the space of a column of beers. On a phone, a page opened from a list, such as a beer, has an arrow back instead of the bar.

### Home, a beer and a brewery

| Window | Layout |
|---|---|
| `compact`, `medium` | One thing at a time, with an arrow back. Filters open as a sheet, and apply when its button is pressed. |
| `expanded`, `large` | Name, navigation and notifications stay on top. Filters are a panel at the side, and apply at once. |

- **Opening a beer from search** in a wide window keeps the results as the list beside the beer. On a phone, the arrow back returns to them.
- **Opening a beer** in a wide window replaces the filters with the list, and shows the beer beside it. A Filters button brings them back, and the cross closes the beer.
- **A brewery** has its details at the side and its beers as cards. Its own beers and its collaborations are told apart (US-CAT-04).

### Profile, collections and Settings

| Window | Layout |
|---|---|
| `compact`, `medium` | One column. Friends, each collection and each setting are pages of their own, with an arrow back. |
| `expanded`, `large` | The person, the collection or the list of settings is at the side, 400 wide. What is open is beside it, and its row at the side is marked. |

- **Favourites** are 3 in a row on a phone and 5 in a wide window. Choosing them fills the screen on a phone, and is a dialog, 448 wide, from `medium`.

### Shelves

| Window | Layout |
|---|---|
| `compact`, `medium` | One column. Members, history and sending to Splitwise are pages of their own. |
| `expanded`, `large` | A Shelf has its buttons, links and members at the side, 400 wide, and its purchases beside them in 2 columns. The list of Shelves has 3. |

### Rating a beer

| Window | Layout |
|---|---|
| `compact` | The form fills the screen, and its button stays at the bottom |
| `medium` and wider | A dialog, 448 wide, over the beer. It scrolls inside when the window is low. |

- Choosing the beer first, from the Add menu, uses the same layout: the whole screen in `compact`, and otherwise the same dialog, which then becomes the form.
- On a beer's page, Everyone, Friends and You choose whose ratings show. In a wide window, the averages are on the left and the single ratings on the right. On a phone, the single ratings come below.

### Adding a beer

| Window | Layout |
|---|---|
| `compact` | The form fills the screen in one column, with its button at the end |
| `medium` and wider | A dialog, 640 wide, with short fields in two columns. It scrolls inside, and its button stays at the bottom. |

### Signing in and up

| Window | Layout |
|---|---|
| `compact`, `medium` | The pour across the top, 184 high, and the form below it. In `medium` the form is centred. |
| `expanded`, `large` | The pour on the left, 42% of the width and the full height. The form is centred in the rest. |
| Low, below 840 wide | A 64 high bar of beer with the name, without foam |

- The page scrolls when it doesn't fit, as with large text or an open keyboard. The field being filled in stays visible.
- The cross that closes the screen lines up with the side margin.
- On Android, the pour continues behind the status bar, whose height is added to it.

## Touch, mouse and keyboard

All three can be used at any size: a tablet can have a keyboard, and a laptop a touch screen.

| | Behaviour |
|---|---|
| **Touch** | Areas of at least 48 × 48. Nothing is reached only by a swipe or a long press. |
| **Mouse** | What can be clicked reacts when pointed at. Nothing is shown only then. |
| **Keyboard** | Everything can be reached with Tab, in reading order, with a visible focus ring. Enter sends a form, and Escape closes what is on top. |

## Differences between Android and the web

The look is the same. Only what the platform decides differs:

| | Android | Web |
|---|---|---|
| Going back | The system's back gesture and button | The browser's back button |
| CAPTCHA at sign-up | No | Yes (R-ACC-09) |
| Without a connection | Works as in [ADR 0009](../adr/0009-offline-first-and-realtime.md) | Says that a connection is needed |
| Selecting text | Long press | Also by dragging the mouse |
| Page title | None | Each screen has its own in the browser tab |

## In Flutter

- A layout is chosen from the space it gets, with [`LayoutBuilder` or `MediaQuery.sizeOf`](https://docs.flutter.dev/ui/adaptive-responsive/general). The limits are written once, in `design_system`.
- The orientation is never locked, as [Flutter recommends](https://docs.flutter.dev/ui/adaptive-responsive/best-practices).
- One screen has one Bloc, whatever its layout.

## Assumptions to confirm

1. The four places in the navigation, and that the first release already has the bar, with only Home and Search. Collections, friends and Settings are reached from Profile. The bell for notifications is at the top. In `medium` and `expanded`, the plus is in the middle of the bar at the side.
2. List and detail side by side from 840 px.
3. The columns of beers. The grid in `medium` isn't drawn.
4. The Backoffice always has the `large` layout, or `expanded` at its minimum of 1,024 px. Unlike the app, it has its menu at the side in both, because it has 12 places. A queue has its list beside the open entry: 360 wide in `large`, and 272 in `expanded`. The overview goes from four columns to two.

## References

- [Android: window size classes](https://developer.android.com/develop/ui/compose/layouts/adaptive/use-window-size-classes)
- Flutter: [adaptive and responsive design](https://docs.flutter.dev/ui/adaptive-responsive), [general approach](https://docs.flutter.dev/ui/adaptive-responsive/general) and [best practices](https://docs.flutter.dev/ui/adaptive-responsive/best-practices)
- [Non-functional requirements](../requirements/non-functional.md), NFR-25 to NFR-31
