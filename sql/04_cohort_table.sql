-- ============================================================
-- Project 1 · Who comes back, and who leaves?
-- File:    04_cohort_table.sql
-- Purpose: turn the retention view into the classic cohort table
-- Tool:    SQLite (DB Browser for SQLite)
-- ============================================================
--
-- The query shows:
--   * one row per cohort (the month of a customer's first real purchase,
--     taken from the retention view, see 03_retention_view.sql);
--   * the cohort size (taille);
--   * the share of the cohort that bought again 1 to 6 months later
--     (m1 to m6, in %).
--
-- Column names (kept in French, like in the previous files):
--   cohorte = cohort, taille = cohort size,
--   m1 ... m6 = % of the cohort buying in month 1 ... month 6.
--
-- Method: the retention view has one row per (cohort, month number).
-- MAX(CASE WHEN ...) pivots these rows into columns, one per month.
-- An empty cell (NULL) means that no customer of the cohort bought
-- in that month, or that the month is after the end of the data
-- (recent cohorts).
-- ============================================================

SELECT
    cohorte,
    taille,
    MAX(CASE WHEN mois_numero = 1 THEN pct END) AS m1,
    MAX(CASE WHEN mois_numero = 2 THEN pct END) AS m2,
    MAX(CASE WHEN mois_numero = 3 THEN pct END) AS m3,
    MAX(CASE WHEN mois_numero = 4 THEN pct END) AS m4,
    MAX(CASE WHEN mois_numero = 5 THEN pct END) AS m5,
    MAX(CASE WHEN mois_numero = 6 THEN pct END) AS m6
FROM retention
GROUP BY cohorte, taille
ORDER BY cohorte;