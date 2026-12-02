# Jebakan SQL #1 — CASE berhenti di WHEN pertama yang benar

**Bahasa:** Bahasa Indonesia · [English](README.en.md)

Data contoh & cara menyiapkannya: lihat [Persiapan](../README.md#persiapan). Di `psql` biasa, hapus awalan `sample_pg.public.`.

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

![Cek batas segmen di SQL Workspace](../images/01-case-urutan-when.png)

**Bonus: tombol AI Review.** Tempel query yang salah di editor, lalu klik **AI Review (Logic & Struktur)** di
toolbar (ikon checklist).

![Tombol AI Review di toolbar](../images/06-ai-review-tombol.png)

Di uji kami, poin pertama review-nya tepat: *"Kondisi dalam CASE terdapat kesalahan logika: urutan perbandingan
tidak benar"*, dengan saran segmen ≤50 / 51–500 / >500.

![Hasil AI Review](../images/07-ai-review-hasil.png)

Catatan jujur: sub-poin penjelasan di bawahnya ada yang keliru (menyebut nilai 51–500 "jatuh ke 'kecil'"),
dan jawaban AI bisa berbeda di tiap percobaan. Pakai AI Review sebagai alarm awal, lalu buktikan dengan query
pengecekan. AI ini berjalan di server Anda sendiri (on-premise), jadi query tidak dikirim ke layanan AI publik.

---

[Semua kasus](../README.md) · [Kasus #2 →](../02-not-in-null/README.md)

**Coba gratis, tanpa sales call:** https://alzizan.co.id/register

**Mau lihat dengan kasus tim Anda?** Minta demo, atau sesi in-house gratis *Big Data & AI Tech Update* di kantor
Anda: sales@alzizan.co.id
