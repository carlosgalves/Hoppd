# Environments

Status: Draft (2026-12-28). Local Supabase runs with profiles, the Catalog tables and Hoppd's sign-in settings. The production project exists, but its [settings and accounts](#production-supabase-step-by-step) are not finished.

There are two environments, **local** and **production**, and no staging. The decision is in [ADR 0010](../adr/0010-local-and-production-environments.md). CI is a local environment that is created for each run and then thrown away.

## What each part uses

| | Local | CI | Production |
|---|---|---|---|
| **Supabase** | In Docker | In Docker, new each run | Hosted project in the EU |
| **Data** | `supabase/seed.sql` | The same, and an empty database | Real |
| **Web app** | `flutter run`, on localhost | Built, and tested in Chrome | Cloudflare Pages |
| **Android app** | Its own app ID and name | On emulators | The signed APK |
| **Backoffice** | On localhost | Built and tested | On the maintainer's computer, connected to production |
| **Splitwise, Open Food Facts, AI, push** | Fakes, or test credentials | Fakes | Real |
| **Turnstile** | Cloudflare's [test keys](https://developers.cloudflare.com/turnstile/troubleshooting/testing/) | The same | Real |
| **Emails** | Caught by the CLI's own mailbox, never sent | The same | Gmail |
| **Sentry** | Sends nothing | Sends nothing | On |

## Settings and secrets

A **setting** can be read by anyone who has the app, so it isn't secret. Examples: the Supabase URL and publishable key, the Sentry DSN and the Turnstile site key. A **secret** gives access to something.

