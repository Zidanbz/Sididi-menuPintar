# API Contract SIDIDI Backend

Base path:

```text
/api/v1
```

Response sukses:

```json
{
  "success": true,
  "message": "Berhasil",
  "data": {}
}
```

Response gagal:

```json
{
  "success": false,
  "message": "Terjadi kesalahan"
}
```

## Authentication

Endpoint protected wajib mengirim Firebase ID token:

```http
Authorization: Bearer <firebase_id_token>
```

Firebase Authentication tetap menjadi sumber login/register akun. Backend SIDIDI menerima token Firebase untuk membuat profil penelitian, membaca profil, dan melengkapi baseline.

## GET /health

Status:

```text
Public
```

Tujuan:

- Health check backend.

Response:

```json
{
  "success": true,
  "message": "Backend SIDIDI aktif",
  "data": {
    "service": "sididi-be",
    "status": "ok"
  }
}
```

## POST /auth/register

Status:

```text
Protected
```

Tujuan:

- Membuat dokumen profil user di collection `users` setelah akun dibuat di Firebase Authentication.
- Role default adalah `responden`.
- Admin tidak dibuat melalui self-registration; admin harus ditentukan melalui proses pengelolaan terpisah.

Request body:

```json
{
  "fullName": "Sari Aminah",
  "phoneNumber": "081234567890"
}
```

Validation:

- `fullName` wajib diisi minimal 2 karakter.
- `phoneNumber` opsional.
- Firebase ID token wajib memiliki email.

Response success:

```json
{
  "success": true,
  "message": "Registrasi profil berhasil",
  "data": {
    "user": {}
  }
}
```

## POST /auth/login

Status:

```text
Protected
```

Tujuan:

- Memverifikasi Firebase ID token.
- Memperbarui `lastLoginAt` pada dokumen user.
- Mengembalikan profil user.

Request body:

```json
{}
```

Response success:

```json
{
  "success": true,
  "message": "Login berhasil",
  "data": {
    "user": {}
  }
}
```

Response jika profil belum dibuat:

```json
{
  "success": false,
  "message": "Profil user belum terdaftar"
}
```

## GET /auth/me

Status:

```text
Protected
```

Tujuan:

- Mengambil profil user yang sedang login.

Response success:

```json
{
  "success": true,
  "message": "Berhasil mengambil profil",
  "data": {
    "user": {}
  }
}
```

## PUT /users/me/baseline

Status:

```text
Protected
```

Tujuan:

- Melengkapi baseline penelitian responden.
- Setelah baseline lengkap, `baselineCompleted` menjadi `true`.
- Endpoint ini hanya untuk role `responden`.

Request body:

```json
{
  "age": 45,
  "heightCm": 155,
  "baselineWeightKg": 62,
  "baselineSystolic": 130,
  "baselineDiastolic": 85
}
```

Validation:

- `age`: 35-60.
- `heightCm`: 120-200.
- `baselineWeightKg`: 30-200.
- `baselineSystolic`: 70-250.
- `baselineDiastolic`: 40-160.
- `baselineSystolic` harus lebih besar dari `baselineDiastolic`.

Response success:

```json
{
  "success": true,
  "message": "Baseline penelitian berhasil dilengkapi",
  "data": {
    "user": {}
  }
}
```

## PUT /users/me/profile

Status: `Protected`, khusus role `responden`.

Memperbarui profil responden yang digunakan aplikasi mobile dan dashboard web.

Request body:

```json
{
  "fullName": "Sari Aminah",
  "age": 45,
  "heightCm": 155
}
```

Validation:

- `fullName` minimal 2 karakter.
- `age`: 35-60.
- `heightCm`: 120-200.

## Data Responden

Semua endpoint write dan histori berikut berstatus protected. Data selalu dibatasi
ke UID dari Firebase ID token.

### GET /foods

Mengambil master makanan aktif untuk pencarian di mobile.

### GET /daily-food-logs?date=YYYY-MM-DD

Mengambil catatan makanan milik responden. Filter `date` bersifat opsional.

### POST /daily-food-logs

Membuat catatan makanan. `mealCategory` wajib salah satu dari `sarapan`,
`makan_siang`, `makan_malam`, atau `camilan`. Backend menghitung ulang `totals`
dari snapshot makanan dan porsi.

### PUT /daily-food-logs/:id

Memperbarui catatan makanan milik responden.

### DELETE /daily-food-logs/:id

Menghapus catatan makanan milik responden.

### GET dan POST /blood-pressures

Mengambil histori atau menyimpan tekanan darah. Sistolik wajib lebih besar dari
diastolik.

### GET dan POST /weight-logs

Mengambil histori atau menyimpan berat badan.

## Admin Web

Endpoint berikut protected dan hanya menerima user Firestore dengan `role: admin`.

