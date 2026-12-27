# Architecture overview

Status: Draft (2026-12-26). Nothing is deployed yet. The deployment diagram has to be checked against the real setup before launch.

What Hoppd is made of, what it depends on and where each part runs. It has three views, from the outside in: the first two follow the [C4 model](https://c4model.com/), and the third is a [deployment diagram](https://c4model.com/diagrams/deployment). The reasons are in the [ADRs](../adr/), and the inside of the apps is in [client architecture](client.md). Terms follow the [glossary](../../GLOSSARY.md).

## Context

Who uses Hoppd, and which outside services it needs.

```mermaid
flowchart TB
    visitor(["<b>Visitor or User</b><br>Finds and rates beer,<br>keeps Shelves"])
    admin(["<b>Admin</b><br>Maintains the Catalog"])
    hoppd["<b>Hoppd</b><br>Android app, web app,<br>Backoffice and server"]

    subgraph people["Used by people through Hoppd"]
        google["<b>Google sign-in</b>"]
        splitwise["<b>Splitwise</b><br>Shared expenses"]
        fcm["<b>Firebase Cloud Messaging</b><br>Push"]
    end
    subgraph support["Used by Hoppd itself"]
        off["<b>Open Food Facts</b><br>Names of unknown barcodes"]
        turnstile["<b>Cloudflare Turnstile</b><br>CAPTCHA on web sign-up"]
        ai["<b>AI provider</b><br>Not chosen yet"]
        sentry["<b>Sentry</b><br>Errors and monitoring"]
        github["<b>GitHub Releases</b><br>Android app and updates"]
    end

    visitor -->|Uses the app| hoppd
    admin -->|Uses the Backoffice| hoppd
    hoppd --> people
    hoppd --> support
```

When Splitwise, Open Food Facts, push, Sentry or AI fails, only the feature that uses it stops (NFR-21). What each service may receive is in [ADR 0007](../adr/0007-public-instance-auth-privacy-hosting.md), [ADR 0014](../adr/0014-error-monitoring-with-sentry.md), [ADR 0021](../adr/0021-push-notifications.md) and the capability specs.

## Containers

In C4, a container is a part that runs or stores data on its own, such as an app or a database. It has nothing to do with Docker.

```mermaid
flowchart TB
    visitor(["<b>Visitor or User</b>"])
    admin(["<b>Admin</b>"])

    subgraph hoppd["Hoppd"]
        android["<b>Android app</b><br>Flutter"]
        web["<b>Web app</b><br>Flutter web"]
        backoffice["<b>Backoffice</b><br>Flutter web, on localhost only"]
        sqlite[("<b>Device database</b><br>SQLite, with drift")]

        subgraph supabase["Supabase"]
            subgraph entry["What the apps call"]
                auth["<b>Auth</b><br>Accounts and sessions"]
                api["<b>Data API</b><br>PostgREST"]
                realtime["<b>Realtime</b><br>Signals that something changed"]
                storage["<b>Storage</b><br>Images"]
                functions["<b>Edge Functions</b><br>Secrets and outside services"]
            end
            postgres[("<b>Postgres</b><br>Data, security rules,<br>database functions, scheduled jobs")]
        end
    end

    visitor --> android
    visitor --> web
    admin --> backoffice
    android -->|Reads and saves| sqlite
    android -->|HTTPS, WebSocket| entry
    web -->|HTTPS, WebSocket| entry
    backoffice -->|HTTPS| entry
    entry <--> postgres
```

- **Hoppd has no API server of its own.** Edge Functions are the only endpoints written by hand, and only for what needs a secret or an outside service ([ADR 0011](../adr/0011-where-server-rules-run.md)).
- **Security is in Postgres.** The apps are not trusted: Row Level Security decides what each account can read and change, in tables and in Storage ([ADR 0003](../adr/0003-supabase-backend.md)).
- **Only the Android app has a database on the device.** The web app and the Backoffice need a connection ([ADR 0009](../adr/0009-offline-first-and-realtime.md)).
- **The Backoffice doesn't use Realtime.**
- **Postgres also starts work:** its triggers send the Realtime signals, and its scheduled jobs pick up what wasn't done at once, such as push that failed.

## Deployment

Where each part runs in production. The local environment is in [ADR 0010](../adr/0010-local-and-production-environments.md).

![The web app from Cloudflare Pages and the Android app from GitHub Releases run on the User's devices, and the Backoffice on the maintainer's computer. All three call one Supabase project in the EU, whose Edge Functions call the outside services. GitHub Actions deploys everything and stores encrypted backups in Cloudflare R2.](diagrams/deployment.svg)

| Part | Runs on | Gets there by |
|---|---|---|
| Android app | The User's phone | A signed APK from GitHub Releases, installed by hand. The app can download updates, and the User confirms installing them ([ADR 0007](../adr/0007-public-instance-auth-privacy-hosting.md)) |
| Web app and its service worker | The User's browser | Cloudflare Pages |
| Backoffice | The maintainer's computer, never deployed ([ADR 0006](../adr/0006-admin-role-and-localhost-backoffice.md)) | Built from the repository |
| Database, security rules, buckets and Edge Functions | One Supabase project in the EU | The release workflow, from files in the repository |
| Backups | A private Cloudflare R2 bucket in the EU | A daily job, and before each production migration ([ADR 0013](../adr/0013-backups.md)) |

- **The EU:** the database, images, backups and error reports stay there. Push, Google sign-in, emails that verify an address or reset a password, Turnstile and Splitwise are the exceptions (NFR-07).
- **Releases:** the maintainer starts one workflow for a version tag, and approves it once the checks pass. The order of its steps is in [ADR 0017](../adr/0017-release-strategy.md).
- **Cost:** everything stays within free plans (NFR-11).
- **Not in the diagram:** the email server that sends password resets, the Turnstile widget that the web app shows on sign-up, and the Android app checking GitHub for a new version and downloading it.

## Assumptions to confirm

- Supabase is drawn as part of Hoppd, not as an outside service, because Hoppd's data and rules live in it.
- The Backoffice is used on the maintainer's computer. Another Admin would need to run it on their own.

## Still open

- The AI provider, and where image clean-up runs ([AI spec](../requirements/ai/README.md)).

## Changing a diagram

The first two are [Mermaid](https://mermaid.js.org/), in this file. The deployment diagram is [`diagrams/deployment.drawio`](diagrams/deployment.drawio); export it as described in [client architecture](client.md#changing-a-diagram).

## References

- [C4 model](https://c4model.com/): [system context](https://c4model.com/diagrams/system-context), [container](https://c4model.com/diagrams/container) and [deployment](https://c4model.com/diagrams/deployment) diagrams
- [Supabase architecture](https://supabase.com/docs/guides/getting-started/architecture)
- [Cloudflare Pages](https://developers.cloudflare.com/pages/) and [R2 data location](https://developers.cloudflare.com/r2/reference/data-location/)
- [Non-functional requirements](../requirements/non-functional.md)
- ADRs [0003](../adr/0003-supabase-backend.md), [0006](../adr/0006-admin-role-and-localhost-backoffice.md), [0007](../adr/0007-public-instance-auth-privacy-hosting.md), [0009](../adr/0009-offline-first-and-realtime.md), [0010](../adr/0010-local-and-production-environments.md), [0011](../adr/0011-where-server-rules-run.md), [0013](../adr/0013-backups.md), [0014](../adr/0014-error-monitoring-with-sentry.md), [0017](../adr/0017-release-strategy.md) and [0021](../adr/0021-push-notifications.md)
