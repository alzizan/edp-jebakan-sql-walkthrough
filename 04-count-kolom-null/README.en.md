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

---

[← Case #3](../03-join-kunci-tidak-unik/README.en.md) · [All cases](../README.en.md) · [Case #5 →](../05-filter-negatif/README.en.md)

**Try it free, no sales call:** https://alzizan.co.id/register

**Want to see it with your team's case?** Ask for a demo, or a free in-house *Big Data & AI Tech Update* session at
your office: sales@alzizan.co.id
