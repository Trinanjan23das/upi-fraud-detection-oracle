CREATE TABLE customers (
  customer_id NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  full_name   VARCHAR2(60) NOT NULL,
  city        VARCHAR2(50),
  kyc_status  VARCHAR2(10) DEFAULT 'VERIFIED');

CREATE TABLE accounts (
  account_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  customer_id  NUMBER NOT NULL REFERENCES customers(customer_id),
  account_type VARCHAR2(10) DEFAULT 'SAVINGS',
  balance      NUMBER(12,2) DEFAULT 0 CHECK (balance >= 0),
  status       VARCHAR2(10) DEFAULT 'ACTIVE'
               CHECK (status IN ('ACTIVE','BLOCKED')));

CREATE TABLE merchants (
  merchant_id   NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  merchant_name VARCHAR2(60) NOT NULL,
  category      VARCHAR2(30),
  city          VARCHAR2(50),
  risk_level    VARCHAR2(10) DEFAULT 'LOW');

CREATE TABLE transactions (
  txn_id        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  account_id    NUMBER NOT NULL REFERENCES accounts(account_id),
  merchant_id   NUMBER REFERENCES merchants(merchant_id),
  counterparty_account_id NUMBER REFERENCES accounts(account_id),
  amount        NUMBER(12,2) NOT NULL CHECK (amount > 0),
  txn_time      TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  channel       VARCHAR2(12) NOT NULL
                CHECK (channel IN ('UPI','CARD','NETBANKING','ATM')),
  city          VARCHAR2(50) NOT NULL,
  device_id     VARCHAR2(40),
  status        VARCHAR2(10) DEFAULT 'SUCCESS' NOT NULL
                CHECK (status IN ('SUCCESS','FLAGGED','BLOCKED')),
  CONSTRAINT chk_txn_target CHECK (
    (merchant_id IS NOT NULL AND counterparty_account_id IS NULL) OR
    (merchant_id IS NULL AND counterparty_account_id IS NOT NULL)),
  CONSTRAINT chk_txn_not_self CHECK (
    counterparty_account_id IS NULL
    OR counterparty_account_id <> account_id));

CREATE TABLE fraud_alerts (
  alert_id    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  txn_id      NUMBER NOT NULL REFERENCES transactions(txn_id),
  risk_score  NUMBER(5,2),
  reason_text VARCHAR2(400),
  created_at  TIMESTAMP DEFAULT SYSTIMESTAMP);

CREATE TABLE account_risk (
  account_id NUMBER PRIMARY KEY REFERENCES accounts(account_id),
  mule_score NUMBER(5,2),
  reasons    VARCHAR2(400),
  scored_at  TIMESTAMP);
