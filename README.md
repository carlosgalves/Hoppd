# Hoppd

Hoppd is a free app for finding and rating beers, keeping collections, and sharing the beers and costs of a group. It is made for the web and Android, in English and Portuguese.

**Status:** the empty apps, packages and local server exist. There are no features yet.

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

## Run it

Needs Flutter 3.47.5.

```bash
flutter pub get
```

Copy the app's settings, then fill `SUPABASE_PUBLISHABLE_KEY` from `supabase status`:

```bash
cp apps/hoppd/.env.example apps/hoppd/.env
```

The app on Android, as the local install:

```bash
cd apps/hoppd
flutter run --flavor local -t lib/main_android.dart --dart-define-from-file=.env
```

The app in Chrome:

```bash
cd apps/hoppd
flutter run -d chrome --web-port 3000 -t lib/main_web.dart --dart-define-from-file=.env
```

Copy the Backoffice settings, then fill `SUPABASE_PUBLISHABLE_KEY` from `supabase status`:

```bash
cp apps/backoffice/.env.example apps/backoffice/.env
```

The Backoffice in Chrome:

```bash
cd apps/backoffice
flutter run -d chrome --dart-define-from-file=.env
```

In Android Studio, open the repository root. The run configurations **Hoppd on Android**, **Hoppd in Chrome** and **Backoffice in Chrome** start the same three launches. Copy `apps/hoppd/.env` and `apps/backoffice/.env` first. Choose an Android device or Chrome, then Run.

The production Android app is `app.hoppd` and the local one is `app.hoppd.local`, so both can be installed together.

## Build the signed Android app

Only the maintainer can do this, because it needs Hoppd's [signing key](docs/adr/0017-release-strategy.md). Android accepts an update only if it is signed with the same key. Neither the key nor its password goes in Git.

1. Create `apps/hoppd/android/key.properties`, which Git ignores. The key is a PKCS12 file, so both passwords are the same:

   ```properties
   storeFile=/absolute/path/to/hoppd-release.p12
   storePassword=<password>
   keyAlias=hoppd
   keyPassword=<password>
   ```

