-- ============================================================
-- Project 1 · Who comes back, and who leaves?
-- File:    02_clean_orders_view.sql
-- Purpose: build one clean table of real purchases for the analysis
-- Tool:    SQLite (DB Browser for SQLite)
-- ============================================================
--
-- The view commandes_propres ("clean orders") keeps:
--   * only paid orders: canceled, unavailable and never-paid
--     "created" orders are removed (see 01_data_checks.sql, checks 4 and 6);
--   * only complete months, January 2017 to August 2018
--     (see checks 7 and 8);
--   * the real customer (customer_unique_id) next to each order.
--
-- Column names (kept in French because the next files use them):
--   cliente = customer, etat = state, jour = day, mois = month.
--
-- Dates use order_purchase_timestamp (the moment the customer clicked
-- "buy"), because it reflects when the customer decided to buy.
-- ============================================================

DROP VIEW IF EXISTS commandes_propres;

CREATE VIEW commandes_propres AS
SELECT
    o.order_id,
    c.customer_unique_id                          AS cliente,
    c.customer_state                              AS etat,
    DATE(o.order_purchase_timestamp)              AS jour,
    STRFTIME('%Y-%m', o.order_purchase_timestamp) AS mois
FROM orders AS o
JOIN customers AS c
    ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable', 'created')
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01';
  
-- Check: what is inside the clean view?
-- Finding: 97,905 orders from 94,703 customers,
-- from 2017-01 to 2018-08, as expected.
SELECT COUNT(*)                AS nb_orders,
       COUNT(DISTINCT cliente) AS nb_customers,
       MIN(mois)               AS first_month,
       MAX(mois)               AS last_month
FROM commandes_propres;