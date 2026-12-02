# SQL Traps #5 — "Everything except cancelled" also counts odd data

**Language:** [Bahasa Indonesia](README.md) · English

Sample data & setup: see [Setup](../README.en.md#setup). In plain `psql`, drop the `sample_pg.public.` prefix.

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

![Status distribution before SUM](../images/05-filter-negatif-status.png)

---

[← Case #4](../04-count-kolom-null/README.en.md) · [All cases](../README.en.md)

**Try it free, no sales call:** https://alzizan.co.id/register

**Want to see it with your team's case?** Ask for a demo, or a free in-house *Big Data & AI Tech Update* session at
your office: sales@alzizan.co.id
