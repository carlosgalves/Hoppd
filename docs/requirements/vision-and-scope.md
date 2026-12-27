# Vision and scope

- **Status:** Accepted on 2026-12-24
- **Date:** 2026-12-24
- **Owner:** Maintainer

Why Hoppd exists, what it covers and what it leaves out. Detailed behaviour belongs in the capability specs, and decisions in the [ADRs](../adr/). Terms follow the [glossary](../../GLOSSARY.md).

**Settled on 2026-12-24:** what counts as success, the expected scale, features taking priority, and measuring with database counts only.

## 1. Business requirements

### 1.1 Background

People who like trying out different beers and rating them, whether by themselves or with friends 
need a way to record this without using paper notes and something that could be lost. 

There needs to be an easy to access and easy to use solution that allows tracking the beers that someone has tried,
rating them and, when sharing with friends it is important to keep track of who bought what, how much they paid for it,
and by whom the expense should be divided.



### 1.2 Vision statement

For friends who want to enjoy beer together and want to remember and share what they drink,
Hoppd is a free open-source app that has a beer and brewery catalog with detailed info 
such as beer styles and characteristics, ratings and shared shelves.

Hoppd links each beer to what you and your friends thought of it, and to who bought and drank it.

### 1.3 Business objectives

| ID | Objective |
|---|---|
| **BO-1** | Friends share their beer experiences through Hoppd. |
| **BO-2** | Groups use Shelves to track the beer they share. |
| **BO-3** | The Catalog is good enough that friends can find and rate the beers they drink. This supports BO-1 and BO-2. |
| **BO-4** | Friends can split the bill externally with automatic linking with Hoppd |
| **BO-5** | Hoppd is a complete, public portfolio project. |

### 1.4 Assumptions and dependencies

- Hoppd is expected to have 10 to 20 Users (decided 2026-12-24).
- Friends will use the web app, or install an Android APK from outside a store.
- An Admin can seed the Catalog and handle all submissions.
- Hoppd depends on Supabase, Cloudflare (Pages, Turnstile and R2), Google sign-in, Firebase Cloud Messaging, Open Food Facts, Splitwise, Sentry and GitHub. Each must stay within its free tier.
- The existing app's data can be exported in a usable form. The mapping is in the [migration spec](../../.scratch/migration/spec.md).

## 2. Scope and limitations

### 2.1 Major features

One feature per [capability](overview.md). Priority means importance to the objectives. **It is not a release order, and nothing here is cut.**

| ID | Feature | Description | Priority | Supports | Scope status |
|---|---|---|---|---|---|
| FE-1 | Catalog (`CAT`) | Search, filter, browse and scan beers and breweries. Submit missing ones. | High | BO-1, BO-3 | [Settled](catalog/README.md) |
| FE-2 | Ratings and reviews (`RAT`) | Score beers and optionally review them. | High | BO-1 | [Settled](ratings/README.md) |
| FE-3 | Collections (`COL`) | Keep lists of beers, such as rated beers and a wishlist. | Medium | BO-1 | [Settled](collections/README.md) |
| FE-4 | Friendships and visibility (`SOC`) | Connect with friends and control who sees what. | High | BO-1, BO-2 | [Settled](social/README.md) |
| FE-5 | Shelves (`SHF`) | Track a group's beer: what is there, who bought it, the price paid and who drank it. Optionally Send to Splitwise. | High | BO-2, BO-4 | [Settled](shelves/README.md) |
| FE-6 | Accounts and privacy (`ACC`) | Sign up, sign in, manage a profile, export data and delete the account. | High | BO-1, BO-2 | [Settled](accounts/README.md) |
| FE-7 | Backoffice (`BO`) | Admins moderate submissions and maintain the Catalog. | High | BO-3 | [Settled](backoffice/README.md) |
| FE-8 | AI catalog help and image processing (`AI`) | Help fill in Catalog details and prepare beer and brewery images. | Low | BO-3 | [Settled](ai/README.md) |
| FE-9 | Migration (`MIG`) | Bring over beers, breweries, accounts and ratings from the existing app ([ADR 0007](../adr/0007-public-instance-auth-privacy-hosting.md)). | Medium | BO-1 | [Draft](../../.scratch/migration/spec.md) |

FE-1 to FE-9 all count towards BO-5. The `BO` code in FE-7 is ADR 0008's capability code for the Backoffice; `BO-1` to `BO-5` in this document are business objectives.

### 2.2 Releases

