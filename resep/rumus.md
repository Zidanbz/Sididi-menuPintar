# sididi_nutrition_target.md

## Sumber Data

Permenkes RI Nomor 28 Tahun 2019 tentang Angka Kecukupan Gizi (AKG).

---

# Target Nutrisi Pengguna SIDIDI

SIDIDI menggunakan target nutrisi berdasarkan kelompok umur perempuan Indonesia.

## Perempuan 30-49 Tahun

```json
{
  "calories": 2150,
  "protein": 60,
  "fat": 60,
  "carbohydrate": 340,
  "fiber": 30,
  "water": 2350,
  "potassium": 4700,
  "sodium": 1500
}
```

## Perempuan 50-64 Tahun

```json
{
  "calories": 1800,
  "protein": 60,
  "fat": 50,
  "carbohydrate": 280,
  "fiber": 25,
  "water": 2350,
  "potassium": 4700,
  "sodium": 1400
}
```

## Perempuan 65-80 Tahun

```json
{
  "calories": 1550,
  "protein": 58,
  "fat": 45,
  "carbohydrate": 230,
  "fiber": 22,
  "water": 1550,
  "potassium": 4700,
  "sodium": 1200
}
```

---

# Data Yang Ditampilkan Pada Halaman Perkembangan

## 1. Kalori

Menampilkan:

* Kalori saat ini
* Target kalori harian
* Persentase pencapaian

Contoh:

```json
{
  "current": 850,
  "target": 1800,
  "percentage": 47
}
```

---

## 2. Garam (Natrium)

Menampilkan:

* Natrium saat ini (mg)
* Target natrium harian (mg)
* Persentase pencapaian

Contoh:

```json
{
  "current": 700,
  "target": 1400,
  "percentage": 50
}
```

Status:

* Hijau : ≤ 80%
* Kuning : 81%-100%
* Merah : >100%

---

## 3. Gula

Menampilkan:

* Total gula yang dikonsumsi

Target SIDIDI:

```json
{
  "target": 50
}
```

Status:

* Hijau : ≤ 50 g
* Merah : > 50 g

---

## 4. Nutrisi

Menampilkan ringkasan:

```json
{
  "protein": 35,
  "carbohydrate": 120,
  "fat": 25,
  "fiber": 12,
  "potassium": 2000
}
```

---

# Prioritas Evaluasi SIDIDI

Urutan prioritas:

1. Natrium
2. Kalium
3. Kalori
4. Serat
5. Protein
6. Karbohidrat
7. Lemak

---

# Aturan Penilaian Harian

## Sangat Baik

```text
Natrium ≤ target
Kalori 90%-110%
Kalium ≥ 80%
```

## Cukup

```text
Natrium ≤ target
Kalori 70%-89%
Kalium ≥ 60%
```

## Perlu Perbaikan

```text
Natrium > target
atau
Kalium < 60%
atau
Kalori < 70%
```

---

# Saran Otomatis

Jika natrium tinggi:

```text
Kurangi makanan asin dan makanan kemasan.
```

Jika kalium rendah:

```text
Tambahkan pisang, bayam, alpukat, dan kentang rebus.
```

Jika kalori rendah:

```text
Tambahkan sumber karbohidrat kompleks seperti ubi atau oatmeal.
```

Jika serat rendah:

```text
Tambahkan sayur dan buah pada setiap waktu makan.
```
