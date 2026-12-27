# Hoppd

Hoppd is a free app for finding and rating beers, keeping collections, and sharing the beers and costs of a group. It is made for the web and Android, in English and Portuguese.

**Status:** being designed. There is no code to run yet.

| Looking for | Where |
|---|---|
| What Hoppd will do | [Vision and scope](docs/requirements/vision-and-scope.md) |
| All documentation | [docs](docs/README.md) |
| What its words mean | [Glossary](GLOSSARY.md) |
| Work to be done | [Issues](https://github.com/carlosgalves/Hoppd/issues) |
| What changed in each version | [Changelog](CHANGELOG.md) |

## Planned features

- **[Catalog](docs/requirements/catalog/README.md):** search, filter, browse and scan beers and breweries, and submit missing ones.
- **[Ratings and reviews](docs/requirements/ratings/README.md):** score a beer's aroma, taste and aftertaste, and optionally review it.
- **[Collections](docs/requirements/collections/README.md):** keep lists of beers, such as a wishlist.
- **[Friends](docs/requirements/social/README.md):** connect with friends and control who sees what.
- **[Shelves](docs/requirements/shelves/README.md):** track a group's beer: what is there, who bought it, the price paid and who drank it. Optionally send the costs to Splitwise.
- **[Accounts and privacy](docs/requirements/accounts/README.md):** manage a profile, export your data and delete your account.

Admins maintain the Catalog in a separate [Backoffice](docs/requirements/backoffice/README.md), with optional [help from AI](docs/requirements/ai/README.md). The [vision and scope](docs/requirements/vision-and-scope.md#2-scope-and-limitations) has the full list, and what is left out.

## Secret scan

`tool/scan_secrets.sh` looks for secrets in the files Git would publish and in the Git history. It needs [Betterleaks](https://github.com/betterleaks/betterleaks) 2.0.3.

On Linux x86-64:

```bash
curl -sSfL -o betterleaks.tgz https://github.com/betterleaks/betterleaks/releases/download/v2.0.3/betterleaks_2.0.3_linux_x64.tar.gz
echo "08300905d9c526a19712779ba05084a734ed9fdcc633da72a8ec4a708a6ba2ac  betterleaks.tgz" | sha256sum -c
tar -xzf betterleaks.tgz betterleaks
mkdir -p ~/.local/bin
install -m 755 betterleaks ~/.local/bin/betterleaks
```

`~/.local/bin` must be on `PATH`.

Other systems: download the matching archive from the [v2.0.3 release](https://github.com/betterleaks/betterleaks/releases/tag/v2.0.3), check it against `checksums.txt`, and put `betterleaks` on `PATH`. Then run `tool/scan_secrets.sh`.

## Licence

[AGPL-3.0](LICENSE). You may use, change and share Hoppd. If you run a changed version for other people, you must offer them its source code.
