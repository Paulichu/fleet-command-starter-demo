CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE TYPE cmd_status AS ENUM
  ('pending','claimed','executing','done','failed','canceled','expired');

CREATE TABLE commands (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  unit_id         TEXT NOT NULL,
  type            TEXT NOT NULL,
  payload         JSONB NOT NULL DEFAULT '{}',
  idempotency_key TEXT UNIQUE,
  status          cmd_status NOT NULL DEFAULT 'pending',
  priority        INT NOT NULL DEFAULT 0,
  attempts        INT NOT NULL DEFAULT 0,
  max_attempts    INT NOT NULL DEFAULT 3,
  lease_until     TIMESTAMPTZ,
  claimed_by      TEXT,
  issued_by       TEXT,
  issued_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
  started_at      TIMESTAMPTZ,
  finished_at     TIMESTAMPTZ,
  result          JSONB,
  error           TEXT
);
CREATE INDEX idx_cmd_pick  ON commands (unit_id, status, priority DESC, issued_at);
CREATE INDEX idx_cmd_lease ON commands (status, lease_until);

CREATE TABLE agents (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slot         INT UNIQUE NOT NULL,
  name         TEXT NOT NULL,
  role         TEXT NOT NULL,
  status       TEXT NOT NULL DEFAULT 'offline',
  last_seen    TIMESTAMPTZ,
  latency_ms   INT,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_agents_slot ON agents (slot);

CREATE TABLE agent_messages (
  id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  agent_id  UUID NOT NULL REFERENCES agents(id) ON DELETE CASCADE,
  role      TEXT NOT NULL,
  content   TEXT NOT NULL,
  ts        TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_msg_agent ON agent_messages (agent_id, ts DESC);

CREATE TYPE reward_status AS ENUM
  ('pending','queued','sent','confirmed','failed');

CREATE TABLE referrals (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  ref_code    TEXT UNIQUE NOT NULL,
  referrer_id TEXT NOT NULL,
  referred_id TEXT,
  channel     TEXT,
  status      TEXT NOT NULL DEFAULT 'clicked',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  converted_at TIMESTAMPTZ
);

CREATE TABLE rewards (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  referral_id UUID REFERENCES referrals(id),
  recipient   TEXT NOT NULL,
  amount_nano BIGINT NOT NULL,
  status      reward_status NOT NULL DEFAULT 'pending',
  tx_hash     TEXT,
  error       TEXT,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  sent_at     TIMESTAMPTZ,
  confirmed_at TIMESTAMPTZ
);
CREATE INDEX idx_rewards_status ON rewards (status, created_at);
