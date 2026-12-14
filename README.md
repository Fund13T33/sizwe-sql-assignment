# Sizwe Coffee SQL Assignment

## Project overview
Sizwe Coffee is a coffee roastery and wholesale supplier in Johannesburg. I used SQL to answer eight business questions about channel performance, product profit, collections, top customers, trade promotions, sales rep targets, monthly revenue and gross margin.

## Dataset
I used seven tables: customers, products, sales_orders, sales_lines, ar_ledger, reps and trade_promotions. They are joined using customer_id, order_id, sku and rep_id. The data covers July 2023 to June 2025.

## Skills demonstrated
- Joins and GROUP BY (Tasks 1 to 6 and 8)
- CASE expressions (Tasks 1, 3 and 8)
- LEFT JOIN (Tasks 4 and 6)
- Subqueries (Task 5)
- CTEs (Tasks 6, 7 and 8)
- Window functions (Tasks 7 and 8)

## How to run
I used DuckDB. Put the CSV files in a folder called `data`, load the tables with the code below, then run `.read queries.sql`.

```sql
CREATE OR REPLACE TABLE customers        AS SELECT * FROM read_csv_auto('data/sizwe_customers.csv');
CREATE OR REPLACE TABLE products         AS SELECT * FROM read_csv_auto('data/sizwe_products.csv');
CREATE OR REPLACE TABLE reps             AS SELECT * FROM read_csv_auto('data/sizwe_reps.csv');
CREATE OR REPLACE TABLE sales_orders     AS SELECT * FROM read_csv_auto('data/sizwe_sales_orders.csv');
CREATE OR REPLACE TABLE sales_lines      AS SELECT * FROM read_csv_auto('data/sizwe_sales_lines.csv');
CREATE OR REPLACE TABLE ar_ledger        AS SELECT * FROM read_csv_auto('data/sizwe_ar_ledger.csv');
CREATE OR REPLACE TABLE trade_promotions AS SELECT * FROM read_csv_auto('data/sizwe_trade_promotions.csv');
```

## Key insights
- Revenue grew by 8.8% to R480.0m.
- Gross margin fell from 34.7% to 33.0% because more Bulk Commercial coffee was sold.
- Wholesale customers are taking longer to pay (56.9 days up to 84.1) and have R87.8m outstanding.
- Halvane Retail Group is the biggest customer, with 8% of FY2025 revenue.
- Most sales reps are above target (16 of 18).
- December is the quietest month.
