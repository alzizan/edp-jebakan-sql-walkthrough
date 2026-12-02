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

---

[← Kasus #3](../03-join-kunci-tidak-unik/README.md) · [Semua kasus](../README.md) · [Kasus #5 →](../05-filter-negatif/README.md)

**Coba gratis, tanpa sales call:** https://alzizan.co.id/register

**Mau lihat dengan kasus tim Anda?** Minta demo, atau sesi in-house gratis *Big Data & AI Tech Update* di kantor
Anda: sales@alzizan.co.id
