SELECT DISTINCT account_id,
  ROUND(AVG(amount)    OVER (PARTITION BY account_id), 2) AS avg_amt_30d,
  ROUND(STDDEV(amount) OVER (PARTITION BY account_id), 2) AS sd_amt_30d,
  COUNT(*)             OVER (PARTITION BY account_id)     AS txn_cnt_30d
FROM   transactions
WHERE  txn_time >= SYSTIMESTAMP - INTERVAL '30' DAY;

INSERT INTO transactions (account_id, merchant_id, amount, channel, city)
  VALUES (1, 1, 9000, 'UPI', 'Kolkata');
COMMIT;
SELECT txn_id, account_id, amount, status FROM transactions ORDER BY txn_id;
SELECT txn_id, risk_score, reason_text FROM fraud_alerts;

INSERT INTO transactions (account_id, counterparty_account_id, amount, channel, city)
  VALUES (1, 3, 300, 'UPI', 'Kolkata');
INSERT INTO transactions (account_id, counterparty_account_id, amount, channel, city)
  VALUES (2, 3, 300, 'UPI', 'Kolkata');
COMMIT;
EXEC score_mule_accounts;
SELECT account_id, mule_score, reasons FROM account_risk;

UPDATE accounts SET status = 'BLOCKED' WHERE account_id = 3;
COMMIT;
INSERT INTO transactions (account_id, merchant_id, amount, channel, city)
  VALUES (3, 1, 50, 'UPI', 'Delhi');
