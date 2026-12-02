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

**Prevent it at the source:** restrict `status` up front so odd values cannot get in.

```sql
-- Option 1: an ENUM type (PostgreSQL)
CREATE TYPE order_status AS ENUM ('pending', 'shipped', 'completed', 'cancelled');
ALTER TABLE orders ALTER COLUMN status TYPE order_status USING status::order_status;

-- Option 2: a CHECK constraint (easier to extend with new values)
ALTER TABLE orders ADD CONSTRAINT orders_status_valid
  CHECK (status IN ('pending', 'shipped', 'completed', 'cancelled'));
```

In our test, once the column was an ENUM, `INSERT … 'unknown_status'` was rejected right away:
`invalid input value for enum order_status: "unknown_status"`. Rows that already hold odd values must be cleaned up
before the `ALTER`. Note: an ENUM does not solve the whole trap. `<> 'cancelled'` still counts `pending` and
`shipped`, which may not be revenue yet, plus the negative refund. A positive filter is still required.

**AI Review.** Paste the wrong query into SQL Workspace and click **AI Review (Logic & Struktur)**. AI Review
also reads Data Catalog metadata (NULL counts, uniqueness, column values) for the columns the query uses. Model:
qwen3:4b via Ollama, running on-premise on your own server (6 GB GPU).

In our test (3 runs), AI Review noticed that `<> 'cancelled'` also keeps `unknown_status`, but called the query correct 3 out of 3 times. The -89.99 refund was not mentioned. Which statuses do you think should count as revenue?

![AI Review result](../images/11-ai-review-05-filter.png)

---

[← Case #4](../04-count-kolom-null/README.en.md) · [All cases](../README.en.md)

**Try it free, no sales call:** https://alzizan.co.id/register

**Want to see it with your team's case?** Ask for a demo, or a free in-house *Big Data & AI Tech Update* session at
your office: sales@alzizan.co.id
