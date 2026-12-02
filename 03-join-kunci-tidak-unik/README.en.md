# SQL Traps #3 — Joining on a non-unique key multiplies the numbers

**Language:** [Bahasa Indonesia](README.md) · English

Sample data & setup: see [Setup](../README.en.md#setup). In plain `psql`, drop the `sample_pg.public.` prefix.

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

![Duplicate join key check](../images/03-join-kunci-duplikat.png)

**AI Review.** Paste the wrong query into SQL Workspace and click **AI Review (Logic & Struktur)**. AI Review
also reads Data Catalog metadata (NULL counts, uniqueness, column values) for the columns the query uses. Model:
qwen3:4b via Ollama, running on-premise on your own server (6 GB GPU).

In our test (3 runs), AI Review said *"sku is not unique … rows get repeated"* 2 out of 3 times, and suggested removing the second JOIN 3 out of 3 times.

![AI Review result](../images/09-ai-review-03-join.png)

---

[← Case #2](../02-not-in-null/README.en.md) · [All cases](../README.en.md) · [Case #4 →](../04-count-kolom-null/README.en.md)

**Try it free, no sales call:** https://alzizan.co.id/register

**Want to see it with your team's case?** Ask for a demo, or a free in-house *Big Data & AI Tech Update* session at
your office: sales@alzizan.co.id
