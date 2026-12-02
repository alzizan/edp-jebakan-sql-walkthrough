# SQL Traps #2 — NOT IN + one NULL = zero rows

**Language:** [Bahasa Indonesia](README.md) · English

Sample data & setup: see [Setup](../README.en.md#setup). In plain `psql`, drop the `sample_pg.public.` prefix.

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

![NULL check for the NOT IN list](../images/02-not-in-null.png)

**AI Review.** Paste the wrong query into SQL Workspace and click **AI Review (Logic & Struktur)**. AI Review
also reads Data Catalog metadata (NULL counts, uniqueness, column values) for the columns the query uses. Model:
qwen3:4b via Ollama, running on-premise on your own server (6 GB GPU).

In our test (3 runs), AI Review named the cause 3 out of 3 times: *"because email has NULL values (2 of 10 rows), email NOT IN (subquery) returns 0 rows"*. One of the three suggested `NOT EXISTS`.

![AI Review result](../images/08-ai-review-02-not-in.png)

---

[← Case #1](../01-case-urutan-when/README.en.md) · [All cases](../README.en.md) · [Case #3 →](../03-join-kunci-tidak-unik/README.en.md)

**Try it free, no sales call:** https://alzizan.co.id/register

**Want to see it with your team's case?** Ask for a demo, or a free in-house *Big Data & AI Tech Update* session at
your office: sales@alzizan.co.id
