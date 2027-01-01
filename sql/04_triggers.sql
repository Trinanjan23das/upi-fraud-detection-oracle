CREATE OR REPLACE TRIGGER trg_txn_detect
FOR INSERT ON transactions
COMPOUND TRIGGER
  TYPE t_ids IS TABLE OF transactions.txn_id%TYPE;
  g_ids t_ids := t_ids();

  AFTER EACH ROW IS
  BEGIN
    g_ids.EXTEND;
    g_ids(g_ids.LAST) := :NEW.txn_id;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    FOR i IN 1 .. g_ids.COUNT LOOP
      evaluate_txn(g_ids(i));
    END LOOP;
  END AFTER STATEMENT;
END trg_txn_detect;
/

CREATE OR REPLACE TRIGGER trg_block_guard
BEFORE INSERT ON transactions
FOR EACH ROW
DECLARE
  v_status accounts.status%TYPE;
BEGIN
  SELECT status INTO v_status
  FROM   accounts WHERE account_id = :NEW.account_id;
  IF v_status = 'BLOCKED' THEN
    RAISE_APPLICATION_ERROR(-20001,
      'Account is blocked for suspected fraud');
  END IF;
END;
/
