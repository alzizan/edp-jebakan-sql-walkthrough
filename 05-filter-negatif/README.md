# Jebakan SQL #5 — Filter "selain cancelled" ikut menghitung data aneh

**Bahasa:** Bahasa Indonesia · [English](README.en.md)

Data contoh & cara menyiapkannya: lihat [Persiapan](../README.md#persiapan). Di `psql` biasa, hapus awalan `sample_pg.public.`.

**Query yang salah:**

```sql
SELECT SUM(total_amount) FROM sample_pg.public.orders WHERE status <> 'cancelled'
```

Hasilnya **3.492,50**.

**Penyebab:** filter negatif ("semua kecuali …") ikut menelan status yang tidak dikenal (`unknown_status`) dan
baris refund bernilai negatif (-89,99) yang tercatat `completed`.

**Perbaikan:** pakai filter positif dengan daftar status yang jelas, misalnya `status IN ('completed', 'shipped')`,
dan pisahkan refund sesuai aturan bisnis Anda.

**Query pengecekan:** lihat dulu sebaran status sebelum menjumlahkan.

```sql
SELECT status, COUNT(*) AS jumlah, SUM(total_amount) AS total, MIN(total_amount) AS terkecil
FROM sample_pg.public.orders
GROUP BY status ORDER BY status
```

Muncul `unknown_status`, dan nilai terkecil `completed` adalah -89.99.

![Sebaran status sebelum SUM](../images/05-filter-negatif-status.png)

**AI Review.** Tempel query yang salah di SQL Workspace, lalu klik **AI Review (Logic & Struktur)**. AI Review
juga membaca metadata Data Catalog (jumlah NULL, keunikan, nilai kolom) untuk kolom yang dipakai query. Model: qwen3:4b via Ollama,
berjalan on-premise di server sendiri (GPU 6 GB).

Di uji kami (3 percobaan), AI Review melihat bahwa `<> 'cancelled'` juga mengambil `unknown_status`, tapi 3 dari 3 kali menilai query ini benar. Refund -89.99 tidak disinggung. Menurut Anda, status apa saja yang seharusnya masuk pendapatan?

![Hasil AI Review](../images/11-ai-review-05-filter.png)

---

[← Kasus #4](../04-count-kolom-null/README.md) · [Semua kasus](../README.md)

**Coba gratis, tanpa sales call:** https://alzizan.co.id/register

**Mau lihat dengan kasus tim Anda?** Minta demo, atau sesi in-house gratis *Big Data & AI Tech Update* di kantor
Anda: sales@alzizan.co.id
