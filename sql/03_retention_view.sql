-- ============================================================
-- Project 1 · Who comes back, and who leaves?
-- File:    03_retention_view.sql
-- Purpose: build the cohort retention table for the analysis
-- Tool:    SQLite (DB Browser for SQLite)
-- ============================================================
--
-- The view retention ("cohort retention") shows:
--   * for each cohort (the month of a customer's first real purchase,
--     taken from the commandes_propres view, see 02_clean_orders_view.sql);
--   * and for each month after it (month 0, 1, 2, ...),
--     how many customers bought, and what share of the cohort that is.
--
-- Column names (kept in French, like in the clean view):
--   cohorte = cohort, mois_numero = month number,
--   clientes = customers, taille = cohort size, pct = percentage.
--
-- Month numbers use (year * 12 + month) of the purchase minus
-- (year * 12 + month) of the cohort, so that December 2017 to
-- January 2018 counts as 1 month.
-- ============================================================

DROP VIEW IF EXISTS retention;

CREATE VIEW retention AS
WITH
commandes_avec_cohorte AS (
    SELECT
        cliente,
        mois,
        MIN(mois) OVER (PARTITION BY cliente) AS cohorte
    FROM commandes_propres
),
avec_numero AS (
    SELECT
        cliente,
        cohorte,
        (CAST(SUBSTR(mois, 1, 4) AS INTEGER) * 12 + CAST(SUBSTR(mois, 6, 2) AS INTEGER))
      - (CAST(SUBSTR(cohorte, 1, 4) AS INTEGER) * 12 + CAST(SUBSTR(cohorte, 6, 2) AS INTEGER))
            AS mois_numero
    FROM commandes_avec_cohorte
),
comptage AS (
    SELECT
        cohorte,
        mois_numero,
        COUNT(DISTINCT cliente) AS clientes
    FROM avec_numero
    GROUP BY cohorte, mois_numero
)
SELECT
    cohorte,
    mois_numero,
    clientes,
    FIRST_VALUE(clientes) OVER (PARTITION BY cohorte ORDER BY mois_numero) AS taille,
    ROUND(100.0 * clientes
          / FIRST_VALUE(clientes) OVER (PARTITION BY cohorte ORDER BY mois_numero), 2) AS pct
FROM comptage;

