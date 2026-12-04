SET statement_timeout = 0;
SET lock_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET client_min_messages = warning;
SET row_security = off;

-- ------------------------------------------------------------------------------
-- Schema Definition
-- ------------------------------------------------------------------------------

DROP TABLE IF EXISTS audit_logs CASCADE;
DROP TABLE IF EXISTS transactions CASCADE;
DROP TABLE IF EXISTS accounts CASCADE;
DROP TABLE IF EXISTS users CASCADE;

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(64) NOT NULL UNIQUE,
    email VARCHAR(128) NOT NULL UNIQUE,
    full_name VARCHAR(128) NOT NULL,
    status VARCHAR(20) DEFAULT 'active' NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE TABLE accounts (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    account_number VARCHAR(34) NOT NULL UNIQUE,
    currency VARCHAR(3) DEFAULT 'GBP' NOT NULL,
    balance NUMERIC(15, 2) DEFAULT 0.00 NOT NULL,
    status VARCHAR(20) DEFAULT 'open' NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE TABLE transactions (
    id SERIAL PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES accounts(id) ON DELETE RESTRICT,
    reference VARCHAR(64) NOT NULL UNIQUE,
    amount NUMERIC(15, 2) NOT NULL,
    transaction_type VARCHAR(20) NOT NULL,
    status VARCHAR(20) DEFAULT 'settled' NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE TABLE audit_logs (
    id SERIAL PRIMARY KEY,
    action VARCHAR(64) NOT NULL,
    details TEXT,
    ip_address INET DEFAULT '10.0.0.1',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP NOT NULL
);

CREATE INDEX idx_transactions_account_id ON transactions(account_id);
CREATE INDEX idx_transactions_created_at ON transactions(created_at);
CREATE INDEX idx_accounts_user_id ON accounts(user_id);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

-- ------------------------------------------------------------------------------
-- Data Population
-- Target counts:
--   users: 1,500
--   accounts: 1,500
--   transactions: 12,450
--   audit_logs: 49,800
-- ------------------------------------------------------------------------------

-- Insert 1,500 Users
INSERT INTO users (id, username, email, full_name, status, created_at)
SELECT 
    i,
    'user_' || i,
    'user_' || i || '@apexsettlement.co.uk',
    'Customer ' || i,
    CASE WHEN i % 25 = 0 THEN 'suspended' ELSE 'active' END,
    TIMESTAMP '2026-01-01 00:00:00+00' + (i * INTERVAL '2 hours')
FROM generate_series(1, 1500) AS i;

-- Reset users sequence to allow subsequent live inserts
SELECT setval('users_id_seq', 1500, true);

-- Insert 1,500 Accounts (1:1 with users)
INSERT INTO accounts (id, user_id, account_number, currency, balance, status, created_at)
SELECT 
    i,
    i,
    'GB' || LPAD((10 + (i % 89))::text, 2, '0') || 'APEX' || LPAD(i::text, 14, '0'),
    'GBP',
    ROUND(((1000 + (i * 37) % 50000) + (i % 100) * 0.01)::numeric, 2),
    'open',
    TIMESTAMP '2026-01-01 01:00:00+00' + (i * INTERVAL '2 hours')
FROM generate_series(1, 1500) AS i;

-- Reset accounts sequence to allow subsequent live inserts
SELECT setval('accounts_id_seq', 1500, true);

-- Insert 12,450 Transactions (referencing valid accounts 1..1500)
INSERT INTO transactions (id, account_id, reference, amount, transaction_type, status, created_at)
SELECT 
    i,
    ((i - 1) % 1500) + 1,
    'TXN-2026-' || LPAD(i::text, 8, '0'),
    ROUND(((10 + (i * 13) % 2500) + (i % 99) * 0.01)::numeric, 2),
    CASE WHEN i % 3 = 0 THEN 'credit' ELSE 'debit' END,
    'settled',
    TIMESTAMP '2026-06-01 08:00:00+00' + (i * INTERVAL '15 minutes')
FROM generate_series(1, 12450) AS i;

-- Reset transactions sequence to allow subsequent live inserts
SELECT setval('transactions_id_seq', 12450, true);

-- Insert 49,800 Audit Logs
INSERT INTO audit_logs (id, action, details, ip_address, created_at)
SELECT 
    i,
    CASE (i % 4)
        WHEN 0 THEN 'AUTH_LOGIN'
        WHEN 1 THEN 'PAYMENT_CLEAR'
        WHEN 2 THEN 'LEDGER_SETTLE'
        ELSE 'SESSION_TOKEN_REFRESH'
    END,
    'System audit log entry sequence=' || i || ' event_code=SEC_' || LPAD((i % 500)::text, 4, '0'),
    ('10.0.' || ((i / 256) % 256) || '.' || (i % 254 + 1))::inet,
    TIMESTAMP '2026-06-01 00:00:00+00' + (i * INTERVAL '3 minutes')
FROM generate_series(1, 49800) AS i;

-- Reset audit_logs sequence so synthetic testing POST requests do not collide
SELECT setval('audit_logs_id_seq', 49800, true);
