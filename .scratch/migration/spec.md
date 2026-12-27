# Migration from the existing app (`MIG`)

Status: ready-for-human (draft of 2026-12-26; the maintainer completes the working files and confirms the assumptions)

How the existing app's beers and breweries become Hoppd's first Catalog, and how its people keep their accounts and ratings. Supports BO-1 and BO-3 in the [vision](../../docs/requirements/vision-and-scope.md). It has no use cases, because the maintainer does it once: beers and breweries through the Backoffice's import, and people and ratings with scripts.

The existing app is built with React Native and Expo, on Supabase, and is used by fewer than 10 people. Hoppd is a full rewrite. When and how the old app closes is outside this project.

**Changed on 2026-12-26:** accounts are moved too. Until then, each person was to sign up again and ask for their ratings.

## Three parts

| Part | When | What |
|---|---|---|
| **1. Catalog** | Once the Backoffice can import, and before the first release | 146 breweries and 587 beers, checked and corrected first |
| **2. Accounts** | Before anyone else can sign up | The 8 people who rated beers |
| **3. Ratings** | Once ratings work, all at once | Their 492 ratings |

Not moved: the old countries, profiles, beer types, descriptions and averages, sessions, and accounts without ratings.

## What the old database holds

Counted in the backup of 2026-12-19. **It holds personal data and password hashes.** It is kept outside the project's folder.

