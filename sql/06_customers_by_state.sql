-- ============================================================
-- Project 1 · Who comes back, and who leaves?
-- File:    06_customers_by_state.sql
-- Purpose: count customers and repeat customers per Brazilian state
-- Tool:    SQLite (DB Browser for SQLite)
-- ============================================================
--
-- The query shows, for each state with at least 500 customers:
--   * the number of customers (each customer is counted once, in the
--     state of her first order, from the commandes_propres view,
--     see 02_clean_orders_view.sql);
--   * the number of repeat customers (2 orders or more);
--   * the share of repeat customers, in %;
--   * the rank of the state by number of customers.
--
-- Column names (kept in French, like in the previous files):
--   etat = state, clientes = customers, fideles = repeat customers,
--   pct_fideles = % of repeat customers, rang = rank.
--
-- Method: ROW_NUMBER() numbers each customer's orders by date, so that
-- the first order gives her state. States with fewer than 500 customers
-- are left out (HAVING), because a percentage on very few customers
-- is not reliable.
-- ============================================================

WITH
commandes_numerotees AS (
    SELECT
        cliente,
        etat,
        ROW_NUMBER() OVER (PARTITION BY cliente ORDER BY jour, order_id) AS rang_commande
    FROM commandes_propres
),
etat_de_depart AS (
    SELECT cliente, etat
    FROM commandes_numerotees
    WHERE rang_commande = 1
),
nb_par_cliente AS (
    SELECT cliente,
           COUNT(DISTINCT order_id) AS nb_commandes
    FROM commandes_propres
    GROUP BY cliente
),
par_etat AS (
    SELECT
        e.etat,
        COUNT(*) AS clientes,
        SUM(CASE WHEN n.nb_commandes >= 2 THEN 1 ELSE 0 END) AS fideles
    FROM etat_de_depart AS e
    JOIN nb_par_cliente AS n
        ON e.cliente = n.cliente
    GROUP BY e.etat
    HAVING COUNT(*) >= 500
)
SELECT
    etat,
    clientes,
    fideles,
    ROUND(100.0 * fideles / clientes, 2) AS pct_fideles,
    RANK() OVER (ORDER BY clientes DESC) AS rang
FROM par_etat
ORDER BY clientes DESC;
