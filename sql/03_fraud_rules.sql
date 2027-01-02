CREATE OR REPLACE FUNCTION haversine_km(
  lat1 NUMBER, lon1 NUMBER,
  lat2 NUMBER, lon2 NUMBER) RETURN NUMBER IS
  r   CONSTANT NUMBER := 6371;
  rad CONSTANT NUMBER := ACOS(-1) / 180;
  a   NUMBER;
BEGIN
  a := POWER(SIN((lat2 - lat1) * rad / 2), 2)
     + COS(lat1 * rad) * COS(lat2 * rad)
     * POWER(SIN((lon2 - lon1) * rad / 2), 2);
  RETURN 2 * r * ASIN(SQRT(a));
END;
/

CREATE OR REPLACE PROCEDURE evaluate_txn(p_txn_id NUMBER) IS
  v_acc NUMBER; v_amt NUMBER; v_avg NUMBER;
BEGIN
  SELECT account_id, amount INTO v_acc, v_amt
  FROM   transactions WHERE txn_id = p_txn_id;

  SELECT AVG(amount) INTO v_avg
  FROM   transactions
  WHERE  account_id = v_acc AND txn_id <> p_txn_id
  AND    status = 'SUCCESS'
  AND    txn_time >= SYSTIMESTAMP - INTERVAL '30' DAY;

  IF v_avg IS NOT NULL AND v_amt > 5 * v_avg THEN
    INSERT INTO fraud_alerts (txn_id, risk_score, reason_text)
    VALUES (p_txn_id, 70, 'Amount is ' || ROUND(v_amt / v_avg, 1)
                          || 'x this account''s 30-day average');
    UPDATE transactions SET status = 'FLAGGED' WHERE txn_id = p_txn_id;
  END IF;
END;
/