| Table | Rows | Used | Notes |
|---|---:|:---:|---|
| `Beer` | 587 | ✓ | 198 have ratings; 119 have a description |
| `Brewery` | 146 | ✓ | All have a country; none has an image; 3 have no beers |
| `UserRating` | 492 | ✓ | By 8 people, March 2025 to November 2026. One per person and beer, all for beers that exist. |
| `auth.users` | 20 | 8 | See [accounts](#accounts) |
| `BeerType`, `Country`, `countries`, `profiles` | | | Replaced by Hoppd's own data |
| Beer images | 548 files | ✓ | 217 MB. **Not in the backup**, which holds only their names. |

There are no reviews, photos by Users, collections, friendships or shelves.

### Accounts

| Accounts | | Moved |
|---|---:|:---:|
| With ratings | 8 | ✓ |
| With an email address but no ratings | 8 | |
| Anonymous, without ratings | 4 | |

- **Nothing has to be linked by hand.** All 8 have a user ID, an email address and a password, and every rating belongs to one of them. They have 181, 116, 89, 75, 20, 9, 1 and 1 ratings.
- **Passwords can be kept.** They are bcrypt hashes, which [Supabase accepts](https://supabase.com/docs/guides/platform/migrating-to-supabase/auth0) when an account is created for someone. It also [accepts the old user ID](https://github.com/supabase/auth/blob/master/internal/api/admin.go).
- **All use an email address with a password**, none Google.
- At least 5 of the 8 without ratings look like tests, by their address.
- They lack what Hoppd requires: a username and the 18+ declaration (R-ACC-04).

### Ratings

- **Averages are right.** Every overall score is the average of its three scores, and the averages stored with each beer match its ratings.
- **One score is off the half-step scale:** an aftertaste of 2.88, for Kilikia.
- **Times are in UTC.** 46 ratings were made after midnight in Portugal, and would get the day before.
- **11 ratings are older than their author's account**, by about seven weeks. They were probably entered for that person or moved from another account. They are moved like the others.
- 389 beers have no ratings.

### What needs correcting

| Problem | Beers | What to do |
|---|---:|---|
| No Hoppd family or style yet | All | Choose them for each beer ([below](#families-and-styles)) |
| ABV of 0 | 28 | Nearly all are alcohol-free by name. Browers IPA looks like an unknown ABV. Some may really be 0.5 or less. |
| Image named, but the file is missing | 41 | Find the file or leave out the image |
| No image | 22 | Can stay without one |
| Country differs from the brewery's | 11 | Usually right, such as a Spanish beer by Heineken. Two aren't: Robert Doms Dunkel and Export Pilsner are listed under Cervejaria Tormenta, but a third Robert Doms beer is under Lvivska Pivovarnya. |
| Unverified | 6 | Check, then import as verified |
| Same beer twice | 2 | "Couffe Cherry", also misspelt. Keep one. Neither has ratings. |
| Name not in Latin script | 1 | "Baltika 7 Мягкое": needs a Latin display name. The current one becomes the original name. |

In breweries:
- **Codes that aren't ISO countries**, `uk` and `gb-sct`, are already `GB` in the working files.
- **No beers:** Corona (AB InBev), Abbaye de Vauclair and Habeco.
- **Possibly one brewery listed twice:** Spaten Brauerei and Spaten-Franziskaner-Bräu.
- **Two breweries in one:** Brewery John Martin & Brewery Timmermans.
- **Shops rather than breweries:** LIDL, Mercadona and Modelo Continente.
- **Misspelt:** "Sheperd Neame", and the cities "Stuggart" and "Glemboux".

## Working files

In `.scratch/migration/data/`, which Git ignores. They were made from the backup on 2026-12-26, and hold nothing about people.

| File | Rows | To do |
|---|---:|---|
| `beers.csv` | 587 | Fill in `family` and, where known, `style`. Correct the rows with something in `check`. |
| `breweries.csv` | 146 | Correct what is listed above |

- The columns are those of the [Backoffice import file](../../docs/requirements/backoffice/README.md#import-file) without descriptions, plus `old_id`, `old_type`, `check` and counts to help decide.
- To leave out a beer or brewery, delete its row.
- They can be edited in any spreadsheet program. Keep them as CSV in UTF-8.

### Families and styles

Old types are not imported (decided 2026-12-26). `beers.csv` keeps them in `old_type` only as a hint. A beer needs a family, and a style is optional (R-CAT-02). The import refuses a row without a family.

The maintainer fills them in. A drafted list was offered and postponed on 2026-12-26.

The hint is weakest here:
- **"Lager" (163 beers)** can be Pale, Amber or Dark Lager. Names such as "Kozel černý" and "Staropramen Granát" show that they aren't all pale.
- **"India Pale Ale" (65)** gives the family IPA, but not the style.
- **Special (1), Strong Ale (18, many of them Belgian), Belgian Ale (11), Pumpkin Ale (2) and Smoked Beer (2)** don't match one style. The last two may become property tags (R-CAT-03).

## Rules

### All parts
- **R-MIG-01** The Catalog is moved with the Backoffice's import ([UC-BO-17](../../docs/requirements/backoffice/use-cases/UC-BO-17-import-csv.md), decided 2026-12-27). Accounts and ratings each have a script the maintainer runs. Each part first shows what it would do and changes nothing until they confirm.
- **R-MIG-02** It is tried on local Supabase first, and a backup is made before it runs in production.
- **R-MIG-03** Everything in one run is saved or nothing is. Accounts are the exception, because Supabase creates them one by one: if the run stops, the next one continues.
- **R-MIG-04** Running it twice creates no duplicates. Once accounts and ratings are moved, those parts refuse to run again, so that they never bring back what someone deleted.
- **R-MIG-05** Nobody is notified.

### Catalog
- **R-MIG-06** The Backoffice's import is used as it is, so R-BO-36 to R-BO-40 and R-BO-54 apply: rows with errors are refused, and possible duplicates have to be confirmed. Breweries go first.
- **R-MIG-07** Families, styles, tags, vessels and countries must exist before. [Families and styles](../../docs/requirements/catalog/beer-styles.md) gives the first two. The import creates none.
- **R-MIG-08** Imported beers and breweries are verified and have no submitter (R-CAT-11).
- **R-MIG-09** A beer or brewery keeps its old ID. That is what makes a second run safe, and lets part 3 find each rating's beer. The import file's `id` column takes it (R-BO-54, decided 2026-12-27), so `old_id` is renamed to `id` before importing.
- **R-MIG-10** Old tags become property tags: Non Alcoholic (15) is dropped, because the ABV says it. Gluten Free, Unfiltered, Unpasteurized and Barrel Aged Beer are kept under Hoppd's names. Craft Beer and Milk are dropped.
- **R-MIG-11** The old images are used (decided 2026-12-26). The import converts them (decided 2026-12-27) as in [ADR 0012](../../docs/adr/0012-storage-buckets.md): WebP, 800 px at most. That is under 85 MB for 548 images.
- **R-MIG-12** Old averages aren't moved, because Hoppd calculates its own. Neither are descriptions (decided 2026-12-26): many read like the breweries' own text. New ones are written later.

### Moving accounts
- **R-MIG-13** Only accounts with ratings are moved. Each keeps its user ID, email address, password and sign-up date.
- **R-MIG-14** A moved account is **unfinished**, like one started with Google (R-ACC-12), until its owner signs in, chooses a username and declares they are 18 or older. Until then nobody can find it. Unlike those, it isn't deleted after 30 days. Its address counts as not verified, like any other (R-ACC-61).
- **R-MIG-15** Accounts are moved before sign-up opens to others, so that nobody else can take their email addresses first.
- **R-MIG-16** The maintainer tells the 8 people beforehand, outside Hoppd: what is moved, where the privacy policy is, that their old password works, and that they can ask for their data to be deleted instead.

### Moving ratings
- **R-MIG-17** All ratings are moved in one run, to the same user IDs. They count in averages at once, without a name, even if their author's account is still unfinished.
- **R-MIG-18** Ratings are converted like this:

  | Old | New |
  |---|---|
  | `aromaRating`, `tasteRating`, `afterTasteRating` | Aroma, taste and aftertaste |
  | `overallRating` | Not moved; Hoppd calculates it (R-RAT-02) |
  | `createdAt` | Tasting date, as the date it was in Portugal, and when the rating was added |
  | (none) | Vessel and review: empty |

- **R-MIG-19** Keeping the old time as "added" stops moved ratings from filling Recently rated on Home.
- **R-MIG-20** Moved ratings are normal ratings afterwards. Ratings of a beer that was left out aren't moved, and the preview lists them.

## Order of work

1. **Now:** download the 548 image files from the old app's storage, while its project still exists.
2. Complete `beers.csv` and `breweries.csv`.
3. Once the Backoffice can import, and before the first release: try the files locally, then import them in production.
4. **Just before accounts open: make a new backup.** The old app may still be in use, and this one ends on 2026-12-19. Add any new beers to the Catalog.
5. Before sign-up opens: tell the 8 people, then move the accounts.
6. Once ratings work: make a last backup, stop using the old app, and move the ratings.
7. Afterwards: delete the backups and the working files.

## Assumptions to confirm

1. The 12 accounts without ratings aren't moved.
2. Moved people keep their password, and choose a username when they first sign in.
3. A moved account that is never finished stays until its owner asks for it to be deleted.
4. All 587 beers come over, except the repeated one and those the maintainer deletes from the file.
5. The score of 2.88 becomes 3.
6. The three breweries without beers are left out.
7. Shops stay as the brewery of their own brands, because the real brewer isn't always known.
8. Tags are converted as in R-MIG-10.
9. Ciders and kvass come over, in the family Other (decided 2026-12-25).

## Privacy

- Backups are needed until the ratings are moved. They are unencrypted files with email addresses and password hashes, so they should be kept encrypted when not in use.
- Moved people didn't sign up to Hoppd themselves, which is why they are told first (R-MIG-16).
- The working files hold nothing about people.

## References

- [ADR 0007: public instance](../../docs/adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0010: environments](../../docs/adr/0010-local-and-production-environments.md) and [ADR 0012: storage](../../docs/adr/0012-storage-buckets.md)
- [Catalog spec](../../docs/requirements/catalog/README.md), [families and styles](../../docs/requirements/catalog/beer-styles.md), [ratings spec](../../docs/requirements/ratings/README.md), [backoffice spec](../../docs/requirements/backoffice/README.md)
- [Order of work](../../docs/requirements/overview.md#order-of-work)
- Supabase: [importing users with their passwords](https://supabase.com/docs/guides/platform/migrating-to-supabase/auth0) and [source of the admin API](https://github.com/supabase/auth/blob/master/internal/api/admin.go)
- [ISO 3166 country codes](https://www.iso.org/iso-3166-country-codes.html)
