# SQL Traps #4 — COUNT(column) skips NULLs

**Language:** [Bahasa Indonesia](README.md) · English

Sample data & setup: see [Setup](../README.en.md#setup). In plain `psql`, drop the `sample_pg.public.` prefix.

**Wrong query:** `SELECT COUNT(email) FROM sample_pg.public.customers` → **8 customers**. The table has 10.

**Why:** `COUNT(column)` counts only non-NULL values. `COUNT(*)` counts rows.

**Fix:** use `COUNT(*)` (or `COUNT(DISTINCT id)`) for the number of customers.

**Check query:**

```sql
SELECT COUNT(*) AS semua_baris, COUNT(email) AS ada_email, COUNT(*) - COUNT(email) AS email_kosong
FROM sample_pg.public.customers
```

![COUNT(*) vs COUNT(email)](../images/04-count-kolom-null.png)

**AI Review.** Paste the wrong query into SQL Workspace and click **AI Review (Logic & Struktur)**. AI Review
also reads Data Catalog metadata (NULL counts, uniqueness, column values) for the columns the query uses. Model:
qwen3:4b via Ollama, running on-premise on your own server (6 GB GPU).

In our test (3 runs), AI Review knew 3 out of 3 times that the result is 8, not 10, because 2 emails are NULL. But all three still called the query correct, as "the number of customers with an email". The AI does not know your intent: count every customer, or only those with an email?

![AI Review result](../images/10-ai-review-04-count.png)

---

[← Case #3](../03-join-kunci-tidak-unik/README.en.md) · [All cases](../README.en.md) · [Case #5 →](../05-filter-negatif/README.en.md)

**Try it free, no sales call:** https://alzizan.co.id/register

**Want to see it with your team's case?** Ask for a demo, or a free in-house *Big Data & AI Tech Update* session at
your office: sales@alzizan.co.id
