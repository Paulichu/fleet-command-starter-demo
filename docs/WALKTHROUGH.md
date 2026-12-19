# Walkthrough (sample data — DEMO_ only)

Everything below uses the demo seed (`npm run seed:demo`). No real
addresses, keys or balances are involved.

## 1. Command queue

You issue a command for an agent; a worker claims it under a 60-second
lease, heartbeats while working, and finishes it. If the worker dies,
the reaper returns the command to `pending` (up to 3 attempts, then
`failed`).

```
POST /commands            { unit_id, type, payload, idempotency_key }
POST /commands/pull       { unit_id, agent_id }   → claimed command or 204
POST /commands/:id/executing   { agent_id }
POST /commands/:id/heartbeat   { agent_id }
POST /commands/:id/finish      { agent_id, status: "done"|"failed", result }
```

All of these need the `x-api-key` header. Only the agent that claimed a
command can finish it — a finish from anyone else returns `409`.

Demo rows seeded: one `executing`, one `pending`, one `done`, one
`failed`, one `canceled` command across `DEMO-agent-03/07/12`.

## 2. Referral ledger

Referrals and rewards live off-chain in Postgres. A reward is created
for a recipient TON address (checksum-validated — invalid addresses are
rejected with `400`), sits in `pending` until it reaches your payout
threshold, then the payout worker atomically reserves it (`queued`),
sends from the hot wallet, and marks it `sent`.

```
POST /referrals              { referrer_id, referred_id }
POST /referrals/:id/reward   { recipient, amount_ton }
GET  /rewards?status=pending
```

Demo rows seeded: five rewards in `confirmed / sent / queued / pending /
failed` states, recipients `DEMO_recipient_A` … `DEMO_recipient_E`.
Self-referral (`referrer_id == referred_id`) is blocked.

## 3. Omega Vault (cold wallet, read-only target)

`GET /vault` shows the configured hot wallet and cold target. In demo
mode both are `DEMO_…` placeholders. The server can only *send to* the
cold address during a sweep — it has no key for it and cannot move
funds out of it. See SETUP_TON.md for setting your own address.

## 4. Matrix

`GET /matrix` returns the 30 agent slots (name, role, status,
last_seen, latency). `GET /matrix/stream` (API key required) pushes
changes over SSE. Workers heartbeat every 5 s; the reaper marks an
agent `offline` after 15 s of silence.
