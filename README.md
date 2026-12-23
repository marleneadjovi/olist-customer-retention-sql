# Project 1 · Who comes back, and who leaves?

**Customer retention analysis of a Brazilian e-commerce marketplace, in SQL.**

When a customer buys for the first time, how many come back in the following months, and how many never return?
This project answers that question with a monthly **cohort retention analysis**, a count of **monthly active customers**, and a look at **repeat customers by state**, on the public Olist dataset.

---

## Data

- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). Real, anonymised orders.
- **Tables used:** `orders` and `customers`.
- **Period analysed:** January 2017 to August 2018.

The raw data files are not included in this repository. Download them from Kaggle and import them into SQLite to run the queries.

## Tools

- SQLite, with DB Browser for SQLite
- SQL features: views, CTEs (`WITH`), a recursive CTE (`WITH RECURSIVE`), `LEFT JOIN` and `COALESCE`, window functions (`MIN() OVER`, `FIRST_VALUE() OVER`, `ROW_NUMBER()`, `RANK()`, `AVG() OVER` with a window frame), conditional aggregation (`MAX(CASE WHEN ...)`), `HAVING`

## Files

| File | What it does |
|---|---|
| `sql/01_data_checks.sql` | Checks the data before using it: dates, duplicates, order statuses. Each check is written as *Check → Finding → Decision*. |
| `sql/02_clean_orders_view.sql` | Builds the view `commandes_propres`: real paid orders only, January 2017 to August 2018, one real customer per person (`customer_unique_id`). |
| `sql/03_retention_view.sql` | Builds the view `retention`: for each cohort and each month after the first purchase, how many customers bought, and what share of the cohort that is. |
| `sql/04_cohort_table.sql` | Turns the retention view into the classic cohort table: one row per cohort, months 1 to 6 as columns. |
| `sql/05_monthly_active_customers.sql` | Counts active customers per month, with every month present (zero-filled calendar) and a 3-month rolling average. |
| `sql/06_customers_by_state.sql` | Counts customers and repeat customers (2 orders or more) per state, for states with at least 500 customers, and ranks the states. |

The SQL files are in the `sql/` folder; run them in this order: 01 to 06. The charts are in the `images/` folder.

## Method

1. **Clean the orders.** Keep only real purchases: orders with status `canceled`, `unavailable` or `created` (never paid) are removed, and the period is limited to complete months with enough data.
   Result: **97,905 orders** from **94,703 customers**.
2. **Identify the real customer.** In Olist, `customer_id` changes with every order. The real person is `customer_unique_id`, which is used for all counts.
3. **Assign each customer to a cohort:** the month of her first real purchase.
4. **Number the months** after the first purchase, with `year × 12 + month`, so that December 2017 to January 2018 counts as 1 month.
5. **Count distinct customers** per cohort and month, and divide by the cohort size.
6. **Count active customers per month.** A recursive calendar lists all 20 months, so that a month with no orders would still appear with 0 (`LEFT JOIN` + `COALESCE`). A 3-month rolling average smooths monthly spikes.
7. **Compare states.** Each customer is counted once, in the state of her first order (`ROW_NUMBER()`). States with fewer than 500 customers are left out, because a percentage on very few customers is not reliable.

## Results

### 1. Cohort retention

![Cohort retention heatmap](images/01_cohort_heatmap.webp)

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

### 2. Monthly active customers

![Monthly active customers](images/02_monthly_active_customers.webp)

Distinct customers with at least one order in the month, and the 3-month rolling average.

