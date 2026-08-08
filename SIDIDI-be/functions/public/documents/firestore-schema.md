# Firestore Schema SIDIDI

Dokumen ini adalah schema awal Firestore untuk SIDIDI. Semua collection berada di root Firestore dan tidak menggunakan nested collection kecuali ada kebutuhan teknis yang disetujui kemudian.

## General Rules

- Timestamp menggunakan Firestore Timestamp.
- ID user menggunakan Firebase Authentication UID.
- Histori makanan wajib menyimpan snapshot nutrisi agar tidak berubah ketika master makanan diperbarui.
- Field `createdAt` dan `updatedAt` wajib ada pada data yang dapat dibuat atau diubah user/admin.
- Soft delete menggunakan `isActive: false` untuk master data seperti makanan, rekomendasi, dan artikel edukasi.

## Collection: users

Document ID:

```text
{firebaseUid}
```

Tujuan:

- Menyimpan profil responden dan admin.
- Menyimpan baseline awal penelitian untuk menentukan apakah user boleh masuk beranda.

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| uid | string | yes | Sama dengan Firebase Auth UID. |
| role | string | yes | Enum: `responden`, `admin`. |
| fullName | string | yes | Nama lengkap user. |
| email | string | yes | Email dari Firebase Auth. |
| phoneNumber | string/null | no | Nomor telepon jika tersedia. |
| age | number/null | for responden | Umur responden, target 35-60 tahun. |
| heightCm | number/null | for responden | Tinggi badan baseline. |
| baselineWeightKg | number/null | for responden | Berat badan awal. |
| baselineSystolic | number/null | for responden | Tekanan darah sistolik awal. |
| baselineDiastolic | number/null | for responden | Tekanan darah diastolik awal. |
| baselineCompleted | boolean | yes | `true` jika baseline lengkap. |
| baselineCompletedAt | timestamp/null | no | Waktu baseline selesai. |
| isActive | boolean | yes | Status aktif dalam penelitian. |
| createdAt | timestamp | yes | Waktu dokumen dibuat. |
| updatedAt | timestamp | yes | Waktu dokumen terakhir diubah. |
| lastLoginAt | timestamp/null | no | Waktu login terakhir. |

Index awal:

- `role ASC, isActive ASC`
- `role ASC, baselineCompleted ASC`

## Collection: foods

Document ID:

```text
autoId
```

Tujuan:

- Master data makanan yang dikelola admin/peneliti.

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| name | string | yes | Nama makanan. |
| category | string | yes | Kategori makanan, misalnya `makanan_pokok`, `lauk`, `sayur`, `buah`, `minuman`, `camilan`. |
| servingLabel | string | yes | Label porsi, misalnya `1 porsi`, `1 mangkuk`, `100 gram`. |
| servingSize | number | yes | Angka porsi standar. |
| servingUnit | string | yes | Unit porsi, misalnya `gram`, `porsi`, `ml`. |
| caloriesKcal | number | yes | Kalori per porsi standar. |
| sodiumMg | number | yes | Natrium per porsi standar. |
| sugarGram | number | yes | Gula per porsi standar. |
| sourceCode | string/null | no | Kode bahan dari sumber komposisi pangan, jika berasal dari seed Excel. |
| sourceName | string/null | no | Nama sumber data komposisi pangan. |
| sourceCategory | string/null | no | Kelompok bahan asli dari tabel komposisi pangan. |
| waterGram | number/null | no | Air per 100 gram BDD. |
| proteinGram | number/null | no | Protein per 100 gram BDD. |
| fatGram | number/null | no | Lemak per 100 gram BDD. |
| carbohydrateGram | number/null | no | Karbohidrat per 100 gram BDD. |
| fiberGram | number/null | no | Serat per 100 gram BDD. |
| ashGram | number/null | no | Abu per 100 gram BDD. |
| calciumMg | number/null | no | Kalsium per 100 gram BDD. |
| phosphorusMg | number/null | no | Fosfor per 100 gram BDD. |
| ironMg | number/null | no | Besi per 100 gram BDD. |
| potassiumMg | number/null | no | Kalium per 100 gram BDD. |
| copperMg | number/null | no | Tembaga per 100 gram BDD. |
| isActive | boolean | yes | Master data aktif/nonaktif. |
| createdBy | string/null | no | UID admin pembuat. |
| createdAt | timestamp | yes | Waktu dokumen dibuat. |
| updatedAt | timestamp | yes | Waktu dokumen terakhir diubah. |

