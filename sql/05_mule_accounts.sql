CREATE OR REPLACE PROCEDURE score_mule_accounts IS
BEGIN
  MERGE INTO account_risk r
  USING (SELECT counterparty_account_id AS acc,
                COUNT(DISTINCT account_id) AS senders
         FROM   transactions
         WHERE  counterparty_account_id IS NOT NULL
         AND    txn_time >= SYSTIMESTAMP - INTERVAL '7' DAY
         GROUP  BY counterparty_account_id
         HAVING COUNT(DISTINCT account_id) >= 2) s
  ON (r.account_id = s.acc)
  WHEN MATCHED THEN UPDATE SET
    mule_score = s.senders * 25,
    reasons    = s.senders || ' distinct senders in 7 days',
    scored_at  = SYSTIMESTAMP
  WHEN NOT MATCHED THEN INSERT (account_id, mule_score, reasons, scored_at)
    VALUES (s.acc, s.senders * 25,
            s.senders || ' distinct senders in 7 days', SYSTIMESTAMP);
  COMMIT;
END;
/

BEGIN
  DBMS_SCHEDULER.CREATE_JOB(
    job_name        => 'JOB_MULE_SCORING',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'SCORE_MULE_ACCOUNTS',
    repeat_interval => 'FREQ=DAILY;BYHOUR=1',
    enabled         => TRUE);
END;
/