| Month | Active customers | 3-month average |
|---|---:|---:|
| 2017-01 | 753 | 753 |
| 2017-02 | 1,693 | 1,223 |
| 2017-03 | 2,577 | 1,674 |
| 2017-04 | 2,345 | 2,205 |
| 2017-05 | 3,569 | 2,830 |
| 2017-06 | 3,142 | 3,019 |
| 2017-07 | 3,872 | 3,528 |
| 2017-08 | 4,191 | 3,735 |
| 2017-09 | 4,154 | 4,072 |
| 2017-10 | 4,481 | 4,275 |
| 2017-11 | 7,313 | 5,316 |
| 2017-12 | 5,551 | 5,782 |
| 2018-01 | 7,088 | 6,651 |
| 2018-02 | 6,468 | 6,369 |
| 2018-03 | 7,077 | 6,878 |
| 2018-04 | 6,863 | 6,803 |
| 2018-05 | 6,775 | 6,905 |
| 2018-06 | 6,106 | 6,581 |
| 2018-07 | 6,172 | 6,351 |
| 2018-08 | 6,380 | 6,219 |

Every month has orders, so no month is zero. Each month, **97% to 99.8%** of active customers are **new** customers (compare with the cohort sizes above).

### 3. Repeat customers by state

![Repeat customers by state](images/03_repeat_customers_by_state.webp)

States with at least 500 customers. A repeat customer placed 2 orders or more.

| State | Customers | Repeat customers | % repeat | Rank |
|---|---:|---:|---:|---:|
| SP | 39,638 | 1,243 | 3.14 | 1 |
| RJ | 12,196 | 410 | 3.36 | 2 |
| MG | 11,095 | 329 | 2.97 | 3 |
| RS | 5,211 | 162 | 3.11 | 4 |
| PR | 4,804 | 142 | 2.96 | 5 |
| SC | 3,489 | 93 | 2.67 | 6 |
| BA | 3,240 | 92 | 2.84 | 7 |
| DF | 2,050 | 62 | 3.02 | 8 |
| ES | 1,945 | 57 | 2.93 | 9 |
| GO | 1,926 | 60 | 3.12 | 10 |
| PE | 1,590 | 37 | 2.33 | 11 |
| CE | 1,293 | 21 | 1.62 | 12 |
| PA | 940 | 23 | 2.45 | 13 |
| MT | 869 | 29 | 3.34 | 14 |
| MA | 709 | 16 | 2.26 | 15 |
| MS | 687 | 19 | 2.77 | 16 |
| PB | 515 | 13 | 2.52 | 17 |

These 17 states hold 92,197 of the 94,703 customers; the other 2,506 live in states with fewer than 500 customers.

## Key findings

- **Almost no customer comes back.** One month after the first purchase, only **0.22% to 0.71%** of a cohort buy again, about 1 customer in 200. Overall, the 94,703 customers placed 97,905 orders: about **1.03 orders per customer**.
- **Retention stays low over time.** From month 2 to month 6, the share stays between **0.09% and 0.54%**. No loyal group of customers builds up.
- **Growth comes from new customers, not from repeat customers.** Monthly active customers grew from **753** (January 2017) to **6,000 to 7,000 per month** in 2018, and each month **97% to 99.8%** of them were new. The largest month is **November 2017 (7,313 active customers)**, possibly linked to Black Friday (to be confirmed with daily data).
- **Growth slowed down in 2018.** The 3-month rolling average peaked in **May 2018 (6,905)** and fell to **6,219** in August 2018. With almost no repeat customers, activity depends entirely on attracting new ones.
- **The retention problem is not regional.** São Paulo alone holds about **42%** of customers (SP, RJ and MG together about **66%**), but in every state only **1.62% to 3.36%** of customers ordered twice or more (about **3%** on average).

In the cohort table, the empty cells at the bottom right are expected: recent cohorts have not yet reached those months when the data ends (August 2018).

## Limitations

- An empty cell in the cohort table means that no customer of the cohort bought in that month, **or** that the month is after the end of the data (recent cohorts).
- The analysis measures repeat purchases only. It does not explain *why* customers come back or not.
- Differences between states are small. Possible causes (such as longer deliveries far from São Paulo) were not tested here.

## Author

**Marlène ADJOVI** · Data analyst, Cotonou, Benin
