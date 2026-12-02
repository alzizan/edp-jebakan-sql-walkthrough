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

## Cases

One case per page, same as the Reels series:

1. [CASE stops at the first WHEN that is true](01-case-urutan-when/README.en.md)
2. [NOT IN + one NULL = zero rows](02-not-in-null/README.en.md)
3. [Joining on a non-unique key multiplies the numbers](03-join-kunci-tidak-unik/README.en.md)
4. [COUNT(column) skips NULLs](04-count-kolom-null/README.en.md)
5. ["Everything except cancelled" also counts odd data](05-filter-negatif/README.en.md)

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
