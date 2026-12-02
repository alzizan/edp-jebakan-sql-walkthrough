# Walkthrough — Jebakan SQL: Query yang Berhasil tapi Salah

**Bahasa:** Bahasa Indonesia · [English](README.en.md)

Query yang error mudah ketahuan. Yang berbahaya adalah query yang **jalan tanpa error tapi hasilnya salah**,
lalu angkanya masuk ke dashboard. Walkthrough ini membahas 5 jebakan SQL yang sering terjadi. Untuk tiap jebakan
ada query yang salah, penyebabnya, perbaikannya, dan **query pengecekan** yang membongkar kesalahannya di SQL
Workspace Enterprise Data Platform.

Semua angka dan screenshot berasal dari uji nyata (2 Desember 2026) memakai data contoh di
[`data/contoh-ecommerce.sql`](data/contoh-ecommerce.sql): 10 pelanggan, 7 produk,
34 order. Data ini sengaja berisi beberapa masalah kualitas data yang umum ditemui di sistem sungguhan.

## Persiapan

1. Muat data contoh ke PostgreSQL: `psql -d <database> -f data/contoh-ecommerce.sql`.
2. Daftarkan database itu di Enterprise Data Platform: **Koneksi → Connection Baru**. Di walkthrough ini nama
   koneksinya `sample-pg`, jadi tabelnya muncul di SQL Workspace sebagai `sample_pg.public.<tabel>`.
3. Buka **SQL Workspace**. Query dijalankan dengan Ctrl+Enter atau tombol ▶.

Mau mencoba tanpa platform? Semua query di bawah juga jalan di `psql` biasa. Hapus saja awalan
`sample_pg.public.`.

## Daftar kasus

Satu kasus satu halaman, sama seperti seri Reels-nya:

1. [CASE berhenti di WHEN pertama yang benar](01-case-urutan-when/README.md)
2. [NOT IN + satu NULL = nol baris](02-not-in-null/README.md)
3. [JOIN ke kunci yang tidak unik melipatgandakan angka](03-join-kunci-tidak-unik/README.md)
4. [COUNT(kolom) melewati NULL](04-count-kolom-null/README.md)
5. [Filter "selain cancelled" ikut menghitung data aneh](05-filter-negatif/README.md)

---

## Ringkasan

| Jebakan | Gejala | Query pengecekan |
|---|---|---|
| Urutan WHEN di CASE | Segmen kosong, nilai besar masuk segmen kecil | MIN/MAX per segmen |
| NOT IN + NULL | 0 baris tanpa error | `COUNT(*) - COUNT(kolom)` di subquery |
| JOIN ke kunci tidak unik | Total naik tiba-tiba | `GROUP BY kunci HAVING COUNT(*) > 1` |
| COUNT(kolom) | Jumlah lebih kecil dari isi tabel | `COUNT(*)` vs `COUNT(kolom)` |
| Filter negatif | Status aneh & refund ikut terjumlah | `GROUP BY status` + MIN |

Query pengecekan bisa disimpan lewat **Save Query** di SQL Workspace dan dijalankan rutin lewat
**Convert to Scheduled Job**. Untuk pengecekan yang berlaku terus-menerus, aturan seperti `unique`, `not_null`,
dan `accepted_values` juga bisa dipasang sebagai Quality Rule di Data Catalog, sehingga pelanggaran memicu alert.

**Coba gratis, tanpa sales call:** https://alzizan.co.id/register

**Mau lihat dengan kasus tim Anda?** Minta demo, atau sesi in-house gratis *Big Data & AI Tech Update* di kantor
Anda: sales@alzizan.co.id
