# Test Supabase automatic identity linking with "Confirm email" off

Status: ready-for-human
Type: prototype

## Question

With "Confirm email" turned off, does a Google sign-in automatically link to an existing email/password user who has the same address? If so, can we stop it?

## Why it matters

Someone could register a victim's email address, with no proof of owning it, and later share the victim's account once the victim signs in with Google. [ADR 0007](../../../docs/adr/0007-public-instance-auth-privacy-hosting.md) wants linking to happen only through the deliberate "Link Google account" action.

## Known so far

- "When a new user signs in with OAuth, Auth looks for an existing user with the same email address. If it finds one, it links the new identity to that user." ([identities](https://supabase.com/docs/guides/auth/identities))
- "…it removes any other unconfirmed identities linked to that user." (same page)
- The docs give no setting to turn off automatic linking, and don't say how disabled "Confirm email" affects it.

## Steps

1. Set up a test Supabase project: Confirm email off, Google provider on, manual linking on.
2. Sign up with email and password using address X.
3. Sign in with Google as X.
4. Check whether a second user was created or the identity was linked, and whether the email identity survives.

## Mitigations if linking happens
- An [Auth hook](https://supabase.com/docs/guides/auth/auth-hooks) or a database trigger that rejects it.
- Turning "Confirm email" on, which requires custom SMTP.
- Accepting the risk, since email addresses are not shown publicly.

## Comments

**2026-12-24:** The maintainer wants automatic linking, so there is nothing to stop and the mitigations no longer apply. [ADR 0007](../../../docs/adr/0007-public-instance-auth-privacy-hosting.md) now accepts the risk. The [Supabase Auth source](https://github.com/supabase/auth/blob/master/internal/models/linking.go) links a Google sign-in to an existing user with the same email address.

Still worth running, to confirm that:
- the password keeps working after the link (R-ACC-14 in the [accounts spec](../../../docs/requirements/accounts/README.md))
- an account that already has a different Google account linked behaves sensibly
