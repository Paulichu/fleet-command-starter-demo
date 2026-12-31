# Fleet Command Starter — public demo & documentation

Public documentation and demo material for **Fleet Command Starter**, the
backend skeleton behind AI be My's agent fleet: a lease-based command
queue with retries, an off-chain referral ledger, and a safe TON sweep
from a hot wallet to a cold wallet.

**This repository is the public demo/documentation layer.** The full
source code is a commercial product and stays private; it is available
to grant juries and serious buyers on request. Nothing in this repo is a
hosted SaaS, and it does not promise referral income — it is a tool,
not a business plan.

## What the full product does

1. **Command queue** — `pending → claimed → executing → done | failed`
   (plus `canceled` / `expired`), 60 s lease + heartbeat, 3× retry with a
   reaper so a dead worker never blocks the queue, `idempotency_key`
   against duplicate input, priorities, at-least-once claiming with
   `FOR UPDATE SKIP LOCKED`.
2. **Referral ledger (off-chain)** — rewards computed in Postgres, chain
   touched only at payout time. States
   `pending → queued → sent → confirmed | failed`, atomic payout
   reservation (two workers can't double-send), self-referral blocked,
   payout threshold, checksum-validated recipient addresses.
3. **Hot wallet + sweep (TON)** — the server holds the key only for a
   small-buffer hot wallet. The cold wallet stays offline; only its
   public address is configured. Sweep moves the surplus above the
   buffer; a dry-run previews the amount first.
4. **Agent registry + matrix** — 30 slots with role, status, `last_seen`,
   `latency_ms`; 5 s heartbeat, reaper marks agents offline after 15 s;
   `/matrix` snapshot + SSE stream for a UI.
5. **API key auth** — every endpoint except `GET /health` and
   `GET /matrix` requires the `x-api-key` header. The API refuses to
   start outside demo mode without `API_KEY` set.

Stack: Node + TypeScript, Express, Postgres as the source of truth.
Redis is optional — the queue long-polls without it.

## What's in this public repo

- `docs/WALKTHROUGH.md` — the API walkthrough with demo seed data
  (`DEMO_` only; no real addresses, keys or balances).
- `migrations/001_init.sql` — the Postgres schema (commands, agents,
  referrals, rewards).
- `.env.example` — configuration variable names only, no values.

## What is NOT in this repo (honestly)

- The full TypeScript source (`src/`) — commercial, private.
- No admin panel — that part is built by the buyer on `/commands`,
  `/rewards` and `/matrix`.
- No hosted demo with real data. Demo mode uses `DEMO_` placeholders.

## Security rules that matter

- The cold wallet key/seed must **never** be on a server or in `.env`.
  Only its public address.
- The hot wallet holds a small buffer only; in production its mnemonic
  belongs in a KMS/secret manager, not a plain file.
- Set a long random `API_KEY` and put the API behind HTTPS before
  exposing it.

## License

All rights reserved. This public material is for evaluation only.
The full Fleet Command Starter is licensed commercially
(1 project / 1 developer). See [LICENSE](LICENSE).


## Repository scope and evaluation status

This public repository is a documentation/demo layer, not the complete commercial backend. The README describes the intended full-product architecture; it does not mean that the private TypeScript implementation, a hosted production service, live TON payouts, or real referral balances are included here. The walkthrough and seed data are explicitly demo-only. Treat any production deployment, wallet operation, payout, security review, and commercial transfer as separate work requiring independent verification.