2. Copy `apps/hoppd/.env.example` to a file outside the repository. Set `APP_ENV=production`, and fill in the [production settings](docs/operations/environments.md#settings-and-secrets). `SUPABASE_URL` and `WEB_APP_URL` must start with `https://`, or the app refuses to start.

3. Build it:

   ```bash
   cd apps/hoppd
   flutter build apk --release --flavor production -t lib/main_android.dart --dart-define-from-file=<settings file>
   ```

   The APK is `build/app/outputs/flutter-apk/app-production-release.apk`. Without `key.properties`, the build stops and says so. It never uses the debug key.

4. Check who signed it, with `apksigner` from Android's build tools. It must show `CN=Hoppd`, not `CN=Android Debug`:

   ```bash
   apksigner verify --print-certs build/app/outputs/flutter-apk/app-production-release.apk
   ```

## Local server

Needs Docker and the [Supabase CLI](https://supabase.com/docs/guides/local-development) 3.8.0.

On Linux x86-64:

```bash
curl -sSfL -o supabase.tgz https://github.com/supabase/cli/releases/download/v3.8.0/supabase_3.8.0_linux_amd64.tar.gz
echo "2400039a779e802bd6b347e153162b6bc22e9961d160e3fabe14d032a9dffc96  supabase.tgz" | sha256sum -c &&
tar -xzf supabase.tgz supabase &&
mkdir -p ~/.local/bin &&
install -m 755 supabase ~/.local/bin/supabase
```

`~/.local/bin` must be on `PATH`.

Other systems: download the matching archive from the [v3.8.0 release](https://github.com/supabase/cli/releases/tag/v3.8.0), check it against `checksums.txt`, and put `supabase` on `PATH`.

Start, reset and stop it from the repository root:

```bash
supabase start
supabase db reset
supabase stop
```

`supabase start` prints the local URL and keys. They stay on this computer.

After a change to `supabase/config.toml`, stop it and start it again. After a change to `supabase/seed.sql`, reset it.

The local Admin is `admin@example.com`, with the password `local-admin-only`. Emails are never sent: read them at `http://127.0.0.1:54324`.

Database tests and linters, with the stack running:

```bash
supabase test db
supabase db lint --schema public --fail-on error
supabase db advisors --fail-on error
```

`supabase db lint` without `--schema public` also inspects Supabase's `extensions` schema. CLI 3.8.0 currently reports an error there in `extensions.apply_pg_net_grants`, which is not Hoppd code.

## Check a change

`tool/check.sh` runs every check that a change must pass. `tool/check.sh --fix` first applies the fixes that tools can make, and then formats the code.

Needs Flutter 3.47.5, the Supabase CLI 3.8.0, Betterleaks 2.0.3, [OSV-Scanner](https://github.com/google/osv-scanner) 2.7.1, [ShellCheck](https://www.shellcheck.net/) 0.12.0, [Deno](https://deno.com/) 2.9.10, [actionlint](https://github.com/rhysd/actionlint) 1.7.12, [zizmor](https://docs.zizmor.sh/) 1.33.1, and Bloc's tools 0.1.0-dev.26. Local Supabase must be running.

On Linux x86-64, after Flutter, Supabase and Betterleaks:

```bash
curl -sSfL -o osv-scanner https://github.com/google/osv-scanner/releases/download/v2.7.1/osv-scanner_linux_amd64
echo "fb7dab19a8bd9bbe5c3189f09d4b7ee1820c9553a23bac202648a56efd2f6ee8  osv-scanner" | sha256sum -c &&
chmod +x osv-scanner &&
mkdir -p ~/.local/bin &&
install -m 755 osv-scanner ~/.local/bin/osv-scanner

curl -sSfL -o shellcheck.tar.xz https://github.com/koalaman/shellcheck/releases/download/v0.12.0/shellcheck-v0.12.0.linux.x86_64.tar.xz
echo "28827970d4166f58329182a0593f506ea54b40e34f18414ff43392baff9dc754  shellcheck.tar.xz" | sha256sum -c &&
tar -xf shellcheck.tar.xz &&
install -m 755 shellcheck-v0.12.0/shellcheck ~/.local/bin/shellcheck

curl -sSfL -o deno.zip https://github.com/denoland/deno/releases/download/v2.9.10/deno-x86_64-unknown-linux-gnu.zip
echo "8ce63c0f2940d01c56d01c24669876398f2308ace98791f0648e882e09cb2b63  deno.zip" | sha256sum -c &&
unzip -o deno.zip &&
install -m 755 deno ~/.local/bin/deno

curl -sSfL -o actionlint.tgz https://github.com/rhysd/actionlint/releases/download/v1.7.12/actionlint_1.7.12_linux_amd64.tar.gz
echo "8aca8db96f1b94770f1b0d72b6dddcb1ebb8123cb3712530b08cc387b349a3d8  actionlint.tgz" | sha256sum -c &&
tar -xzf actionlint.tgz actionlint &&
install -m 755 actionlint ~/.local/bin/actionlint

curl -sSfL -o zizmor.tgz https://github.com/zizmorcore/zizmor/releases/download/v1.33.1/zizmor-x86_64-unknown-linux-gnu.tar.gz
echo "3e6a301c7a820a2501915f5a9de8c0486da82bdec7965f068477538a98743d43  zizmor.tgz" | sha256sum -c &&
tar -xzf zizmor.tgz zizmor &&
install -m 755 zizmor ~/.local/bin/zizmor

dart pub global activate bloc_tools 0.1.0-dev.26
```

`~/.local/bin` and the Dart pub cache `bin` directory must be on `PATH`. Then, from the repository root:

```bash
supabase start
tool/check.sh
```

`tool/check.sh --job dart` runs one GitHub job's part: `dart`, `dart-tests`, `server`, `web`, `security` or `docs`.

## Secret scan

`tool/scan_secrets.sh` looks for secrets in the files Git would publish and in the Git history, except in tests. It needs [Betterleaks](https://github.com/betterleaks/betterleaks) 2.0.3.

On Linux x86-64:

```bash
curl -sSfL -o betterleaks.tgz https://github.com/betterleaks/betterleaks/releases/download/v2.0.3/betterleaks_2.0.3_linux_x64.tar.gz
echo "08300905d9c526a19712779ba05084a734ed9fdcc633da72a8ec4a708a6ba2ac  betterleaks.tgz" | sha256sum -c &&
tar -xzf betterleaks.tgz betterleaks &&
mkdir -p ~/.local/bin &&
install -m 755 betterleaks ~/.local/bin/betterleaks
```

`~/.local/bin` must be on `PATH`.

Other systems: download the matching archive from the [v2.0.3 release](https://github.com/betterleaks/betterleaks/releases/tag/v2.0.3), check it against `checksums.txt`, and put `betterleaks` on `PATH`. Then run `tool/scan_secrets.sh`.

## Licence

[AGPL-3.0](LICENSE). You may use, change and share Hoppd. If you run a changed version for other people, you must offer them its source code.
