# 0006: Admin is a separate role; backoffice runs on localhost only

- **Status:** Accepted
- **Date:** 2026-12-10
- **Amended:** 2026-12-24 (an admin account no longer doubles as a user account); 2026-12-26 (no MFA confirmed, with a long random password)
- **Decision owner:** Maintainer
- **Supersedes:** draft ADR-009 (not published)

## Context

The drafts gave admins a separate identity and a deployed, MFA-protected web backoffice. For a friends-scale personal project, that is more machinery than needed.

## Decision

- **Admin** is a role of its own, alongside signed-in user and guest. An admin account can use only the backoffice, never the standard app.
- There is one admin. If more are needed, their credentials are added directly in Supabase Auth; Hoppd has no screen for appointing admins.
- The **backoffice** is a separate Flutter web app in the same repository. It is never deployed: it runs only on `localhost`.
- Admins sign in to the backoffice with a Supabase Auth account made for that purpose. The admin role lives in that account's `app_metadata` in the Supabase Auth table, which users cannot edit. Database security rules and Edge Functions check that role. **The service-role key is never used by the backoffice.**
- **No MFA.** The hosted server accepts the Admin's password from anywhere, not only from `localhost`. The password is therefore long, random and used nowhere else ([security](../architecture/security.md#the-admin-account)). Confirmed on 2026-12-26.

## Consequences

- Every moderation action records which admin performed it.

- The standard app must refuse admin accounts, and the backoffice must refuse everyone else. Database rules enforce both.
- Someone who is an admin and also wants to rate beer needs two accounts, with different email addresses.
- The backoffice is a separate build target and is never bundled into the user app.
- Running only on localhost keeps the screens private, but the backoffice still talks to the hosted Supabase project. Anyone with the Admin's password could call the same functions.

## Alternatives considered

- Admin as an extra role on a normal user account: the original decision here, replaced on 2026-12-24 to keep the two roles apart.
- A deployed backoffice with MFA: hosting and security work with no benefit at this scale.
- Supabase Studio as the backoffice: no moderation workflow, and no validation of catalog rules.

## References

- [Supabase: managing user data and app_metadata](https://supabase.com/docs/guides/auth/managing-user-data)
- [Supabase API keys](https://supabase.com/docs/guides/api/api-keys)
