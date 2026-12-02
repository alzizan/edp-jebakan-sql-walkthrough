# SQL Traps #1 — CASE stops at the first WHEN that is true

**Language:** [Bahasa Indonesia](README.md) · English

Sample data & setup: see [Setup](../README.en.md#setup). In plain `psql`, drop the `sample_pg.public.` prefix.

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

![Bucket ranges in SQL Workspace](../images/01-case-urutan-when.png)

**Bonus: the AI Review button.** Paste the wrong query in the editor and click **AI Review (Logic & Structure)** in
the toolbar (checklist icon).

![AI Review button in the toolbar](../images/06-ai-review-tombol.png)

In our test the first point of the review was right: *"the CASE conditions contain a logic error: the order of
comparisons is wrong"*, with suggested buckets ≤50 / 51–500 / >500.

![AI Review result](../images/07-ai-review-hasil.png)

To be honest: one sub-point of its explanation was wrong (it said values 51–500 "fall into 'kecil'"), and AI
answers can differ between runs. Use AI Review as an early alarm, then prove it with the check query. This AI
runs on your own servers (on-premise), so queries are not sent to a public AI service.

---

[All cases](../README.en.md) · [Case #2 →](../02-not-in-null/README.en.md)

**Try it free, no sales call:** https://alzizan.co.id/register

**Want to see it with your team's case?** Ask for a demo, or a free in-house *Big Data & AI Tech Update* session at
your office: sales@alzizan.co.id
