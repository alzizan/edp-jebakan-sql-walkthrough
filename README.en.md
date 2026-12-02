# Walkthrough — SQL Traps: Queries That Succeed but Are Wrong

**Language:** [Bahasa Indonesia](README.md) · English

A query that errors is easy to spot. The dangerous ones **run without an error but return the wrong answer**, and
the number ends up on a dashboard. This walkthrough covers 5 common SQL traps. For each one you get the wrong
query, why it goes wrong, the fix, and a **check query** that exposes the mistake in the SQL Workspace of
Enterprise Data Platform.

All numbers and screenshots come from a real run (2 December 2026) on the sample data in
[`data/contoh-ecommerce.sql`](data/contoh-ecommerce.sql): 10 customers, 7 products,
34 orders. The data deliberately contains a few data-quality problems that are common in real systems. Column
values and screenshots are in Indonesian (`kecil` = small, `sedang` = medium, `besar` = large).

## Setup

1. Load the sample data into PostgreSQL: `psql -d <database> -f data/contoh-ecommerce.sql`.
2. Register that database in Enterprise Data Platform: **Connections → New Connection**. Here the connection is
   named `sample-pg`, so its tables appear in SQL Workspace as `sample_pg.public.<table>`.
3. Open **SQL Workspace**. Run a query with Ctrl+Enter or the ▶ button.

Want to try without the platform? Every query below also runs in plain `psql`. Just drop the `sample_pg.public.`
prefix.

---

## Trap #1 — CASE stops at the first WHEN that is true

**Wrong query:**

```sql
SELECT id, total_amount,
  CASE WHEN total_amount > 50  THEN 'sedang'
       WHEN total_amount > 500 THEN 'besar'
       ELSE 'kecil' END AS segmen
FROM sample_pg.public.orders
```

Result: a 1,250 order lands in `sedang` (medium), and the `besar` (large) bucket never appears.

**Why:** CASE is evaluated top to bottom and stops at the first WHEN that is true. 1,250 > 50, so it is `sedang`
straight away. The `> 500` line is never checked.

**Fix:** put the strictest condition first.

```sql
CASE WHEN total_amount > 500 THEN 'besar'
     WHEN total_amount > 50  THEN 'sedang'
     ELSE 'kecil' END
```

After the fix: large 1, medium 14, small 19.

**Check query:** look at the value range of each bucket.

```sql
SELECT segmen, COUNT(*) AS jumlah, MIN(total_amount) AS min, MAX(total_amount) AS max
FROM (
  SELECT total_amount,
    CASE WHEN total_amount > 50  THEN 'sedang'
         WHEN total_amount > 500 THEN 'besar'
         ELSE 'kecil' END AS segmen
  FROM sample_pg.public.orders
) t
GROUP BY segmen ORDER BY segmen
```

The maximum of `sedang` is 1250.00, although it should never exceed 500, and `besar` is missing from the result.

![Bucket ranges in SQL Workspace](images/01-case-urutan-when.png)

**Bonus: the AI Review button.** Paste the wrong query in the editor and click **AI Review (Logic & Structure)** in
the toolbar (checklist icon).

![AI Review button in the toolbar](images/06-ai-review-tombol.png)

In our test the first point of the review was right: *"the CASE conditions contain a logic error: the order of
comparisons is wrong"*, with suggested buckets ≤50 / 51–500 / >500.

![AI Review result](images/07-ai-review-hasil.png)

To be honest: one sub-point of its explanation was wrong (it said values 51–500 "fall into 'kecil'"), and AI
answers can differ between runs. Use AI Review as an early alarm, then prove it with the check query. This AI
runs on your own servers (on-premise), so queries are not sent to a public AI service.

---

## Trap #2 — NOT IN + one NULL = zero rows

**Wrong query:** find customers whose email is not in the list of Indonesian customers.

```sql
SELECT name FROM sample_pg.public.customers
WHERE email NOT IN (SELECT email FROM sample_pg.public.customers WHERE country = 'Indonesia')
```

Result: **0 rows**, no error.

**Why:** the list inside `NOT IN` contains NULL (2 Indonesian customers have no email). `x NOT IN (…, NULL)` is
never TRUE, so every row is discarded.

**Fix:** use `NOT EXISTS`, which is not affected by NULL.

