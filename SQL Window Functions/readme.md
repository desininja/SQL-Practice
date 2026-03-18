PostgreSQL Window Functions are powerful tools for performing calculations across a set of table rows that are somehow related to the current row. Unlike regular aggregate functions, window functions do not group rows into a single output row; each row retains its separate identity.

---

## 1. The Core Syntax: `OVER()`

The `OVER()` clause defines the "window" of rows that the function will operate on. If left empty, the function treats the entire result set as one single window.

```sql
SELECT employee_name, salary, 
       AVG(salary) OVER() as company_avg
FROM employees;

```

---

## 2. `PARTITION BY` vs `ORDER BY`

* **`PARTITION BY`**: Divides the result set into groups (like `GROUP BY`). The calculation restarts for each partition.
* **`ORDER BY`**: Defines the logical order of rows within each partition. This is crucial for functions like `RANK` or running totals.

**Example:**

```sql
SELECT department, employee_name, salary,
       RANK() OVER(PARTITION BY department ORDER BY salary DESC) as dept_rank
FROM employees;

```

---

## 3. Frame Clause: `ROWS` vs `RANGE`

The frame clause defines a subset of the partition to look at relative to the current row.

* **`ROWS`**: Counts physical rows (e.g., "the 2 rows before this one").
* **`RANGE`**: Looks at values (e.g., "all rows with the same timestamp or within a range of values").

### Frame Boundaries

* **`UNBOUNDED PRECEDING`**: From the very start of the partition.
* **`CURRENT ROW`**: Stops at the row you are currently on.
* **`N PRECEDING / FOLLOWING`**: Exactly  rows before or after.

**Example (Running Total):**

```sql
SELECT date, sales,
       SUM(sales) OVER(ORDER BY date ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
FROM daily_sales;

```

---

## 4. Ranking Functions

These functions assign a number to each row based on its position in the `ORDER BY`.

| Function | Behavior |
| --- | --- |
| **`ROW_NUMBER()`** | Sequential unique integers (1, 2, 3, 4). |
| **`RANK()`** | Leaves gaps after ties (1, 2, 2, 4). |
| **`DENSE_RANK()`** | No gaps after ties (1, 2, 2, 3). |

---

## 5. Value Functions (`LEAD`, `LAG`, etc.)

These allow you to "peek" at other rows without using a complex join.

* **`LAG(col, offset)`**: Accesses data from a previous row.
* **`LEAD(col, offset)`**: Accesses data from a following row.
* **`FIRST_VALUE` / `LAST_VALUE**`: Returns the first or last value in the frame.

**Example (Growth Calculation):**

```sql
SELECT year, revenue,
       LAG(revenue) OVER(ORDER BY year) as prev_year_revenue
FROM annual_reports;

```

---

## 6. `NTILE`

`NTILE(n)` divides the rows into  buckets and assigns a bucket number to each row. This is great for calculating quartiles or percentiles.

```sql
-- Divide employees into 4 groups based on salary
SELECT employee_name, salary,
       NTILE(4) OVER(ORDER BY salary DESC) as quartile
FROM employees;

```

---

## 7. Running Aggregates & Window vs. GROUP BY

### Window vs. GROUP BY Behavior

* **`GROUP BY`**: Collapses rows. If you have 100 rows and 5 departments, `GROUP BY department` returns only 5 rows.
* **Window Functions**: Keeps all 100 rows but appends the aggregate data to each row.

### Running Aggregates

If you use `ORDER BY` inside `OVER()` with an aggregate like `SUM()`, Postgres defaults the frame to `RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW`, creating a running total.

```sql
SELECT transaction_id, amount,
       SUM(amount) OVER(ORDER BY transaction_id) as running_total
FROM transactions;

```

---

Would you like me to generate a sample dataset and a few practice challenges so you can test these queries out in your psql terminal?



