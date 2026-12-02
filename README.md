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

---

## Jebakan #1 — CASE berhenti di WHEN pertama yang benar

**Query yang salah:**

```sql
SELECT id, total_amount,
  CASE WHEN total_amount > 50  THEN 'sedang'
       WHEN total_amount > 500 THEN 'besar'
       ELSE 'kecil' END AS segmen
FROM sample_pg.public.orders
```

Hasilnya: order senilai 1.250 masuk segmen `sedang`, dan segmen `besar` tidak pernah muncul.

**Penyebab:** CASE dievaluasi dari atas ke bawah dan berhenti di WHEN pertama yang bernilai benar. 1.250 > 50,
jadi langsung `sedang`. Baris `> 500` tidak pernah dicek.

**Perbaikan:** taruh syarat paling ketat di atas.

```sql
CASE WHEN total_amount > 500 THEN 'besar'
     WHEN total_amount > 50  THEN 'sedang'
     ELSE 'kecil' END
```

Hasil setelah diperbaiki: besar 1, sedang 14, kecil 19.

**Query pengecekan:** lihat batas nilai tiap segmen.

```sql
SELECT segmen, COUNT(*) AS jumlah, MIN(total_amount) AS min, MAX(total_amount) AS max
FROM (
  SELECT total_amount,
    CASE WHEN total_amount > 50  THEN 'sedang'
         WHEN total_amount > 500 THEN 'besar'
         ELSE 'kecil' END AS segmen
  FROM sample_pg.public.orders
) t
GROUP BY segmen ORDER BY segmen
```

Nilai maksimum `sedang` adalah 1250.00, padahal seharusnya tidak lebih dari 500. Segmen `besar` juga tidak ada
di hasil.

![Cek batas segmen di SQL Workspace](images/01-case-urutan-when.png)

**Bonus: tombol AI Review.** Tempel query yang salah di editor, lalu klik **AI Review (Logic & Struktur)** di
toolbar (ikon checklist).

![Tombol AI Review di toolbar](images/06-ai-review-tombol.png)

Di uji kami, poin pertama review-nya tepat: *"Kondisi dalam CASE terdapat kesalahan logika: urutan perbandingan
tidak benar"*, dengan saran segmen ≤50 / 51–500 / >500.

![Hasil AI Review](images/07-ai-review-hasil.png)

Catatan jujur: sub-poin penjelasan di bawahnya ada yang keliru (menyebut nilai 51–500 "jatuh ke 'kecil'"),
dan jawaban AI bisa berbeda di tiap percobaan. Pakai AI Review sebagai alarm awal, lalu buktikan dengan query
pengecekan. AI ini berjalan di server Anda sendiri (on-premise), jadi query tidak dikirim ke layanan AI publik.

---

## Jebakan #2 — NOT IN + satu NULL = nol baris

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

![Cek NULL di daftar NOT IN](images/02-not-in-null.png)

---

## Jebakan #3 — JOIN ke kunci yang tidak unik melipatgandakan angka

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

![Cek kunci join duplikat](images/03-join-kunci-duplikat.png)

---

## Jebakan #4 — COUNT(kolom) melewati NULL

**Query yang salah:** `SELECT COUNT(email) FROM sample_pg.public.customers` → **8 pelanggan**. Padahal tabelnya
berisi 10.

**Penyebab:** `COUNT(kolom)` hanya menghitung nilai yang tidak NULL. `COUNT(*)` menghitung baris.

**Perbaikan:** pakai `COUNT(*)` (atau `COUNT(DISTINCT id)`) untuk jumlah pelanggan.

**Query pengecekan:**

```sql
SELECT COUNT(*) AS semua_baris, COUNT(email) AS ada_email, COUNT(*) - COUNT(email) AS email_kosong
FROM sample_pg.public.customers
```

![COUNT(*) vs COUNT(email)](images/04-count-kolom-null.png)

---

## Jebakan #5 — Filter "selain cancelled" ikut menghitung data aneh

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

![Sebaran status sebelum SUM](images/05-filter-negatif-status.png)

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
