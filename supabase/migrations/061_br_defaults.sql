-- ============================================================
-- 061_br_defaults (wacrm-br)
--
-- Padrões brasileiros para contas novas: moeda Real (BRL).
--
-- Contas existentes mantêm a moeda que já têm. Para trocar uma conta
-- antiga para BRL, use Configurações no app ou rode manualmente:
--   UPDATE accounts SET default_currency = 'BRL' WHERE id = '<uuid>';
-- Idempotente: pode rodar mais de uma vez.
-- ============================================================

ALTER TABLE accounts
  ALTER COLUMN default_currency SET DEFAULT 'BRL';

ALTER TABLE deals
  ALTER COLUMN currency SET DEFAULT 'BRL';
