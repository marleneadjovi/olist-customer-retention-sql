-- ============================================================
-- Project 1 · Who comes back, and who leaves?
-- File:    01_data_checks.sql
-- Purpose: check the Olist data before building the analysis
-- Data:    Olist Brazilian E-commerce dataset (orders, customers)
-- Tool:    SQLite (DB Browser for SQLite)
-- ============================================================


-- Check 1: what does the orders table look like?
SELECT *
FROM orders
LIMIT 10;


-- Check 2: how many orders are there in total?
-- Finding: 99,441 orders.
SELECT COUNT(*) AS nb_orders
FROM orders;


-- Check 3: customer records or real people?
-- Finding: customer_id changes with every order (99,441 values),
-- while customer_unique_id identifies the real person (fewer values).
-- Decision: use customer_unique_id to follow each customer over time.
SELECT COUNT(*)                           AS nb_rows,
       COUNT(DISTINCT customer_id)        AS nb_customer_ids,
       COUNT(DISTINCT customer_unique_id) AS nb_real_customers
FROM customers;


-- Check 4: how many orders per status?
-- Finding: 97% of orders are "delivered".
SELECT order_status,
       COUNT(*) AS nb
FROM orders
GROUP BY order_status
ORDER BY nb DESC;


-- Check 5: how many orders per month?
SELECT STRFTIME('%Y-%m', order_purchase_timestamp) AS month,
       COUNT(*)                                     AS nb
FROM orders
GROUP BY month
ORDER BY month;


-- Check 6: when were the "created" orders placed?
-- Finding: 5 orders stuck for 8 to 11 months, never paid
-- (order_approved_at is empty): most likely abandoned.
-- Decision: excluded from the commandes_propres view.
SELECT order_purchase_timestamp,
       order_status
FROM orders
WHERE order_status = 'created';


-- Check 7: what happens before 2017?
-- Finding: Sep 2016: 4 orders; Oct 2016: 324 orders, only 82% delivered;
-- Nov 2016: none; Dec 2016: 1. This looks like a start-up period.
-- Decision: the analysis starts in January 2017.
SELECT STRFTIME('%Y-%m', order_purchase_timestamp) AS month,
       order_status,
       COUNT(*)                                     AS nb
FROM orders
WHERE order_purchase_timestamp < '2017-01-01'
GROUP BY month, order_status
ORDER BY month;


-- Check 8: what is left after August 2018?
-- Finding: only 20 orders, 19 of them canceled: these months are
-- incomplete at the end of the data.
-- Decision: the analysis ends in August 2018.
SELECT STRFTIME('%Y-%m', order_purchase_timestamp) AS month,
       order_status,
       COUNT(*)                                     AS nb
FROM orders
WHERE order_purchase_timestamp >= '2018-09-01'
GROUP BY month, order_status
ORDER BY month;


-- Check 9: does the JOIN duplicate or lose any orders?
-- Finding: 99,441 rows after the JOIN = 99,441 orders.
-- Each order matches exactly one customer record:
-- nothing lost, nothing duplicated.
SELECT COUNT(*) AS nb_rows_after_join
FROM orders AS o
JOIN customers AS c
    ON o.customer_id = c.customer_id;