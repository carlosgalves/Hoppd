# Families and styles

Status: Accepted on 2026-12-25

The 15 families and 119 styles Hoppd starts with. The rules are in the [Catalog spec](README.md#classification): R-CAT-01 to R-CAT-05, R-CAT-43 and R-CAT-44. After launch, the Backoffice is where they change, not this list.

| Family | Styles | Also shows |
|---|---|---|
| **Pale Lager** | American Lager, Dortmunder Export, Dry Lager, Helles, India Pale Lager, International Lager, Kellerbier / Zwickelbier, Light Lager, Malt Liquor, Mexican Lager, Pilsner, Rice Lager |  |
| **Amber Lager** | American Amber Lager, California Common / Steam Beer, Czech Amber Lager, Festbier, Märzen, Rauchbier, Vienna Lager |  |
| **Dark Lager** | Czech Dark Lager, Dunkel, International Dark Lager, Schwarzbier |  |
| **Bock** | Doppelbock, Eisbock, Maibock / Helles Bock | Weizenbock |
| **Pale Ale** | American Pale Ale, Australian Sparkling Ale, Bitter / ESB, Blonde Ale, Cream Ale, Golden Ale / Summer Ale, Kölsch | Belgian Pale Ale |
| **IPA** | American / West Coast IPA, Belgian IPA, Black IPA, Brown IPA, Brut IPA, Cold IPA, Double / Imperial IPA, English IPA, Milkshake IPA, New England / Hazy IPA, Red IPA, Rye IPA, Session IPA, Triple IPA, White IPA |  |
| **Amber & Red Ale** | Altbier, American Amber Ale, Irish Red Ale, Scottish Ale |  |
| **Brown Ale** | American Brown Ale, English Brown Ale, Mild | Oud Bruin |
| **Porter** | American Porter, Baltic Porter, English Porter, Imperial Porter |  |
| **Stout** | American Stout, Dry Stout, Foreign Extra Stout, Imperial Stout, Irish Extra Stout, Milk Stout / Sweet Stout, Oatmeal Stout, Pastry Stout, Tropical Stout |  |
| **Strong Ale** | Barleywine, Imperial Red Ale, Old Ale, Scotch Ale / Wee Heavy, Wheatwine, Winter Warmer |  |
| **Wheat Beer** | American Wheat, Dunkelweizen, Grodziskie, Hefeweizen / Weissbier, Kristallweizen, Roggenbier, Weizenbock, Witbier | Berliner Weisse, Wheatwine, White IPA |
| **Belgian Ale** | Belgian Blonde, Belgian Golden Ale, Belgian Pale Ale, Belgian Single / Patersbier, Belgian Strong Ale, Bière de Garde, Dubbel, Quadrupel, Saison, Tripel | Belgian IPA, Witbier |
| **Sour & Wild** | Berliner Weisse, Brett Beer, Catharina Sour, Faro, Flanders Red Ale, Framboise, Gose, Gueuze, Kettle Sour, Kriek, Lambic, Oud Bruin, Wild Ale |  |
| **Other** | Cider, Fruit Beer, Ginger Beer, Gruit, Herbal Beer, Honey Beer, Kombucha, Kvass, Malt Drink, Mead, Perry, Radler / Shandy, Sahti, Vegetable Beer |  |

**Also shows** lists styles whose main family is another. A slash separates two common names of one style.

## Diagram

![Every family with its styles. Dashed arrows link the eight styles that also appear in a second family.](beer-styles.svg)

The source is [`beer-styles.drawio`](beer-styles.drawio). When the table changes, change the diagram too, then export it as described in the [requirements overview](../overview.md#changing-a-diagram).

## How the list was made

- **A beer without a style is normal.** A beer sold only as "Bock" or "Red Ale" has just its family.
- **No style is part of another**, or filtering by one would miss beers in the other. So there is one Pilsner, not a Czech, a German and an Italian one. The beer's country already tells them apart.
- **A style also appears in another family only when many people would look for it there.**
- **The same word doesn't mean the same style.** Belgian blonde, golden, pale and strong ales have "Belgian" in their name.

### What belongs in Other

A drink that isn't strictly beer belongs in Hoppd if it is **fermented or made from malt, and usually sold or made alongside beer** (R-CAT-44). Hard seltzer, wine, sake, spirits and cocktails are left out.

- **Malt Drink** is a sweet malt drink that was never beer. An alcohol-free beer keeps its own style, with an ABV of 0.
- **Ginger Beer** and **Kombucha** can have alcohol or not. The ABV shows which.
- **Mead** is fermented honey, while **Honey Beer** is beer brewed with honey.
- **Perry** is like cider, but made from pears.

### What isn't a style

These come from the old notes and became property tags, or the ABV, instead of styles:

| Instead of | Use |
|---|---|
| Fruited IPA, coffee stout, oyster stout, smoked porter, chocolate, coffee, pumpkin or spiced beer that has another style | The style and a tag |
| Barrel-aged and wood-aged beer | A tag |
| Gluten-free beer | A tag |
| Alcohol-free beer | ABV of 0 |

Robust porter counts as American Porter, and mixed-fermentation sours as Wild Ale. Experimental beer is left out, because it says nothing about the beer.

## References

- Old beer styles and diagram, where most of the names come from (not published)
- [BJCP 2021 style guidelines](https://www.bjcp.org/style/2021/beer/)
- [Brewers Association style guidelines](https://www.brewersassociation.org/edu/brewers-association-beer-style-guidelines/)