Catatan seed Excel: `seed-food-composition.json` berasal dari `resep/Tabel komposisi pangan.xlsx`.
Karena tabel sumber tidak memiliki kolom gula sederhana, `sugarGram` diisi `0` dan kolom
karbohidrat disimpan sebagai `carbohydrateGram`.

Index awal:

- `isActive ASC, name ASC`
- `category ASC, isActive ASC`

## Collection: daily_food_logs

Document ID:

```text
autoId
```

Tujuan:

- Menyimpan catatan makanan responden berdasarkan tanggal dan kategori waktu makan.

Business key:

```text
userId + logDate + mealCategory
```

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| userId | string | yes | Firebase UID responden. |
| logDate | string | yes | Format `YYYY-MM-DD`, mengikuti tanggal lokal user. |
| mealCategory | string | yes | Enum: `sarapan`, `makan_siang`, `makan_malam`, `camilan`. |
| foods | array<object> | yes | Daftar makanan snapshot. |
| totals | object | yes | Total nutrisi dalam kategori makan ini. |
| notes | string/null | no | Catatan responden. |
| createdAt | timestamp | yes | Waktu dokumen dibuat. |
| updatedAt | timestamp | yes | Waktu dokumen terakhir diubah. |

Food snapshot object:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| foodId | string/null | no | ID master makanan jika berasal dari `foods`. |
| foodName | string | yes | Snapshot nama makanan. |
| portion | number | yes | Jumlah porsi yang dimakan. |
| servingLabel | string | yes | Snapshot label porsi. |
| caloriesKcal | number | yes | Snapshot kalori untuk porsi yang dimakan. |
| sodiumMg | number | yes | Snapshot natrium untuk porsi yang dimakan. |
| sugarGram | number | yes | Snapshot gula untuk porsi yang dimakan. |

Totals object:

| Field | Type | Required |
| --- | --- | --- |
| caloriesKcal | number | yes |
| sodiumMg | number | yes |
| sugarGram | number | yes |

Index awal:

- `userId ASC, logDate DESC`
- `userId ASC, logDate DESC, mealCategory ASC`

## Collection: blood_pressures

Document ID:

```text
autoId
```

Tujuan:

- Menyimpan histori tekanan darah responden.
- Tekanan darah bukan data harian wajib; data dibuat saat responden melakukan pengukuran.

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| userId | string | yes | Firebase UID responden. |
| systolic | number | yes | Tekanan darah sistolik. |
| diastolic | number | yes | Tekanan darah diastolik. |
| pulseBpm | number/null | no | Denyut nadi jika tersedia. |
| measuredAt | timestamp | yes | Waktu pengukuran. |
| measuredDate | string | yes | Format `YYYY-MM-DD` untuk filter tanggal. |
| notes | string/null | no | Catatan responden/admin. |
| createdAt | timestamp | yes | Waktu dokumen dibuat. |
| updatedAt | timestamp | yes | Waktu dokumen terakhir diubah. |

Index awal:

- `userId ASC, measuredAt DESC`
- `measuredDate DESC`

## Collection: weight_logs

Document ID:

```text
autoId
```

Tujuan:

- Menyimpan histori berat badan responden.
- Berat badan tidak wajib harian, disarankan mingguan atau ketika ada perubahan.

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| userId | string | yes | Firebase UID responden. |
| weightKg | number | yes | Berat badan dalam kilogram. |
| measuredAt | timestamp | yes | Waktu pengukuran. |
| measuredDate | string | yes | Format `YYYY-MM-DD` untuk filter tanggal. |
| notes | string/null | no | Catatan responden/admin. |
| createdAt | timestamp | yes | Waktu dokumen dibuat. |
| updatedAt | timestamp | yes | Waktu dokumen terakhir diubah. |

Index awal:

- `userId ASC, measuredAt DESC`
- `measuredDate DESC`

## Collection: recipes

Document ID:

```text
autoId
```

Tujuan:

- Menyimpan resep/menu sehat yang dikelola admin.
- Gambar resep diunggah ke Firebase Storage dan URL publiknya disimpan pada `imageUrl`.

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| title | string | yes | Nama menu/resep. |
| description | string | yes | Deskripsi singkat yang tampil di kartu resep. |
| imageUrl | string | yes | URL gambar dari Firebase Storage/CDN. |
| tags | array<string> | no | Contoh: `rendah garam`, `tinggi kalium`. |
| mealCategories | array<string> | no | Waktu makan yang sesuai. |
| ingredients | array<string> | yes | Daftar bahan. |
| instructions | array<string> | yes | Langkah memasak. |
| caloriesKcal | number | yes | Estimasi kalori per porsi. |
| sodiumMg | number | yes | Estimasi natrium per porsi. |
| sugarGram | number | yes | Estimasi gula per porsi. |
| cycleDay | number/null | no | Hari ke-1 sampai ke-8 jika berasal dari siklus menu Excel. |
| cycleMeal | string/null | no | Label waktu makan dari siklus menu Excel. |
| servingTime | string/null | no | Jam penyajian dari siklus menu Excel. |
| sourceName | string/null | no | Nama file sumber seed jika berasal dari Excel. |
| isActive | boolean | yes | Soft delete/publish state. |
| createdBy | string | yes | UID admin pembuat. |
| updatedBy | string/null | no | UID admin terakhir yang mengubah. |
| createdAt | timestamp | yes | Waktu dokumen dibuat. |
| updatedAt | timestamp | yes | Waktu dokumen terakhir diubah. |

Index awal:

- `isActive ASC`

## Collection: recommendations

Document ID:

```text
autoId
```

Tujuan:

- Menyimpan menu rekomendasi harian atau rekomendasi sehat yang dikelola admin.

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| title | string | yes | Judul rekomendasi. |
| description | string | yes | Deskripsi singkat. |
| mealCategory | string/null | no | Salah satu meal category jika rekomendasi terkait waktu makan. |
| items | array<object> | no | Daftar item makanan/rekomendasi. |
| isActive | boolean | yes | Status aktif. |
| validFrom | timestamp/null | no | Tanggal mulai rekomendasi. |
| validTo | timestamp/null | no | Tanggal akhir rekomendasi. |
| createdBy | string/null | no | UID admin pembuat. |
| createdAt | timestamp | yes | Waktu dokumen dibuat. |
| updatedAt | timestamp | yes | Waktu dokumen terakhir diubah. |

Catatan seed: `npm run seed:resep` menambahkan rekomendasi menu hipertensi 7 hari
dari `resep/Tambahan Menu 7 hari.docx`.

Index awal:

- `isActive ASC, validFrom DESC`

## Collection: educations

Document ID:

```text
autoId
```

Tujuan:

- Menyimpan artikel edukasi kesehatan untuk responden.

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| title | string | yes | Judul artikel. |
| excerpt | string | yes | Ringkasan singkat. |
| content | string | yes | Konten artikel. |
| category | string | yes | Kategori edukasi. |
| imageUrl | string/null | no | URL gambar jika ada. |
| isPublished | boolean | yes | Status publikasi. |
| publishedAt | timestamp/null | no | Waktu publikasi. |
| createdBy | string/null | no | UID admin pembuat. |
| createdAt | timestamp | yes | Waktu dokumen dibuat. |
| updatedAt | timestamp | yes | Waktu dokumen terakhir diubah. |

Index awal:

- `isPublished ASC, publishedAt DESC`
- `category ASC, isPublished ASC`

## Collection: compliance_scores

Document ID:

```text
{userId}_{periodStart}_{periodEnd}
```

Tujuan:

- Menyimpan skor kepatuhan responden untuk dashboard penelitian.

Fields:

| Field | Type | Required | Notes |
| --- | --- | --- | --- |
| userId | string | yes | Firebase UID responden. |
| periodStart | string | yes | Format `YYYY-MM-DD`. |
| periodEnd | string | yes | Format `YYYY-MM-DD`. |
| foodLogDays | number | yes | Jumlah hari dengan catatan makanan. |
| expectedFoodLogDays | number | yes | Jumlah hari yang diharapkan dalam periode. |
| bloodPressureUpdated | boolean | yes | Apakah tekanan darah diperbarui dalam periode. |
| weightUpdated | boolean | yes | Apakah berat badan diperbarui dalam periode. |
| scorePercent | number | yes | Skor 0-100. |
| status | string | yes | Enum: `baik`, `perlu_perhatian`, `tidak_aktif`. |
| calculatedAt | timestamp | yes | Waktu perhitungan. |

Index awal:

- `periodStart ASC, periodEnd ASC, scorePercent DESC`
- `userId ASC, periodStart DESC`

## API Implementation Notes

- Endpoint write wajib memvalidasi field required dan enum.
- Endpoint daily food logs wajib menghitung ulang `totals` dari `foods`.
- Endpoint home summary mengambil:
  - tekanan darah terakhir dari `blood_pressures`
  - total harian dari `daily_food_logs`
  - rekomendasi aktif dari `recommendations`
  - tips aktif dari `educations`
- Dashboard admin mengambil agregasi dari `users`, `blood_pressures`, `daily_food_logs`, `weight_logs`, dan `compliance_scores`.
