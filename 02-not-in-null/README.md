# Jebakan SQL #2 — NOT IN + satu NULL = nol baris

**Bahasa:** Bahasa Indonesia · [English](README.en.md)

Data contoh & cara menyiapkannya: lihat [Persiapan](../README.md#persiapan). Di `psql` biasa, hapus awalan `sample_pg.public.`.

**Query yang salah:** cari pelanggan yang email-nya tidak ada di daftar pelanggan Indonesia.

```sql
SELECT name FROM sample_pg.public.customers
WHERE email NOT IN (SELECT email FROM sample_pg.public.customers WHERE country = 'Indonesia')
```

Hasilnya **0 baris**, tanpa error.

**Penyebab:** daftar di dalam `NOT IN` berisi NULL (2 pelanggan Indonesia tidak punya email). `x NOT IN (…, NULL)`
tidak pernah bernilai TRUE, sehingga semua baris terbuang.

**Perbaikan:** pakai `NOT EXISTS`, yang tidak terpengaruh NULL.

```sql
SELECT c.name FROM sample_pg.public.customers c
WHERE NOT EXISTS (
  SELECT 1 FROM sample_pg.public.customers i
  WHERE i.country = 'Indonesia' AND i.email = c.email
)
```

Hasilnya 4 baris: 2 pelanggan luar negeri, plus 2 pelanggan tanpa email (email kosong memang tidak ada di daftar).

**Query pengecekan:** ada NULL di kolom yang dipakai NOT IN?

```sql
SELECT COUNT(*) AS total, COUNT(email) AS ada_email, COUNT(*) - COUNT(email) AS email_null
FROM sample_pg.public.customers
WHERE country = 'Indonesia'
```

![Cek NULL di daftar NOT IN](../images/02-not-in-null.png)

**AI Review.** Tempel query yang salah di SQL Workspace, lalu klik **AI Review (Logic & Struktur)**. AI Review
juga membaca metadata Data Catalog (jumlah NULL, keunikan, nilai kolom) untuk kolom yang dipakai query. Model: qwen3:4b via Ollama,
berjalan on-premise di server sendiri (GPU 6 GB).

Di uji kami (3 percobaan), AI Review 3 dari 3 kali menyebut penyebabnya: *"karena email memiliki nilai NULL (2 dari 10 baris), maka email NOT IN (subquery) akan menghasilkan 0 baris"*. Satu dari tiga menyarankan `NOT EXISTS`.

![Hasil AI Review](../images/08-ai-review-02-not-in.png)

---

[← Kasus #1](../01-case-urutan-when/README.md) · [Semua kasus](../README.md) · [Kasus #3 →](../03-join-kunci-tidak-unik/README.md)

**Coba gratis, tanpa sales call:** https://alzizan.co.id/register

**Mau lihat dengan kasus tim Anda?** Minta demo, atau sesi in-house gratis *Big Data & AI Tech Update* di kantor
Anda: sales@alzizan.co.id