What has to be built first is in the [overview](overview.md#order-of-work).

### 2.3 Out of scope

Decided:

| ID | Excluded | Why |
|---|---|---|
| OUT-1 | iOS app | Extra cost with no current need. iOS users can use the web app ([ADR 0001](../adr/0001-flutter-client-web-and-android.md)). |
| OUT-2 | App store distribution, and Android updates installed without the User confirming | Store compliance is not worth it at this scale. The Android app can download an update, and the User confirms installing it ([ADR 0004](../adr/0004-free-personal-project-no-stores.md), [ADR 0007](../adr/0007-public-instance-auth-privacy-hosting.md)). |
| OUT-3 | Ads, subscriptions and paid tiers | Hoppd is free, and the Splitwise API terms require non-commercial use ([ADR 0004](../adr/0004-free-personal-project-no-stores.md)). |
| OUT-4 | Debts, balances, settlement and currency conversion | Splitwise handles money ([ADR 0005](../adr/0005-shelves-track-beer-splitwise-handles-money.md)). |
| OUT-5 | A deployed Backoffice | It runs only on localhost ([ADR 0006](../adr/0006-admin-role-and-localhost-backoffice.md)). |
| OUT-6 | Email notifications | In-app notifications and push are enough. The only emails Hoppd sends verify an address or reset a password ([ADR 0007](../adr/0007-public-instance-auth-privacy-hosting.md)). |
| OUT-7 | Formal retention schedules and privacy audits | Too heavy for a hobby project ([ADR 0007](../adr/0007-public-instance-auth-privacy-hosting.md)). |
| OUT-8 | Bulk import or storage of Open Food Facts data | Avoids database licence obligations ([catalog spec](catalog/README.md)). |
| OUT-9 | App languages other than English and `pt-PT` | These are the app's languages ([catalog spec](catalog/README.md)). |
| OUT-10 | Usage analytics and tracking | Database counts are enough (decided 2026-12-24). |
| OUT-11 | Buying beer, retailer stock and delivery | Supports no objective. |
| OUT-12 | Brewery-managed accounts | Admins maintain the Catalog. |

## 3. Business context

### 3.1 Stakeholders

Attitudes are assumptions; no users have been interviewed.

| Stakeholder | Value they get | Attitude | Main interests | Constraints |
|---|---|---|---|---|
| **Maintainer** (developer and Admin) | A useful app for friends, and a portfolio project | Champion | Complete features, learning, low upkeep | Works alone, with no budget |
| **Friends** (main Users) | Shared ratings and a clear record of group beer | Supporter | Quick rating, easy Shelves, privacy | Will not tolerate a tedious setup |
| **Existing app's users** | Keep their ratings | Neutral | Nothing lost in the move | May not want to switch |
| **Public Users** | A free beer diary | Neutral | Privacy, account deletion | Strangers' data brings GDPR duties |
| **GitHub visitors** | A readable example project | Neutral | Clear docs and code | See only what is in the repository |

### 3.2 Project priorities

| Dimension | Constraint | Driver | Degree of freedom | Meaning |
|---|:---:|:---:|:---:|---|
| Features | | ✓ | | The full inventory gets built. |
| Cost | ✓ | | | Free tiers. Supabase Pro only if needed. |
| Staff | ✓ | | | The maintainer, with AI coding agents. |
| Schedule | | | ✓ | No launch date. It moves first. |
| Quality | | | ✓ | Polish can wait, within the limits below. |

When features, quality and schedule conflict, the date moves first, then polish. 
Features are cut last. Security rules, privacy commitments and data integrity are never traded away.

### 3.3 Deployment

- **Environment:** Supabase in an EU region, the web app on Cloudflare Pages, and a signed Android APK on GitHub Releases ([ADR 0007](../adr/0007-public-instance-auth-privacy-hosting.md)).
- **Before launch:** Admins seed the Catalog.
- **Rollout:** friends first, then open sign-up to everyone.
- **Migration:** beers, breweries, accounts and ratings from the existing app (FE-9).


## References

- [ADRs](../adr/)
- Old problem statement (unapproved draft, used as raw input), not published
- [Supabase pricing](https://supabase.com/pricing)
- [Supabase: going into production](https://supabase.com/docs/guides/deployment/going-into-prod)
- [Splitwise API terms of use](https://dev.splitwise.com/)
- Karl Wiegers and Joy Beatty, [*Software Requirements, Third Edition*](https://www.microsoftpressstore.com/store/software-requirements-9780735679665), source of this document's structure