```sql
SELECT c.name FROM sample_pg.public.customers c
WHERE NOT EXISTS (
  SELECT 1 FROM sample_pg.public.customers i
  WHERE i.country = 'Indonesia' AND i.email = c.email
)
```

Result: 4 rows: 2 foreign customers, plus 2 customers without an email (an empty email is indeed not in the
list).

**Check query:** is there a NULL in the column used by NOT IN?

```sql
SELECT COUNT(*) AS total, COUNT(email) AS ada_email, COUNT(*) - COUNT(email) AS email_null
FROM sample_pg.public.customers
WHERE country = 'Indonesia'
```

![NULL check for the NOT IN list](images/02-not-in-null.png)

---

## Trap #3 — Joining on a non-unique key multiplies the numbers

**Wrong query:** revenue is computed after joining orders to the product master by SKU.

```sql
SELECT COUNT(*) AS baris, SUM(o.total_amount) AS pendapatan
FROM sample_pg.public.orders o
JOIN sample_pg.public.products p ON p.id = o.product_id
JOIN sample_pg.public.products k ON k.sku = p.sku
```

Result: 42 rows and revenue of **6,030.49**. The orders table actually has 34 rows totalling **3,508.49** (a 72%
inflation).

**Why:** SKU-004 appears twice in the product master. Every order matching that SKU is counted twice.

**Fix:** make sure the join key is unique (clean the duplicate, or deduplicate in a subquery first), or compute
revenue straight from `orders`.

**Check query:** is the join key unique?

```sql
SELECT sku, COUNT(*) AS jumlah
FROM sample_pg.public.products
GROUP BY sku
HAVING COUNT(*) > 1
```

Also compare the row count before and after the join (34 vs 42).

![Duplicate join key check](images/03-join-kunci-duplikat.png)

---

## Trap #4 — COUNT(column) skips NULLs

**Wrong query:** `SELECT COUNT(email) FROM sample_pg.public.customers` → **8 customers**. The table has 10.

**Why:** `COUNT(column)` counts only non-NULL values. `COUNT(*)` counts rows.

**Fix:** use `COUNT(*)` (or `COUNT(DISTINCT id)`) for the number of customers.

**Check query:**

```sql
SELECT COUNT(*) AS semua_baris, COUNT(email) AS ada_email, COUNT(*) - COUNT(email) AS email_kosong
FROM sample_pg.public.customers
```

![COUNT(*) vs COUNT(email)](images/04-count-kolom-null.png)

---

## Trap #5 — "Everything except cancelled" also counts odd data

**Wrong query:**

```sql
SELECT SUM(total_amount) FROM sample_pg.public.orders WHERE status <> 'cancelled'
```

Result: **3,492.50**.

**Why:** a negative filter ("everything except …") also swallows unknown statuses (`unknown_status`) and a
negative refund row (-89.99) recorded as `completed`.

**Fix:** use a positive filter with an explicit status list, for example `status IN ('completed', 'shipped')`, and
handle refunds according to your business rules.

**Check query:** look at the status distribution before summing.

```sql
SELECT status, COUNT(*) AS jumlah, SUM(total_amount) AS total, MIN(total_amount) AS terkecil
FROM sample_pg.public.orders
GROUP BY status ORDER BY status
```

`unknown_status` shows up, and the smallest `completed` value is -89.99.

![Status distribution before SUM](images/05-filter-negatif-status.png)

---

## Summary

| Trap | Symptom | Check query |
|---|---|---|
| WHEN order in CASE | Empty bucket, large values in a smaller bucket | MIN/MAX per bucket |
| NOT IN + NULL | 0 rows, no error | `COUNT(*) - COUNT(column)` in the subquery |
| Join on a non-unique key | Totals jump suddenly | `GROUP BY key HAVING COUNT(*) > 1` |
| COUNT(column) | Count lower than the table size | `COUNT(*)` vs `COUNT(column)` |
| Negative filter | Odd statuses & refunds summed in | `GROUP BY status` + MIN |

Check queries can be kept with **Save Query** in SQL Workspace and run regularly via **Convert to Scheduled Job**.
For checks that must always hold, rules such as `unique`, `not_null` and `accepted_values` can also be set as
Quality Rules in the Data Catalog, so violations raise an alert.

**Try it free, no sales call:** https://alzizan.co.id/register

**Want to see it with your team's case?** Ask for a demo, or a free in-house *Big Data & AI Tech Update* session at
your office: sales@alzizan.co.id
