INSERT INTO customers (full_name, city) VALUES ('Amit Sen', 'Kolkata');
INSERT INTO customers (full_name, city) VALUES ('Riya Roy', 'Kolkata');
INSERT INTO customers (full_name, city) VALUES ('Mule Holder', 'Delhi');
INSERT INTO accounts (customer_id, balance) VALUES (1, 50000);
INSERT INTO accounts (customer_id, balance) VALUES (2, 30000);
INSERT INTO accounts (customer_id, balance) VALUES (3, 100);
INSERT INTO merchants (merchant_name, category, city) VALUES ('Big Bazaar', 'Grocery', 'Kolkata');
INSERT INTO transactions (account_id, merchant_id, amount, txn_time, channel, city)
  VALUES (1, 1, 500, SYSTIMESTAMP - INTERVAL '5' DAY, 'UPI', 'Kolkata');
INSERT INTO transactions (account_id, merchant_id, amount, txn_time, channel, city)
  VALUES (1, 1, 650, SYSTIMESTAMP - INTERVAL '3' DAY, 'UPI', 'Kolkata');
INSERT INTO transactions (account_id, merchant_id, amount, txn_time, channel, city)
  VALUES (1, 1, 400, SYSTIMESTAMP - INTERVAL '1' DAY, 'UPI', 'Kolkata');
COMMIT;
