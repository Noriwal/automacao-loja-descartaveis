BEGIN;

ALTER TABLE products
  ADD COLUMN IF NOT EXISTS active boolean NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS stock_quantity integer CHECK (stock_quantity >= 0);

CREATE TABLE IF NOT EXISTS loja_handoffs (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_whatsapp_id varchar(255) NOT NULL,
  source_message_id varchar(255) NOT NULL UNIQUE REFERENCES conversations(message_id),
  opened_at timestamptz NOT NULL DEFAULT now(),
  closed_at timestamptz
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_loja_handoffs_pending
  ON loja_handoffs (customer_whatsapp_id) WHERE closed_at IS NULL;

CREATE INDEX IF NOT EXISTS idx_conversations_customer_recent
  ON conversations (customer_whatsapp_id, id DESC);

COMMIT;
