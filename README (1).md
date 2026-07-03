# Task 4: SQL for Data Analysis

**Internship:** Data Analyst Internship — DataX Labs (Ministry of MSME, Govt. of India)
**Objective:** Use SQL queries to extract and analyze data from a database.
**Tool used:** SQLite (via Python's built-in `sqlite3` module — a free, file-based SQL engine that needs no server setup; same standard SQL logic applies to MySQL/PostgreSQL).

## What's in this repo

| File | Description |
|---|---|
| `schema.sql` | Creates the 4-table `Ecommerce_SQL_Database` schema: `customers`, `products`, `orders`, `order_items` |
| `seed_data.sql` | Inserts realistic sample data (8 customers, 10 products, 11 orders, 15 order line items) |
| `queries.sql` | **Main deliverable** — all SQL queries, organized by the task's mini-guide (a–f) |
| `ecommerce.db` | The built SQLite database file (ready to open in DB Browser for SQLite / any SQLite client) |
| `query_outputs.txt` | Plain-text log of every query run against the database with its actual output |
| `run_queries.py` | Python script used to execute every query and generate `query_outputs.txt` |
| `make_screenshots.py` | Script used to render the terminal-style screenshots from the output log |
| `screenshots/` | Screenshot images of query outputs, grouped by topic (a–f) |

## How the database is structured

```
customers (customer_id PK, name, email, city, signup_date)
products  (product_id PK, product_name, category, price)
orders    (order_id PK, customer_id FK, order_date, status)
order_items (order_item_id PK, order_id FK, product_id FK, quantity, unit_price)
```

This mirrors a typical ecommerce data model: one customer places many orders, and one order can contain many line items (products).

## How to reproduce this

```bash
# 1. Build the database from schema + seed data
python3 -c "
import sqlite3
conn = sqlite3.connect('ecommerce.db')
conn.executescript(open('schema.sql').read())
conn.executescript(open('seed_data.sql').read())
conn.commit()
"

# 2. Run every query and capture output
python3 run_queries.py

# 3. (optional) regenerate the screenshot images
python3 make_screenshots.py
```

Or, if using the MySQL/PostgreSQL/SQLite command line directly:
```bash
sqlite3 ecommerce.db < schema.sql
sqlite3 ecommerce.db < seed_data.sql
sqlite3 ecommerce.db < queries.sql
```

## What `queries.sql` covers (mapped to the task's mini-guide)

- **(a) SELECT / WHERE / ORDER BY / GROUP BY** — filtering customers/products, counting orders by status, totaling units sold per product
- **(b) JOINS** — INNER JOIN (orders ↔ customers), LEFT JOIN (all customers incl. those with zero orders), RIGHT JOIN (all products incl. those never ordered), and a 3-table JOIN for full order details
- **(c) Subqueries** — filtering with `IN`/`NOT IN`, a correlated subquery for each customer's last order date, and a subquery in the `FROM` clause to find high-value orders
- **(d) Aggregate functions** — `SUM`, `AVG`, `COUNT`, `MIN`, `MAX`, including a full **average revenue per user** calculation and `GROUP BY ... HAVING`
- **(e) Views** — `vw_order_revenue` (revenue per order) and `vw_customer_ltv` (customer lifetime value), created for reusable analysis
- **(f) Indexes & optimization** — indexes added on foreign keys and frequently filtered columns, verified using `EXPLAIN QUERY PLAN` to confirm SQLite switches from a full table scan to an index search

## Interview Questions & Answers

**1. What is the difference between WHERE and HAVING?**
`WHERE` filters individual rows *before* any grouping happens, and it cannot reference aggregate functions. `HAVING` filters *groups* after `GROUP BY` has been applied, so it's used when the condition depends on an aggregate, e.g. `HAVING SUM(sales) > 1000`. In short: `WHERE` → row-level filter, `HAVING` → group-level filter.

**2. What are the different types of joins?**
- **INNER JOIN** — returns only rows that have matching values in both tables.
- **LEFT (OUTER) JOIN** — returns all rows from the left table, plus matched rows from the right table (NULLs where there's no match).
- **RIGHT (OUTER) JOIN** — the mirror of LEFT JOIN: all rows from the right table, plus matches from the left.
- **FULL (OUTER) JOIN** — all rows from both tables, matched where possible, NULLs elsewhere.
- **CROSS JOIN** — the Cartesian product of both tables (every row paired with every row).
- **SELF JOIN** — a table joined to itself, useful for hierarchical/comparative data.

**3. How do you calculate average revenue per user in SQL?**
Sum up revenue (quantity × unit price) grouped by customer, then either look at it per customer or divide the total by the number of distinct customers for a store-wide average:
```sql
SELECT SUM(oi.quantity * oi.unit_price) * 1.0 / COUNT(DISTINCT o.customer_id) AS avg_revenue_per_user
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Delivered';
```
(See queries 15 and 16 in `queries.sql` for both the per-customer and store-wide versions.)

**4. What are subqueries?**
A subquery is a query nested inside another query, used to feed intermediate results into the outer query. They can appear in `SELECT`, `FROM`, or `WHERE` clauses. A **correlated subquery** references a column from the outer query and runs once per outer row (e.g. finding each customer's most recent order), while a **non-correlated subquery** runs independently of the outer query (e.g. finding products above the average price).

**5. How do you optimize a SQL query?**
- Add indexes on columns used in `WHERE`, `JOIN`, and `ORDER BY` clauses (especially foreign keys).
- Avoid `SELECT *`; only select the columns you actually need.
- Use `EXPLAIN` / `EXPLAIN QUERY PLAN` to check whether the database is doing a full table scan vs. an index seek.
- Filter data as early as possible (push `WHERE` conditions down) rather than filtering after a large join.
- Avoid unnecessary subqueries when a JOIN would be more efficient, and vice versa.
- Keep statistics/indexes up to date, and avoid functions on indexed columns in `WHERE` (e.g. `WHERE YEAR(date) = 2024` prevents index use, `WHERE date >= '2024-01-01'` doesn't).

**6. What is a view in SQL?**
A view is a saved, named SQL query that behaves like a virtual table — it doesn't store data itself but re-runs its underlying query each time it's referenced. Views are useful for simplifying repeated complex queries, exposing only relevant columns for security, and keeping analysis logic reusable and centralized (e.g. `vw_customer_ltv` in this project, which always returns each customer's up-to-date lifetime value).

**7. How would you handle null values in SQL?**
- Use `IS NULL` / `IS NOT NULL` for comparisons (never `= NULL`, which always evaluates to unknown).
- Use `COALESCE(column, default_value)` (or `IFNULL` in MySQL/SQLite) to substitute a default when a value is NULL.
- Be careful with aggregates: functions like `SUM`, `AVG`, `COUNT(column)` automatically ignore NULLs, which can silently skew results if not accounted for.
- Decide contextually whether NULL should mean "missing," "not applicable," or "zero," and handle it accordingly rather than assuming.

## Outcome

This task reinforced how to manipulate and query structured, relational data — from basic filtering and grouping, through multi-table joins and subqueries, to performance-aware SQL using views and indexes.
