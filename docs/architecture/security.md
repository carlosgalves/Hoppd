# Security

Status: Draft (2026-12-26). Nothing here is built yet.

What Hoppd protects, how, and which risks are accepted.

**Hoppd is a small personal project for 10 to 20 people.** It gets the basic protections that cost little, and no formal security process or deadlines (decided 2026-12-26). It does keep email addresses, passwords (hashed) and private profiles, so the basics still matter.

Who may read and change each thing is in [backend](backend.md#tables). This document doesn't repeat it.

## What matters most

| To protect | From | Mainly by |
|---|---|---|
| Private profiles, ratings, Shelves and collections | Another User, or anyone calling the API directly | Row Level Security, and database tests for each kind of caller |
| Accounts | Guessed or stolen passwords | Supabase Auth, limits on attempts, Google sign-in |
| The Catalog and account removal | Someone who gets into the Admin account | A long random password used nowhere else |
| Splitwise access | Anyone, including the apps | Kept in Vault, used only by Edge Functions |
| Everything | Someone who gets into the maintainer's accounts, or changes the code | Two-factor sign-in, pull requests, and approval of releases |

**Hoppd's code and publishable key are public**, so neither protects anything. Whatever the app checks, the server checks again.

## Layers

1. **The app** guides people and hides what they can't do. It is never trusted.
2. **Supabase Auth** says who is calling, with a signed token.
3. **Grants and Row Level Security** decide which rows and columns they get.
4. **Database functions** check the caller and the rules, and save all or nothing.
5. **Edge Functions** hold the secrets and are the only way to outside services.

## Rules

### Signing in
- **Passwords** have 8 to 64 characters of any kind, and can be pasted or filled in by a password manager (R-ACC-08).
- **Attempts are limited by address, not by account**, so nobody can lock someone else out. Supabase allows [150 sign-in requests in 5 minutes](https://supabase.com/docs/guides/auth/rate-limits) from one address by default, including session renewals. Hoppd allows 60, which leaves room for a group on one network.
- **A forgotten password** is reset with a link by email, which works once and for an hour (R-ACC-24, R-ACC-25). The page never says whether an address has an account.
- **Sign-in methods that Hoppd doesn't use are off:** anonymous, phone and Web3. Magic links have no switch: calling Supabase Auth directly can still send one (see below).
- **Addresses to return to after Google sign-in** are listed exactly, without wildcards.

### The Admin account
- The Backoffice runs only on `localhost`, but **the server accepts the Admin's password from anywhere**. Running locally hides the screens, not the account.
- Its password is therefore made by a password manager, with at least 20 random characters, and is used nowhere else. There is no second factor ([ADR 0006](../adr/0006-admin-role-and-localhost-backoffice.md)).
- Its email address isn't the public contact address. Whoever can read its inbox can reset its password, so that inbox has two-factor sign-in.

### The API
- **GraphQL is off.** Hoppd doesn't use it, and it would be a second way in to protect.
- **SQL is never put together from text that someone typed**, in database functions included.
- **Edge Functions check the shape and size of every request** before using it, and refuse fields they don't know.
- **Edge Functions call only fixed addresses.** None opens an address that a User typed.

### What Users enter
- It is always shown as plain text (NFR-05).
- **A link must start with `https://` or `http://`**, checked by the app and the database. This covers a brewery's website, which any User can submit. Before opening, the app checks it again.
- **Buckets accept only `image/webp`**, up to 500 KB. An SVG, which can hold a script, is refused.

### The web app
- Cloudflare Pages sends these headers, from a `_headers` file:
  - `Strict-Transport-Security`, for a year: only HTTPS
  - `Content-Security-Policy`: code only from Hoppd and Turnstile, connections only to the services it uses, and no other site may show Hoppd inside its own page
  - `X-Content-Type-Options` and `Referrer-Policy`: files are only what they say they are, and other sites don't see Hoppd's addresses
- Flutter's own files come from Hoppd's address, not from Google's (`--no-web-resources-cdn`), and the build uses `--csp`.
- The session is in the browser's storage, not in a cookie. Another site therefore can't act as the User, but a script running inside Hoppd could read it. The policy above exists to stop that script.

### The Android app
- **The database and session aren't encrypted by Hoppd.** Android keeps them where other apps can't read them, and [encrypts the storage](https://source.android.com/docs/security/features/encryption/file-based) of every phone that came with Android 10 or later. They are left out of backups ([ADR 0009](../adr/0009-offline-first-and-realtime.md)).
- **Only HTTPS**, and no pinned certificates: when a certificate changed, the app would stop working until updated.
- **Links open in Hoppd only from its own address**, verified by Android. What a link asks for is checked like any other input.
- **Updates:** the digest from GitHub shows that the download is complete. What protects against a false update is [Android's signature check](https://source.android.com/docs/security/features/apksigning), which refuses an app signed with another key. That makes the signing key the most valuable secret of all.

### The maintainer's accounts
GitHub, Supabase, Cloudflare, Google and Sentry each have their own password and two-factor sign-in. Whoever gets into one of these can go around everything above.

### Vulnerable packages
CI finds them ([CI/CD](../operations/ci-cd.md#checks)), and a release can't go out with a serious one that has a fix (NFR-04). There is no deadline for fixing them.

### If something goes wrong
Turn off what is affected, replace any secret that may be known, and fix it with a test. If people's data was exposed, tell them. European law may also require [telling the authority](https://gdpr-info.eu/art-33-gdpr/).

## Accepted risks

| Risk | Why it is accepted | Decided |
|---|---|---|
| Very common passwords, such as "password1", can be chosen | Checking them needs Supabase Pro or a list of Hoppd's own | 2026-12-26 |
| There is no deadline for fixing vulnerable packages | Personal project, no commitments | 2026-12-26 |
| Someone who mistyped their email address when signing up can't reset the password, and the owner of that address could | An account works before its address is verified | 2026-12-26 |
| The Admin account has no second factor | One Admin, with a long random password | 2026-12-26 |
| Someone can register another person's email address, and share the account if that person later continues with Google | An account works before its address is verified ([ADR 0007](../adr/0007-public-instance-auth-privacy-hosting.md)) | 2026-12-24 |
| A bot imitating the Android app avoids the CAPTCHA | As above | 2026-12-24 |
| Signing up shows that an email address is already used | [Accounts spec](../requirements/accounts/README.md#accepted-limits) | 2026-12-24 |
| Sessions don't expire by themselves | Needs Supabase Pro | 2026-12-24 |
| After signing out elsewhere, a copied token works for up to an hour (R-ACC-28) | The token is checked without asking the database. A deleted account loses access at once, because it has no profile. | 2026-12-24 |
| Someone removed from a Shelf can go on hearing that something changed, but not what | [Backend](backend.md#realtime) | 2026-12-26 |

## OWASP check

On 2026-12-26 the design was compared with two [OWASP](https://owasp.org/) lists ([ADR 0023](../adr/0023-code-analysis.md)): [ASVS](https://owasp.org/www-project-application-security-verification-standard/) 5.0.0 level 1 for the web app and server, and [MASVS](https://mas.owasp.org/MASVS/) 2.1.0 for Android. What applies is met by the design or done by Supabase and Cloudflare, except for these, all accepted:

| Requirement | What is missing |
|---|---|
| ASVS 6.2.4 | Very common passwords aren't refused |
| ASVS 7.4.1 | A copied session can work for up to an hour after signing out elsewhere |
| ASVS 15.1.1, 15.2.1 | No deadline for fixing vulnerable packages |
| MASVS-NETWORK-2 | The Android app doesn't pin certificates |

It is a starting point, not a certificate: nothing is built yet.

## To check while building

- **Changing the email address by calling Supabase Auth directly.** R-ACC-03 forbids it, but Supabase has a function for it. If no setting blocks it, a trigger on `auth.users` has to. Check the same for unlinking Google (R-ACC-16).
- **The maximum of 64 characters** (R-ACC-08) has no setting. Supabase Auth accepts up to 72 bytes, so `sign_up` checks it when signing up. Someone who changes their password by calling Auth directly can choose 65 to 72, which harms nobody. The minimum and the current password are checked by Auth itself.
- **Magic links:** `/otp` creates an account for an unknown address. The hook that refuses accounts not made by `sign_up` ([backend](backend.md#sign_up)) must refuse these too. For an existing account, the link goes only to its own inbox, like a password reset.
- That a policy this strict works with Flutter, Turnstile and sign-in with Google. Flutter may still fetch fonts for emoji and rare letters from Google.
- That the bucket checks what a file really is, and not only what the upload says. If it doesn't, a false image only fails to open.
- That programs which open links in emails to scan them [don't use up the reset link](https://supabase.com/docs/guides/auth/auth-email-templates). If they do, the link opens a page with a button.
- Whether 60 sign-ins and renewals in 5 minutes is enough for people on one network.

## References

- OWASP: [ASVS](https://owasp.org/www-project-application-security-verification-standard/) ([5.0.0 list](https://github.com/OWASP/ASVS/tree/master/5.0)) and [MASVS](https://mas.owasp.org/MASVS/)
- Supabase: [Auth rate limits](https://supabase.com/docs/guides/auth/rate-limits), [sessions](https://supabase.com/docs/guides/auth/sessions), [password security](https://supabase.com/docs/guides/auth/password-security), [redirect URLs](https://supabase.com/docs/guides/auth/redirect-urls), [securing the API](https://supabase.com/docs/guides/api/securing-your-api) and [creating buckets](https://supabase.com/docs/guides/storage/buckets/creating-buckets)
- [Cloudflare Pages: headers](https://developers.cloudflare.com/pages/configuration/headers/) and [MDN: Content Security Policy](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CSP)
- Android: [app links](https://developer.android.com/training/app-links/about), [network security](https://developer.android.com/privacy-and-security/security-config), [app signing](https://source.android.com/docs/security/features/apksigning) and [file-based encryption](https://source.android.com/docs/security/features/encryption/file-based)
- [GDPR, article 33](https://gdpr-info.eu/art-33-gdpr/)
- [Non-functional requirements](../requirements/non-functional.md): NFR-01 to NFR-09