- `GET /admin/dashboard-summary` - Agregasi awal dashboard.
- `GET /admin/respondents` - Daftar responden.
- `GET /admin/respondents/:uid` - Profil dan histori kesehatan responden.
- `PATCH /admin/users/:uid/access` - Mengubah role atau status aktif user.
- `GET /admin/statistics?startDate=&endDate=` - Statistik penelitian per periode.
- `POST /admin/compliance/recalculate?startDate=&endDate=` - Menghitung dan menyimpan skor kepatuhan.
- `GET /admin/activities?startDate=&endDate=` - Log aktivitas responden.
- `GET /admin/export?startDate=&endDate=` - Export ringkasan kepatuhan CSV.
- `POST /admin/uploads/signed-url` - Membuat signed URL upload gambar 15 menit.

Admin pertama dapat disiapkan dengan membuat akun Firebase Authentication lalu
membuat dokumen `users/{uid}` dengan `role: admin` dan `isActive: true`.

## Master Makanan

- `GET /foods` - Public, mengambil master makanan aktif.
- `POST /foods` - Admin, membuat master makanan.
- `PUT /foods/:id` - Admin, memperbarui master makanan.
- `DELETE /foods/:id` - Admin, menonaktifkan master makanan.

Kategori makanan: `makanan_pokok`, `lauk`, `sayur`, `buah`, `minuman`, dan
`camilan`.

Seed `npm run seed:resep` menambahkan master makanan dari
`resep/Tabel komposisi pangan.xlsx`. Response `GET /foods` dapat menyertakan field
nutrisi opsional seperti `proteinGram`, `fatGram`, `carbohydrateGram`,
`fiberGram`, `potassiumMg`, dan metadata sumber `sourceCode`, `sourceName`,
serta `sourceCategory`.

## Rekomendasi

- `GET /recommendations` - Public, mengambil rekomendasi aktif pada masa berlaku.
- `POST /recommendations` - Admin, membuat rekomendasi.
- `PUT /recommendations/:id` - Admin, memperbarui rekomendasi.
- `DELETE /recommendations/:id` - Admin, menonaktifkan rekomendasi.

Seed `npm run seed:resep` menambahkan 7 rekomendasi menu hipertensi dari
`resep/Tambahan Menu 7 hari.docx`. Setiap dokumen berisi ringkasan harian di
`description` dan detail sarapan, makan siang, makan malam, belanja, serta
catatan rendah garam di `items`.

## Edukasi

- `GET /educations?category=` - Public, mengambil artikel terbit.
- `GET /educations/:id` - Public, mengambil detail artikel terbit.
- `POST /educations` - Admin, membuat artikel.
- `PUT /educations/:id` - Admin, memperbarui artikel.
- `DELETE /educations/:id` - Admin, menonaktifkan publikasi artikel.

## Home Summary

`GET /users/me/home-summary?date=YYYY-MM-DD` mengembalikan total nutrisi harian,
catatan makanan, tekanan darah dan berat badan terakhir, rekomendasi, serta artikel
edukasi untuk responden aktif.

## Recipes

Collection resep menggunakan `imageUrl` sebagai URL gambar publik. Dashboard admin
nantinya mengunggah gambar ke Firebase Storage, lalu mengirim URL hasil upload pada
request create/update resep.

### GET /recipes

Status: Public

Mengambil seluruh resep aktif.

Seed `npm run seed:resep` juga menambahkan 48 menu dari
`resep/REVISI SIKLUS MENU 8 HARI.xlsx`. Resep hasil seed memiliki komponen menu di
`ingredients`, metadata `cycleDay`, `cycleMeal`, `servingTime`, dan gambar dari
aset seed resep yang sudah ada.

Seed yang sama menambahkan 12 resep dari `resep/gambar dan resep.docx` dengan
gambar hasil ekstraksi dokumen, metadata `sourceName`, dan `sourceReferences`
untuk resep yang detailnya dilengkapi dari referensi internet. Menu DOCX diberi
`cycleDay: 9` agar tampil sebagai Hari 9 setelah siklus menu 8 hari.

### GET /recipes/:id

Status: Public

Mengambil detail satu resep aktif.

### POST /recipes

Status: Protected, role admin

Request body:

```json
{
  "title": "Ikan pallumara + tumis kangkung",
  "description": "Menu ikan kuah kuning dan sayur tinggi kalium.",
  "imageUrl": "https://storage.googleapis.com/example/recipe.jpg",
  "tags": ["rendah garam", "tinggi kalium"],
  "mealCategories": ["makan_siang", "makan_malam"],
  "ingredients": ["ikan segar", "kangkung", "tomat", "jeruk nipis"],
  "instructions": ["Rebus ikan dengan bumbu.", "Tumis kangkung sebentar."],
  "caloriesKcal": 275,
  "sodiumMg": 420,
  "sugarGram": 3
}
```

### PUT /recipes/:id

Status: Protected, role admin

Mengubah resep dan/atau `imageUrl`.

### DELETE /recipes/:id

Status: Protected, role admin

Soft delete dengan mengubah `isActive` menjadi `false`.
