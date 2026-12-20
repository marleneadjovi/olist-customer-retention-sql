-- ============================================================
-- Project 1 · Who comes back, and who leaves?
-- File:    05_monthly_active_customers.sql
-- Purpose: count active customers per month, with a 3-month rolling average
-- Tool:    SQLite (DB Browser for SQLite)
-- ============================================================
--
-- The query shows, for each month from January 2017 to August 2018:
--   * the number of active customers (distinct customers who placed
--     at least one order that month, from the commandes_propres view,
--     see 02_clean_orders_view.sql);
--   * the 3-month rolling average (this month and the 2 months before).
--
-- Column names (kept in French, like in the previous files):
--   mois = month, clientes_actives = active customers,
--   moyenne_3_mois = 3-month rolling average.
--
-- Method: a recursive calendar lists every month, so that a month with
-- no orders still appears with 0 (LEFT JOIN + COALESCE). The rolling
-- average uses AVG with a window frame (ROWS BETWEEN 2 PRECEDING AND
-- CURRENT ROW) and is rounded to a whole number of customers.
-- ============================================================

WITH RECURSIVE
calendrier(premier_jour) AS (
    SELECT '2017-01-01'
    UNION ALL
    SELECT DATE(premier_jour, '+1 month')
    FROM calendrier
    WHERE premier_jour < '2018-08-01'
),
actives AS (
    SELECT mois,
           COUNT(DISTINCT cliente) AS clientes_actives
    FROM commandes_propres
    GROUP BY mois
)
SELECT
    STRFTIME('%Y-%m', cal.premier_jour) AS mois,
    COALESCE(a.clientes_actives, 0)     AS clientes_actives,
    ROUND(AVG(COALESCE(a.clientes_actives, 0)) OVER (
        ORDER BY cal.premier_jour
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 0)                               AS moyenne_3_mois
FROM calendrier AS cal
LEFT JOIN actives AS a
    ON STRFTIME('%Y-%m', cal.premier_jour) = a.mois
ORDER BY mois;
