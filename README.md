# UPI Fraud Detection Database

An Oracle SQL and PL/SQL database that checks UPI-style payments for fraud as soon as they are inserted. Each alert gives a risk score and a reason in plain English.

> This is a student project for a DBMS lab. It uses a small set of made-up data and is not connected to UPI or any bank.

## What it does
- **Flags unusual payments.** A payment more than 5 times the account's own 30-day average is marked `FLAGGED` and gets an alert.
- **Stops blocked accounts.** A payment from a blocked account is rejected with `ORA-20001`.
- **Finds possible mule accounts.** An account that receives money from 2 or more senders in 7 days gets a mule score. A job can run this every night.

The rules run inside the database, so every application that adds a payment goes through the same checks.

## Tables
```mermaid
erDiagram
    CUSTOMERS ||--o{ ACCOUNTS : owns
    ACCOUNTS ||--o{ TRANSACTIONS : pays
    MERCHANTS |o--o{ TRANSACTIONS : receives
    TRANSACTIONS ||--o{ FRAUD_ALERTS : raises
    ACCOUNTS ||--o| ACCOUNT_RISK : "is scored in"
```
A payment can also go to another account instead of a merchant.

## Scripts
| File | What it does |
|---|---|
| [`00_reset.sql`](sql/00_reset.sql) | Deletes the project's tables for a fresh start |
| [`01_tables.sql`](sql/01_tables.sql) | Creates the 6 tables and their rules |
| [`02_sample_data.sql`](sql/02_sample_data.sql) | Adds sample customers, accounts and payments |
| [`03_fraud_rules.sql`](sql/03_fraud_rules.sql) | Amount check and GPS distance function |
| [`04_triggers.sql`](sql/04_triggers.sql) | Runs the checks on every new payment |
| [`05_mule_accounts.sql`](sql/05_mule_accounts.sql) | Mule scoring and the nightly job |
| [`06_demo.sql`](sql/06_demo.sql) | Shows all the checks working |

## How to run
1. Open [Oracle FreeSQL](https://freesql.com) or your own Oracle database.
2. Paste each script from `00` to `06` in order, and click **Run Script** each time.
3. Check the **Script Output** tab.

Creating the nightly job in `05` may fail on FreeSQL, or if the job already exists. You can ignore that error, because the demo runs the same procedure by hand.

## Demo results
| Test | Result |
|---|---|
| Account 1's normal payments | Average 516.67, standard deviation 125.83 |
| Account 1 pays 9,000 | `FLAGGED`, risk score 70, "Amount is 17.4x this account's 30-day average" |
| Two accounts each send 300 to account 3 | Account 3 gets a mule score of 50 |
| Account 3 is blocked and tries to pay | Rejected with `ORA-20001` |

## Report and slides
- [Project report (PDF)](report/UPI_Fraud_Detection_Report.pdf)
- [Slides (PowerPoint)](slides/UPI_Fraud_Detection_Slides.pptx)

## Limitations
- The rules are fixed. This version has no machine learning model.
- The demo data is very small, so it does not measure accuracy.
- A flagged payment still counts in the account's average, so it can hide the next large payment.
- A new account has no history, so its first payment cannot be checked.
- The GPS distance function is ready, but no rule uses it yet.

## Credits
A group project by a team of three B.Tech IT students at IEM Kolkata, published by Trinanjan Das. AI assistants were used for coding help.
