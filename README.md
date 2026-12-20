# Project 1 · Who comes back, and who leaves?

**Customer retention analysis of a Brazilian e-commerce marketplace, in SQL.**

When a customer buys for the first time, how many come back in the following months, and how many never return?
This project answers that question with a monthly **cohort retention analysis** on the public Olist dataset.

---

## Data

- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). Real, anonymised orders.
- **Tables used:** `orders` and `customers`.
- **Period analysed:** January 2017 to August 2018.

The raw data files are not included in this repository. Download them from Kaggle and import them into SQLite to run the queries.

## Tools

- SQLite, with DB Browser for SQLite
- SQL features: views, CTEs (`WITH`), window functions (`MIN() OVER`, `FIRST_VALUE() OVER`), conditional aggregation (`MAX(CASE WHEN ...)`)

## Files

| File | What it does |
|---|---|
| `sql/01_data_checks.sql` | Checks the data before using it: dates, duplicates, order statuses. Each check is written as *Check → Finding → Decision*. |
| `sql/02_clean_orders_view.sql` | Builds the view `commandes_propres`: real paid orders only, January 2017 to August 2018, one real customer per person (`customer_unique_id`). |
| `sql/03_retention_view.sql` | Builds the view `retention`: for each cohort and each month after the first purchase, how many customers bought, and what share of the cohort that is. |
| `sql/04_cohort_table.sql` | Turns the retention view into the classic cohort table: one row per cohort, months 1 to 6 as columns. |

The SQL files are in the `sql/` folder. Run them in this order: 01, 02, 03, 04.

## Method

1. **Clean the orders.** Keep only real purchases: orders with status `canceled`, `unavailable` or `created` (never paid) are removed, and the period is limited to complete months with enough data.
   Result: **97,905 orders** from **94,703 customers**.
2. **Identify the real customer.** In Olist, `customer_id` changes with every order. The real person is `customer_unique_id`, which is used for all counts.
3. **Assign each customer to a cohort:** the month of her first real purchase.
4. **Number the months** after the first purchase, with `year × 12 + month`, so that December 2017 to January 2018 counts as 1 month.
5. **Count distinct customers** per cohort and month, and divide by the cohort size.

## Results

Share of each cohort (in %) that bought again 1 to 6 months after the first purchase.
Values are already percentages: **0.4 means 0.4%**, not 40%.

| Cohort | Size | m1 | m2 | m3 | m4 | m5 | m6 |
|---|---:|---:|---:|---:|---:|---:|---:|
| 2017-01 | 753 | 0.4 | 0.27 | 0.13 | 0.4 | 0.13 | 0.4 |
| 2017-02 | 1,690 | 0.24 | 0.3 | 0.12 | 0.41 | 0.12 | 0.24 |
| 2017-03 | 2,571 | 0.51 | 0.35 | 0.39 | 0.35 | 0.16 | 0.16 |
| 2017-04 | 2,326 | 0.6 | 0.21 | 0.17 | 0.3 | 0.26 | 0.34 |
| 2017-05 | 3,541 | 0.48 | 0.48 | 0.4 | 0.31 | 0.34 | 0.42 |
| 2017-06 | 3,102 | 0.45 | 0.35 | 0.39 | 0.26 | 0.39 | 0.35 |
| 2017-07 | 3,823 | 0.52 | 0.34 | 0.24 | 0.29 | 0.21 | 0.31 |
| 2017-08 | 4,130 | 0.68 | 0.34 | 0.27 | 0.36 | 0.53 | 0.29 |
| 2017-09 | 4,076 | 0.69 | 0.54 | 0.29 | 0.44 | 0.22 | 0.22 |
| 2017-10 | 4,392 | 0.71 | 0.25 | 0.09 | 0.23 | 0.2 | 0.2 |
| 2017-11 | 7,189 | 0.56 | 0.39 | 0.17 | 0.19 | 0.18 | 0.11 |
| 2017-12 | 5,437 | 0.22 | 0.28 | 0.35 | 0.26 | 0.2 | 0.17 |
| 2018-01 | 6,952 | 0.33 | 0.36 | 0.29 | 0.29 | 0.16 | 0.17 |
| 2018-02 | 6,356 | 0.36 | 0.39 | 0.3 | 0.27 | 0.22 | 0.2 |
| 2018-03 | 6,932 | 0.4 | 0.3 | 0.29 | 0.13 | 0.12 |  |
| 2018-04 | 6,698 | 0.58 | 0.31 | 0.24 | 0.13 |  |  |
| 2018-05 | 6,588 | 0.52 | 0.26 | 0.2 |  |  |  |
| 2018-06 | 5,921 | 0.42 | 0.27 |  |  |  |  |
| 2018-07 | 6,017 | 0.52 |  |  |  |  |  |
| 2018-08 | 6,209 |  |  |  |  |  |  |

Check: the cohort sizes add up to **94,703**, the total number of customers. Each customer belongs to exactly one cohort.

**Key findings:**

- **Almost no customer comes back.** One month after the first purchase, only **0.22% to 0.71%** of a cohort buy again, about 1 customer in 200. Overall, the 94,703 customers placed 97,905 orders: about **1.03 orders per customer**.
- **Retention stays low over time.** From month 2 to month 6, the share stays between **0.09% and 0.54%**. No loyal group of customers builds up.
- **Growth comes from new customers, not from repeat customers.** Cohort size grows from **753** (January 2017) to **6,000 to 7,000 per month** in 2018. The largest cohort is **November 2017 (7,189)**, possibly linked to Black Friday (to be confirmed with daily data).

The empty cells at the bottom right are expected: recent cohorts have not yet reached those months when the data ends (August 2018).

## Limitations

- An empty cell in the cohort table means that no customer of the cohort bought in that month, **or** that the month is after the end of the data (recent cohorts).
- The analysis measures repeat purchases only. It does not explain *why* customers come back or not.

## Author

**Marlène ADJOVI** · Data analyst, Cotonou, Benin
