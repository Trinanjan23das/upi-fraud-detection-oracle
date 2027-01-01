BEGIN
  FOR t IN (SELECT table_name FROM user_tables
            WHERE table_name IN ('FRAUD_ALERTS','ACCOUNT_RISK','TRANSACTIONS',
                                 'MERCHANTS','ACCOUNTS','CUSTOMERS')) LOOP
    EXECUTE IMMEDIATE 'DROP TABLE ' || t.table_name || ' CASCADE CONSTRAINTS PURGE';
  END LOOP;
END;
/
