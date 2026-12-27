# 0005: Shelves track beer; money is delegated to Splitwise

- **Status:** Accepted
- **Date:** 2026-12-10
- **Decision owner:** Maintainer
- **Supersedes:** draft decisions DEC-006/007/008/016 on debts, currencies, rounding, and shelf deletion with unsettled debts (decision log), not published

## Context

The drafts gave group shelves an internal debt ledger: cost splits, balances per currency, rounding, and settlement. That is a separate product (shared expenses), and it carries most of the drafts' open problems. [Splitwise](https://dev.splitwise.com/) already solves it and offers an API.

## Decision

- A **shelf** records which beers are on it, who bought them, the price paid, and who drank what. Hoppd keeps **no debts or balances**.
- **Send to Splitwise** is an optional, per-user action. With the user's own OAuth authorization, it creates the matching expense in their Splitwise account through `POST /create_expense`.
- Shelves are fully usable without Splitwise.

## Consequences

- No minor-unit arithmetic, debt persistence, or currency rules inside Hoppd.
- Hoppd must not grow its own expense ledger. The Splitwise terms forbid apps that "replicate existing Splitwise functionality or compete with Splitwise".
- The Splitwise OAuth token exchange needs a server-held client secret, which means an Edge Function.
- Users must consent explicitly before Hoppd processes their Splitwise data.
- Splitwise may change its limits or revoke access at any time. The integration must therefore fail without breaking shelves.
- **Each user links their own Splitwise account.** Hoppd stores that account's Splitwise user id and matches shelf members automatically. Splitwise tokens are kept server-side only.
- When someone involved hasn't linked Splitwise, their share is left out of the expense and shown to the buyer to settle by hand (decided 2026-12-24, [Shelves spec](../requirements/shelves/README.md), R-SHF-45). Hoppd doesn't track whether it is paid.

## Alternatives considered

- Hoppd's own ledger plus a Splitwise sync: duplicates Splitwise and conflicts with its terms.
- Hoppd's own ledger only: brings back every open money problem.
- No money at all: drops a real need of shelf users.

## References

- [Splitwise API docs and terms of use](https://dev.splitwise.com/)
- [Splitwise terms of service](https://www.splitwise.com/terms)
- [Supabase Edge Functions](https://supabase.com/docs/guides/functions)