| | Local | Production |
|---|---|---|
| **Settings of the apps** | `.env` in each app's folder, copied from `.env.example` | Variables of the `production` environment on GitHub. The Backoffice reads the ignored `.env.production`. |
| **Secrets of Edge Functions** | `supabase/functions/.env`, with real test credentials only when testing a real service | [Supabase secrets](https://supabase.com/docs/guides/functions/secrets) |
| **Secrets for deploying** | None | Secrets of the `production` environment on GitHub |

- Flutter reads settings while building, with `--dart-define-from-file`, which [accepts a `.env` file](https://github.com/flutter/flutter/blob/stable/packages/flutter_tools/lib/src/runner/flutter_command.dart). **Whatever is passed that way ends up inside the app**, so it must never be a secret.
- The file given to Flutter holds only settings. Secrets of Edge Functions go in a file of their own.
- **There is no `.env` at the root of the repository.** The Supabase CLI [reads secrets for `config.toml` from there](https://supabase.com/docs/guides/local-development/managing-config), so one file could end up holding both kinds.
- A secret in the wrong place is replaced with a new one at once. Deleting it from Git isn't enough.
- Every production secret is also in the maintainer's password manager, because GitHub and Supabase don't show it again.

### The files

| File | In Git | Read by |
|---|---|---|
| `apps/hoppd/.env` | No | Flutter, for the local app |
| `apps/backoffice/.env` | No | Flutter, for the Backoffice with local Supabase |
| `apps/backoffice/.env.production` | No | Flutter, for the Backoffice with production |
| `supabase/functions/.env` | No | [`supabase start`](https://supabase.com/docs/guides/functions/secrets), for Edge Functions |
| `.env.example` beside each `.env` | Yes | People. It has every name and a comment, and never a real key. |

The app has no `.env.production`: only the release workflow builds it for production, from GitHub's variables. CI makes its files from the examples and the keys that `supabase status` prints.

### Settings of the apps

All of these are public.

| Name | App | Backoffice | Local value |
|---|---|---|---|
| `APP_ENV` | ✓ | ✓ | `local`. The other value is `production`. |
| `SUPABASE_URL` | ✓ | ✓ | `http://127.0.0.1:54321`, or the computer's network address for a real phone |
| `SUPABASE_PUBLISHABLE_KEY` | ✓ | ✓ | From `supabase status` |
| `WEB_APP_URL` | ✓ | | `http://localhost:3000`. Used in shared links. |
| `TURNSTILE_SITE_KEY` | ✓ (web) | | Cloudflare's test key |
| `SENTRY_DSN` | ✓ | ✓ | Empty: nothing is sent |
| `GOOGLE_WEB_CLIENT_ID` | ✓ | | Empty: Google sign-in is hidden |
| `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_API_KEY_ANDROID`, `FIREBASE_APP_ID_ANDROID`, `FIREBASE_API_KEY_WEB`, `FIREBASE_APP_ID_WEB`, `FIREBASE_VAPID_KEY` | ✓ | | Empty: push is off |

- Firebase's API keys [aren't secret](https://firebase.google.com/docs/projects/api-keys), and the [VAPID key](https://firebase.google.com/docs/cloud-messaging/flutter/client) here is the public one.
- **The app refuses to start** if `APP_ENV`, `SUPABASE_URL` or `SUPABASE_PUBLISHABLE_KEY` is missing. In production, the release build fails if any setting is empty.
- `config.dart` is the only file that reads them.
- The app's version isn't a setting. It comes from `pubspec.yaml`.

### Variables of Edge Functions

| Name | Secret | Used by | Local value |
|---|---|---|---|
| `APP_ENV` | | All | `local` |
| `WEB_APP_URL` | | All, for which address may call them; `splitwise`, to return to the app | `http://localhost:3000` |
| `SENTRY_DSN` | | All | Empty |
| `TURNSTILE_SECRET_KEY` | ✓ | `sign_up` | Cloudflare's test key |
| `FCM_SERVICE_ACCOUNT` | ✓ | `send_push` | Empty: a fake |
| `SPLITWISE_CLIENT_ID` | | `splitwise` | Empty: a fake |
| `SPLITWISE_CLIENT_SECRET` | ✓ | `splitwise` | Empty: a fake |
| `SPLITWISE_STATE_KEY` | ✓ | `splitwise`, to sign `state` | Any text |
| `AI_API_KEY` | ✓ | `ai_suggest` | Empty: a fake |

- **A fake is used only when `APP_ENV` is `local`.** In production, a missing key is an error, except `AI_API_KEY`, whose absence turns AI off ([ADR 0018](../adr/0018-no-feature-flag-service.md)).
- Supabase adds [its own variables](https://supabase.com/docs/guides/functions/secrets), such as `SUPABASE_URL` and `SUPABASE_SECRET_KEYS`. They are never set by hand, and no other name may start with `SUPABASE_`.
- **Kept elsewhere:** Users' Splitwise tokens are in Vault. The Gmail app password and the Google client secret are in Supabase's sign-in settings.

### Secrets of the workflows

| Name | `production` | `backup` | For |
|---|---|---|---|
| [`SUPABASE_ACCESS_TOKEN`](https://supabase.com/docs/guides/deployment/managing-environments), `SUPABASE_DB_PASSWORD` | ✓ | | Migrations and Edge Functions |
| `SUPABASE_PROJECT_ID` (not secret) | ✓ | | The same |
| [`CLOUDFLARE_API_TOKEN`](https://developers.cloudflare.com/workers/wrangler/system-environment-variables/), `CLOUDFLARE_ACCOUNT_ID` (not secret) | ✓ | | Uploading the web app. The token can change only Pages. |
| `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` | ✓ | | Signing the APK |
| `BACKUP_DB_URL` | ✓ | ✓ | Copying the database |
| [`BACKUP_STORAGE_ACCESS_KEY_ID`, `BACKUP_STORAGE_SECRET_ACCESS_KEY`](https://supabase.com/docs/guides/storage/s3/authentication) | ✓ | ✓ | Copying the images. **This key can also change and delete every image**, because Supabase has none that only reads. |
| [`R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`](https://developers.cloudflare.com/r2/api/tokens/) | ✓ | ✓ | Saving the backup, in that bucket only |
| `R2_ENDPOINT`, `R2_BUCKET`, `BACKUP_AGE_PUBLIC_KEY` (not secret) | ✓ | ✓ | The same, and encrypting |
| [`SENTRY_CRON_URL`](https://docs.sentry.io/product/crons/getting-started/http/) | ✓ | ✓ | Reporting that the backup ran |

The environment `version` has only `VERSION_APP_PRIVATE_KEY`, and `VERSION_APP_ID`, which isn't secret. They let `version.yml` push to `main` ([CI/CD](ci-cd.md#after-a-merge)).

What isn't secret is a GitHub variable. The private `age` key is never on GitHub ([ADR 0013](../adr/0013-backups.md)).

### GitHub environments

| Environment | Used by | Runs from | Approval | Secrets |
|---|---|---|---|---|
| `production` | `release.yml` | Tags `v*` | The maintainer | Supabase access, Cloudflare Pages, Android signing key, and those of `backup` |
| `version` | `version.yml` | `main` | None, since it runs after merges | The key of the GitHub App that raises the version |
| `backup` | `backup.yml` | `main` | None, since it runs every day | Database connection, access to the images and the R2 bucket |

- A job sees an environment's secrets [only after it is approved](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments). Checks on pull requests use no environment and no secrets.
- On GitHub's free plan, approval works **only in a public repository**. Hoppd's is public ([ADR 0004](../adr/0004-free-personal-project-no-stores.md)).
- "Prevent self-review" stays off, or the maintainer couldn't approve their own release.

## Keeping them apart

- The local and production Android apps can be installed side by side. Only the release workflow builds the production one.
- Settings are local unless someone changes them, and a local build shows a "local" label. It isn't forced to use an address on the same computer, because a real phone reaches the computer through the network.
- The Backoffice always shows which environment it is connected to, and production looks clearly different.
- Production data never goes to local, except in a practice restore ([ADR 0013](../adr/0013-backups.md)).
- Nobody changes the production schema in the dashboard. It would no longer match the migrations.

## Set up by hand

Everything else comes from files in the repository. These can't, or are done only once:

| Where | What |
|---|---|
| **Supabase** | The project and the Admin account: [step by step](#production-supabase-step-by-step). The email server is left to [issue 358](https://github.com/carlosgalves/Hoppd/issues/358). Change the minimum version and the two switches ([ADR 0018](../adr/0018-no-feature-flag-service.md)). |
| **Cloudflare** | The Pages project, the Turnstile widget, and the R2 bucket in the EU with its 30-day rule |
| **Google and Firebase** | The Hoppd email address, with two-factor sign-in and an app password. The Google sign-in clients for web and Android, and the push project |
| **Sentry** | The organisation, in the EU: this can't be changed later. The uptime and backup monitors. |
| **Splitwise** | The registered app |
| **GitHub** | The rulesets ([ADR 0022](../adr/0022-branches-and-pull-requests.md)), the three environments, the version labels, the GitHub App that raises the version ([step by step](#the-github-app-that-raises-the-version-step-by-step)), secret scanning and push protection |

### Production Supabase, step by step

`supabase/config.toml` holds the sign-in settings of both environments. Local Supabase reads it when it starts, and [`supabase config push`](https://supabase.com/docs/guides/local-development/config-as-code) sends it to production. What the file doesn't declare stays as it is there, so the email server and its password are never in the repository.

1. **Project:** create it in an EU region, with the same major version of Postgres as `config.toml`. [The region can't be changed afterwards](https://supabase.com/docs/guides/platform/regions). Save the database password in the password manager.
2. **Sign-in settings:** see what would change, then send it. `<ref>` is the project's ID, from `supabase projects list`.

   ```bash
   supabase config diff --remote=<ref>
   supabase config push --remote=<ref>
   ```

3. **Admin account:** in the dashboard, under Authentication, add an Admin account with the address and password that [security](../architecture/security.md#the-admin-account) asks for, already confirmed. Then give it the role in the SQL editor. It should say that one row changed:

   ```sql
   update auth.users
   set raw_app_meta_data = raw_app_meta_data || '{"role": "admin"}'
   where email = '<address>';
   ```

4. **Keys:** put the project's URL and publishable key, its ID, the database password and an access token where [Settings and secrets](#settings-and-secrets) says.
5. **Check:** sign up with a test address and sign in without confirming it. Sign in as the Admin. Then delete the test account.

The email server, and a check that a reset email arrives, wait for [issue 358](https://github.com/carlosgalves/Hoppd/issues/358). Until then production cannot send email.

- **The web address** in `config.toml` is the local one. Once the web app has a public address, production needs its own `site_url`, in a [`[remotes.production]`](https://supabase.com/docs/guides/deployment/branching/configuration) block. Until then, links in production emails lead to localhost.
- **A job in the database that calls an Edge Function** reads the secret key [from Vault](https://supabase.com/docs/guides/functions/schedule-functions). The key is added by hand with the first such job.

### The GitHub App that raises the version, step by step

Do steps 1 to 4 before `version.yml` first runs. If the environment `version` is missing, [GitHub creates it](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments) without the limit to `main`.

1. **App:** [register it](https://docs.github.com/en/apps/creating-github-apps/registering-a-github-app/registering-a-github-app), without a webhook, for this account only. Its repository permissions are Contents: read and write, and Pull requests: read. Create a private key.
2. **Installation:** install it only in this repository.
3. **Environment:** create `version`, allow only the branch `main`, and add the secret `VERSION_APP_PRIVATE_KEY`, with the whole key file, and the variable `VERSION_APP_ID`. Then delete the file.
4. **Ruleset for `main`:** add the app to the bypass list, as "Always allow".
5. **Required check:** in the same ruleset, require `version-label` from GitHub Actions, once it has run on a pull request.

## Assumptions to confirm

- At most 20 emails an hour, and 60 sign-ins and session renewals in 5 minutes from one address. The rest are Supabase's defaults.
- The web app runs on `http://localhost:3000` locally, so that links in local emails open it.
- The daily backup has its own GitHub environment without approval. A change merged to `main` could therefore reach the database connection and the images, which is one more reason to review changes to workflows with care.
- Each app has its own `.env`, although three names repeat, so that the Backoffice can point to production while the app stays local.
- Google sign-in and push are off locally unless their settings are filled in.
- The names above. `AI_API_KEY` may change once a provider is chosen.

## To check while building

- How `firebase-messaging-sw.js` gets the Firebase settings, because a service worker can't read what Flutter was built with.
- That Android push works with settings given in Dart, without a `google-services.json` file.
- Whether the backup can use a database account that only reads, and still copy the `auth` schema.
- Whether the release should also run `supabase config push`. It covers every sign-in setting except the email server, which is entered by hand.

## References

- Supabase: [settings as code](https://supabase.com/docs/guides/local-development/config-as-code), [available regions](https://supabase.com/docs/guides/platform/regions), [rate limits](https://supabase.com/docs/guides/auth/rate-limits) and [scheduled functions](https://supabase.com/docs/guides/functions/schedule-functions)
- [Supabase local development](https://supabase.com/docs/guides/local-development) and [managing environments](https://supabase.com/docs/guides/deployment/managing-environments)
- GitHub: [deployments and environments](https://docs.github.com/en/actions/reference/workflows-and-actions/deployments-and-environments), [managing environments](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments) and [registering a GitHub App](https://docs.github.com/en/apps/creating-github-apps/registering-a-github-app/registering-a-github-app)
- Supabase: [Edge Function secrets](https://supabase.com/docs/guides/functions/secrets), [`config.toml`](https://supabase.com/docs/guides/local-development/managing-config) and [Storage access keys](https://supabase.com/docs/guides/storage/s3/authentication)
- Firebase: [API keys](https://firebase.google.com/docs/projects/api-keys) and [push in Flutter](https://firebase.google.com/docs/cloud-messaging/flutter/client)
- Cloudflare: [Wrangler's variables](https://developers.cloudflare.com/workers/wrangler/system-environment-variables/) and [R2 tokens](https://developers.cloudflare.com/r2/api/tokens/)
- [Sentry cron monitoring over HTTP](https://docs.sentry.io/product/crons/getting-started/http/)
- [Flutter flavors](https://docs.flutter.dev/deployment/flavors)
- [Cloudflare Turnstile: testing](https://developers.cloudflare.com/turnstile/troubleshooting/testing/)
- ADRs [0007](../adr/0007-public-instance-auth-privacy-hosting.md), [0010](../adr/0010-local-and-production-environments.md), [0013](../adr/0013-backups.md), [0014](../adr/0014-error-monitoring-with-sentry.md) and [0018](../adr/0018-no-feature-flag-service.md)
