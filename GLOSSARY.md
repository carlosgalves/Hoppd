# Hoppd glossary

Terms settled in design decisions. Use these words exactly; the "avoid" column lists synonyms not to use.

| Term | Meaning | Avoid |
|---|---|---|
| **User** | Anyone with an account for the Hoppd app. An Admin account is not a User. | Member (except within a shelf or a collection), customer |
| **Admin** | The person who maintains Hoppd through the Backoffice. An Admin account cannot use the standard app. See [ADR 0006](docs/adr/0006-admin-role-and-localhost-backoffice.md). | Moderator, superuser |
| **Maintainer** | The person who develops and runs Hoppd, and whom people contact outside the app. Also its first Admin, but some of this work, such as resetting a password, is done outside the Backoffice. | Owner |
| **Backoffice** | The separate Flutter web app, run only on localhost, where Admins maintain the Catalog, review what Users submit, suggest and report, and remove accounts. | Admin panel, dashboard |
| **Queue** | A list in the Backoffice of what waits for an Admin's decision, oldest first. There are four: beers and breweries, suggested tags, barcode links, and reported reviews. | Inbox, backlog |
| **AI suggestion** | A value that AI proposes to an Admin for one detail of a beer or brewery, with its source. It counts only once the Admin accepts and saves it. Different from a tag that a User suggests. | Autofill |
| **History** | In the Backoffice, the permanent record of every change Admins make. Different from a Shelf's history. | Audit log |
| **Catalog** | The beers and breweries in Hoppd, together with the reference data that classifies them. Admins seed it before launch, and Users fill the gaps through submissions. | Database, list |
| **Submission** | A beer or brewery that a User adds to the Catalog. It is **pending** until an Admin marks it **verified** or **rejected**. | Contribution, request |
| **Beer** | Any drink in the Catalog. That includes a few that aren't strictly beer, such as cider and kvass, in the family Other. | Product, drink (that is a record on a Shelf) |
| **Family** | The main group a beer belongs to, such as Pale Lager or Stout. | Category, type, main style |
| **Style** | An optional, more specific kind of beer, such as Pilsner. It belongs to one **main family** and can also appear in others. | Subtype, substyle |
| **Property tag** | A trait that cuts across styles, such as barrel-aged. Different from a **review tag**, which describes someone's impression. | Label |
| **Rating** | A User's aroma, taste and aftertaste scores for a beer, and the overall score calculated from them, with a tasting date and an optional vessel. A User can have many per beer; their rating for the beer is the average of them. | Vote, check-in |
| **Review** | Optional text attached to a Rating, which can come with tags. | Comment |
| **Collection** | A list of beers belonging to a User. Rated Beers, Wishlist and Favourites are built in; Users create custom ones, which can have members. | List, folder |
| **Friend** | Another User with whom a User has agreed to be connected, by an accepted friend request or a confirmed invite link. Always mutual. | Follower, contact |
| **Invite link** | A User's personal link, also shown as a QR code, that makes whoever confirms it their friend. Different from an invitation to a collection or Shelf. | Referral |
| **Home** | The first screen: the highlights, then all beers with filters. Search is not part of it: it is a screen of its own. | Main screen, beer list |
| **Add menu** | What the plus in the navigation opens: rate a beer, add a missing beer or, on phones and tablets only, scan a beer. | Create menu |
| **Highlight** | One of the rows of beers that Hoppd fills by itself at the top of Home: Newly added, Recently rated and Rated by friends. It belongs to nobody, so it isn't a collection. | Collection, list |
| **Beer card** | One beer in a list: its image, name, brewery, style or family, ABV, country, everyone's rating and, if the User rated it, their own. It opens the beer. | Share card (that is an image sent outside Hoppd) |
| **Brewery card** | One brewery in the search results: its image or first letter, name, country and number of beers. It opens the brewery. | |
| **Share card** | The image of a verified beer's details and overall rating that is shared outside Hoppd, together with a link to the beer. | Beer card, recommendation |
| **Shelf owner** | The member who manages a Shelf: its members, permissions and beer. | Admin, shelf admin |
| **Shelf** | A stock of beer: what is on it, who bought it, the price paid, and who drank what. A **personal Shelf** belongs to one User, and a **group Shelf** is shared by its members. It holds no debts or balances. See [ADR 0005](docs/adr/0005-shelves-track-beer-splitwise-handles-money.md). | Fridge, cellar, inventory |
| **Return Shelf** | A private Shelf that Hoppd creates to give a buyer back beer that was removed from a group Shelf, or left there when they stopped being a member. | Personal Shelf |
| **Purchase** | Units of one beer added to a Shelf together, with one buyer, price and notes. | Item, entry |
| **Buyer** | The member who paid for a purchase. The beer belongs to them, whoever added it. | Owner (that is the Shelf owner) |
| **Drink** | The record of units from a purchase that one or more members drank and share equally. | Consumption, check-in |
| **Removal log** | The list of beer taken off a group Shelf without being drunk there. | |
| **Send to Splitwise** | A User's optional action that turns the drinks of beer they bought for a group Shelf into one expense in their own Splitwise account. | Settle, sync debts |

## References

- [Architecture decision records](docs/adr/)
- [Splitwise API](https://dev.splitwise.com/)
