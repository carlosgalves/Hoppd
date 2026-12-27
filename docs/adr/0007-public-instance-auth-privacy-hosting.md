# 0007: Public instance: auth, minimum GDPR, hosting, free tier

- **Status:** Accepted
- **Date:** 2026-12-10
- **Amended:** 2026-12-24 (what account deletion keeps; how existing users move over; the export is a ZIP file; Google links automatically by email; CAPTCHA only on web sign-up); 2026-12-26 (the Android app can download and install an update when the User confirms; reviews have no photos; passwords are reset by email, through Gmail; existing users keep their accounts); 2026-12-27 (email addresses can be verified after signing up)
- **Decision owner:** Maintainer
- **Supersedes:** draft ADR-007 and ADR-008 where they conflict; the draft retention policy and DEC-011 (not published)

## Context

Anyone can sign up to the hosted instance ([0004](0004-free-personal-project-no-stores.md)). That makes Hoppd a public service handling strangers' personal data, run by one person at no cost.

## Decision

**Sign-in.** [Supabase Auth](https://supabase.com/docs/guides/auth) with:
- **Email and password**, with "Confirm email" **turned off**. Supabase then sends no confirmation email and "implicitly confirms the user's email" ([general configuration](https://supabase.com/docs/guides/auth/general-configuration)).
- **Continue with Google**, and **Link Google account** in Settings for existing email users ([manual identity linking](https://supabase.com/docs/guides/auth/auth-identity-linking), beta).
- A [Cloudflare Turnstile](https://www.cloudflare.com/application-services/products/turnstile/) CAPTCHA on email sign-up in the web app only: not in the Android app, on sign-in or in the backoffice. [Supabase's own CAPTCHA setting](https://supabase.com/docs/guides/auth/auth-captcha) can't be limited that way, so Hoppd checks Turnstile itself.
- Continuing with Google also links it automatically to an existing account with the same email address, which is Supabase's default. See the accepted risk below.

**Email delivery** (changed on 2026-12-26). Hoppd sends two emails: one to verify an address and one to reset a password, with [Supabase's email template](https://supabase.com/docs/guides/auth/auth-email-templates).
- **It needs a custom SMTP server.** Supabase's own sender [delivers only to members of the project's Supabase team](https://supabase.com/docs/guides/auth/auth-smtp), on every plan. A custom one works on the free plan.
- **The server is Gmail**, with the address used only for Hoppd and an [app password](https://support.google.com/accounts/answer/185833), kept only in Supabase's settings. It is free and needs no domain.
- "Confirm email" stays off, because it stops people from signing in until they confirm. **Hoppd verifies addresses itself, after signing up** (decided 2026-12-27). An account works in full before that, so a sending limit or a lost email never stops anyone from joining.
- **There is no email notification channel.** Notifications are in-app (always on) plus push.
- Supabase limits how many emails it sends per hour. That also keeps Hoppd within [Gmail's daily limit](https://support.google.com/mail/answer/22839).

**Existing users** (changed on 2026-12-26). People who rated beers in the maintainer's existing app keep their account: their user ID, email address and password are moved, and their ratings with them. They are told beforehand. On first signing in, they choose a username and declare that they are 18 or older. Accounts are moved before sign-up opens, so that nobody else can take their email address. See the [migration spec](../../.scratch/migration/spec.md).

**GDPR: this set and nothing more.**
- A privacy policy page: what is stored, where, why, for how long, and which processors are used (Supabase, Splitwise, any AI provider).
- Account deletion that deletes the user's data, with one exception: their rating scores, vessels and review tags are kept without an author, so beer averages, including those per vessel, stay stable. Review text is deleted ([ratings spec](../requirements/ratings/README.md)).
- A data export the user downloads as one ZIP file: the data as JSON, with their images beside it.
- A self-declared "I'm 18 or older" checkbox at sign-up.
- Explicit consent before a user links Splitwise.
- The Supabase project in an EU [region](https://supabase.com/docs/guides/platform/regions), under Supabase's standard data processing agreement.

There are no formal retention schedules and no audits.

**Hosting.**
- The web build is hosted on Cloudflare Pages.
- A signed Android APK is attached to each GitHub Release. The app checks the latest release and shows "new version available", with what changed below it ([0016](0016-versioning-and-changelog.md)).
- **Android updates.** From that notice, the User can choose to update. The app downloads the APK from the GitHub Release, checks it against the [SHA-256 digest GitHub publishes](https://github.blog/changelog/2025-06-03-releases-now-expose-digests-for-release-assets/), and opens Android's installer, where the User confirms. Nothing is installed without the User. This needs the [`REQUEST_INSTALL_PACKAGES`](https://developer.android.com/reference/android/Manifest.permission#REQUEST_INSTALL_PACKAGES) permission. If it fails, the app links to the release.

**Plan.** The Supabase [free tier](https://supabase.com/pricing). Usage is watched, and the project moves to Pro only if needed.

## Consequences

- Users can postpone an update, so old versions stay in use. The changelog, in the app and on GitHub, tells them what changed.
- The first update from inside the app also asks the User to allow Hoppd to install apps.
- Free-tier caps and inactivity pausing are accepted risks.
- Account deletion and data export have to cover every feature, so each feature spec must say what is deleted and what is exported.

**Accepted risk: pre-account takeover** (decided 2026-12-24). Supabase links a Google sign-in to an existing user with the same email ([identities](https://supabase.com/docs/guides/auth/identities)), and a Hoppd account works before its address is verified. Someone could register another person's address with a password, and share the account once that person continues with Google.

**Accepted risk: CAPTCHA bypass.** The Android app signs up without a CAPTCHA, so a bot that imitates it isn't stopped by the one on the web.

**Accepted risk: re-identification.** With few users, someone may guess whose an unnamed score was, so it may not count as anonymous under [GDPR recital 26](https://eur-lex.europa.eu/eli/reg/2016/679/oj). The kept rows must hold no user ID or other link to the deleted account. A random key, different for each beer, may group one person's ratings of that beer. The privacy policy must say what is kept.

## Alternatives considered

- Verifying the address before the account can be used: it would remove the risk of takeover above, but nobody could sign up while emails can't be sent.
- Deleting scores and tags with the account: rejected, because beer averages would change.
- Resetting passwords by hand: the decision until 2026-12-26. It is work for the maintainer, who can't be sure who is asking.
- An email service such as [Resend](https://resend.com/pricing): free at this size, but needs a domain of Hoppd's own. A better choice if Hoppd gets one, because its emails are less likely to be marked as spam.

- Existing users signing up again, with the maintainer attaching their old ratings: the decision until 2026-12-26. It is more work for everyone, and proving whose an old account is happens by hand.
- Invite-only sign-up: rejected; the instance is open to anyone.
- No CAPTCHA: rejected; a public sign-up form attracts bot accounts.
- Full GDPR programme (retention schedules, audits): too heavy for a hobby project.
- Supabase Pro from day one: costs money with no current need.
- Android updates by hand only: this was the decision until 2026-12-26. Finding and downloading each APK is more work for Users, so more of them stay on old versions.
- Code push with [Shorebird](https://docs.shorebird.dev/code-push/faq/) (checked again on 2026-12-26): installs updates without asking, and [now includes assets](https://docs.shorebird.dev/code-push/assets/) as well as Dart code. Native code and Flutter upgrades still need a new APK, so it would be added to the update from inside the app, not replace it. It is also one more outside service, which can change the app's code and [receives a random ID](https://docs.shorebird.dev/system/what-shorebird-collects/) for each installation. Reconsider if Users often stay on versions with serious bugs.

## References

- [Supabase Auth](https://supabase.com/docs/guides/auth)
- [Supabase Auth CAPTCHA](https://supabase.com/docs/guides/auth/auth-captcha)
- [Cloudflare Turnstile](https://www.cloudflare.com/application-services/products/turnstile/)
- [Supabase custom SMTP and default sender limits](https://supabase.com/docs/guides/auth/auth-smtp) and [email templates](https://supabase.com/docs/guides/auth/auth-email-templates)
- [Google app passwords](https://support.google.com/accounts/answer/185833) and [Gmail sending limits](https://support.google.com/mail/answer/22839)
- [Supabase regions](https://supabase.com/docs/guides/platform/regions)
- [Supabase pricing](https://supabase.com/pricing)
- [Android `REQUEST_INSTALL_PACKAGES` permission](https://developer.android.com/reference/android/Manifest.permission#REQUEST_INSTALL_PACKAGES)
- [GitHub: digests for release assets](https://github.blog/changelog/2025-06-03-releases-now-expose-digests-for-release-assets/)
- [Shorebird code push FAQ](https://docs.shorebird.dev/code-push/faq/)
- [GDPR, Regulation (EU) 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj)
