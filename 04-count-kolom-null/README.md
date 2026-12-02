# Jebakan SQL #4 — COUNT(kolom) melewati NULL

**Bahasa:** Bahasa Indonesia · [English](README.en.md)

Data contoh & cara menyiapkannya: lihat [Persiapan](../README.md#persiapan). Di `psql` biasa, hapus awalan `sample_pg.public.`.

**Query yang salah:** `SELECT COUNT(email) FROM sample_pg.public.customers` → **8 pelanggan**. Padahal tabelnya
berisi 10.

**Penyebab:** `COUNT(kolom)` hanya menghitung nilai yang tidak NULL. `COUNT(*)` menghitung baris.

**Perbaikan:** pakai `COUNT(*)` (atau `COUNT(DISTINCT id)`) untuk jumlah pelanggan.

**Query pengecekan:**

```sql
SELECT COUNT(*) AS semua_baris, COUNT(email) AS ada_email, COUNT(*) - COUNT(email) AS email_kosong
FROM sample_pg.public.customers
```

![COUNT(*) vs COUNT(email)](../images/04-count-kolom-null.png)

**AI Review.** Tempel query yang salah di SQL Workspace, lalu klik **AI Review (Logic & Struktur)**. AI Review
juga membaca metadata Data Catalog (jumlah NULL, keunikan, nilai kolom) untuk kolom yang dipakai query. Model: qwen3:4b via Ollama,
berjalan on-premise di server sendiri (GPU 6 GB).

Di uji kami (3 percobaan), AI Review 3 dari 3 kali tahu hasilnya 8, bukan 10, karena 2 email NULL. Tapi ketiganya tetap menilai query ini benar, sebagai "jumlah pelanggan yang punya email". AI tidak tahu maksud Anda: menghitung semua pelanggan atau hanya yang ber-email?

![Hasil AI Review](../images/10-ai-review-04-count.png)

---

[← Kasus #3](../03-join-kunci-tidak-unik/README.md) · [Semua kasus](../README.md) · [Kasus #5 →](../05-filter-negatif/README.md)

**Coba gratis, tanpa sales call:** https://alzizan.co.id/register

**Mau lihat dengan kasus tim Anda?** Minta demo, atau sesi in-house gratis *Big Data & AI Tech Update* di kantor
Anda: sales@alzizan.co.id
