# Jebakan SQL #3 — JOIN ke kunci yang tidak unik melipatgandakan angka

**Bahasa:** Bahasa Indonesia · [English](README.en.md)

Data contoh & cara menyiapkannya: lihat [Persiapan](../README.md#persiapan). Di `psql` biasa, hapus awalan `sample_pg.public.`.

**Query yang salah:** pendapatan dihitung setelah order di-join ke master produk lewat SKU.

```sql
SELECT COUNT(*) AS baris, SUM(o.total_amount) AS pendapatan
FROM sample_pg.public.orders o
JOIN sample_pg.public.products p ON p.id = o.product_id
JOIN sample_pg.public.products k ON k.sku = p.sku
```

Hasilnya 42 baris dan pendapatan **6.030,49**. Data order sebenarnya hanya 34 baris dengan total **3.508,49**
(naik 72%).

**Penyebab:** SKU-004 tercatat 2 kali di master produk. Setiap order yang cocok dengan SKU itu ikut terhitung
dua kali.

**Perbaikan:** pastikan kunci join unik (bersihkan duplikatnya, atau deduplikasi dulu di subquery), atau hitung
pendapatan langsung dari tabel `orders`.

**Query pengecekan:** kunci join-nya unik?

```sql
SELECT sku, COUNT(*) AS jumlah
FROM sample_pg.public.products
GROUP BY sku
HAVING COUNT(*) > 1
```

Bandingkan juga jumlah baris sebelum dan sesudah join (34 vs 42).

![Cek kunci join duplikat](../images/03-join-kunci-duplikat.png)

**AI Review.** Tempel query yang salah di SQL Workspace, lalu klik **AI Review (Logic & Struktur)**. AI Review
juga membaca metadata Data Catalog (jumlah NULL, keunikan, nilai kolom) untuk kolom yang dipakai query. Model: qwen3:4b via Ollama,
berjalan on-premise di server sendiri (GPU 6 GB).

Di uji kami (3 percobaan), 2 dari 3 kali AI Review menyebut *"sku tidak unik … akan menghasilkan baris yang diulang"*, dan 3 dari 3 kali menyarankan menghapus JOIN kedua.

![Hasil AI Review](../images/09-ai-review-03-join.png)

---

[← Kasus #2](../02-not-in-null/README.md) · [Semua kasus](../README.md) · [Kasus #4 →](../04-count-kolom-null/README.md)

**Coba gratis, tanpa sales call:** https://alzizan.co.id/register

**Mau lihat dengan kasus tim Anda?** Minta demo, atau sesi in-house gratis *Big Data & AI Tech Update* di kantor
Anda: sales@alzizan.co.id
