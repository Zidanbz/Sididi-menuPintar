# AGENT.md

Dokumen ini adalah sumber aturan utama untuk pengembangan project SIDIDI.

## Golden Rule

Seluruh project harus dapat dipahami hanya dengan membaca:

1. AGENT.md
2. summarize.md

Jika informasi penting hanya ada di percakapan dan belum ada di summarize.md, AI wajib menambahkannya ke summarize.md.

## Context Loading Rules

Sebelum melakukan pekerjaan development:

1. Baca AGENT.md
2. Baca summarize.md
3. Analisis task terbaru
4. Identifikasi folder yang terdampak
5. Mulai development

Jangan membuat asumsi untuk struktur database, API endpoint, nama folder, nama fitur, requirement, atau alur bisnis jika tidak tersedia di AGENT.md atau summarize.md.

## Resume Project Rules

Jika user meminta lanjut, resume, cek progress, atau task berikutnya, AI wajib membaca AGENT.md dan summarize.md, lalu menjelaskan:

1. Kondisi project saat ini
2. Fitur yang sudah selesai
3. Fitur yang sedang dikerjakan
4. Rekomendasi task berikutnya

## Project Overview

SIDIDI adalah sistem monitoring hipertensi berbasis Mobile App dan Web Dashboard untuk mendukung penelitian kesehatan masyarakat.

Target responden:

- Ibu usia 35-60 tahun
- Responden penelitian

Target admin:

- Dosen
- Peneliti
- Tenaga kesehatan

Tujuan utama:

- Monitoring pola makan
- Monitoring konsumsi natrium
- Monitoring konsumsi gula
- Monitoring kalori
- Monitoring berat badan
- Monitoring tekanan darah
- Edukasi kesehatan
- Monitoring kepatuhan responden
- Dashboard penelitian

## Business Rules

### First Login Flow

User wajib mengisi data baseline penelitian setelah registrasi.

Data baseline:

- Umur
- Tinggi badan
- Berat badan awal
- Tekanan darah awal

User tidak dapat masuk ke beranda sebelum data baseline lengkap.

Flow:

```text
Registrasi
Login
Lengkapi Data Awal Penelitian
Beranda
```

### Daily Activity Rules

User melakukan pencatatan harian untuk:

- Sarapan
- Makan Siang
- Makan Malam
- Camilan (opsional)

Kategori yang diperbolehkan:

```text
sarapan
makan_siang
makan_malam
camilan
```

### Blood Pressure Rules

Tekanan darah bukan data harian dan tidak boleh diwajibkan setiap hari. Tekanan darah diperbarui ketika user melakukan pengukuran.

Beranda wajib menampilkan tekanan darah terakhir dengan format:

```text
Tekanan Darah Terakhir
130 / 85 mmHg
Diinput 12 hari yang lalu
```

Sistem boleh memberikan reminder berkala, misalnya setelah 14 hari sejak pengukuran terakhir.

### Weight Rules

Berat badan tidak wajib diisi setiap hari. Disarankan mingguan atau saat ada perubahan berat badan.

### Home Screen Rules

Beranda wajib menampilkan:

- Sapaan pengguna
- Progress natrium
- Progress gula
- Progress kalori
- Menu rekomendasi harian
- Tips kesehatan
- Kartu tekanan darah terakhir

### Daily Notes Rules

Catatan harian wajib memiliki:

- Sarapan
- Makan Siang
- Makan Malam
- Camilan

Setiap kategori dapat memiliki banyak makanan. Setiap makanan wajib menyimpan snapshot:

- Nama makanan
- Kalori
- Natrium
- Gula
- Porsi

Snapshot diperlukan agar histori tidak berubah ketika data master diperbarui.

### Report Rules

Laporan wajib menampilkan:

- Grafik tekanan darah
- Grafik berat badan
- Grafik natrium
- Grafik kalori
- Grafik gula

### Admin Dashboard Rules

Dashboard admin wajib fokus pada penelitian.

Dashboard menampilkan:

- Total responden
- Responden aktif
- Rata-rata tekanan darah
- Rata-rata natrium
- Rata-rata gula
- Tingkat kepatuhan responden

Admin dapat:

- Melihat detail responden
- Melihat grafik per responden
- Mengelola data makanan
- Mengelola menu rekomendasi
- Mengelola artikel edukasi
- Export data penelitian

### Research Rules

Prioritaskan:

- Kemudahan penggunaan
- Kepatuhan responden
- Kualitas data penelitian

Hindari fitur yang tidak mendukung penelitian secara langsung:

- AI Recommendation
- Food Recognition Camera
- Chat Dokter
- Video Call
- Machine Learning Prediction
- Integrasi Smartwatch

## Tech Stack

Mobile application:

- Flutter
- Provider
- Feature First Architecture

Backend:

- Express.js
- JavaScript
- Clean Architecture
- Firebase Authentication

Database and platform:

- Firebase Firestore
- Firebase Storage
- Firebase Cloud Messaging (FCM)

Web dashboard:

- Next.js
- Tailwind CSS
- Recharts

## Folder Structure Rules

Struktur project SIDIDI:

```text
SIDIDI/
├── SIDIDI-fe/
│   ├── lib/
│   ├── assets/
│   ├── test/
│   └── pubspec.yaml
├── SIDIDI-be/
│   └── functions/
│       ├── public/
│       │   ├── documents/
│       │   ├── images/
│       │   ├── javascripts/
│       │   │   ├── config/
│       │   │   ├── DTO/response/
│       │   │   ├── entity/
│       │   │   ├── helper/
│       │   │   ├── middleware/
│       │   │   ├── repo/
│       │   │   ├── service/
│       │   │   └── util/
│       │   └── stylesheets/
│       ├── routes/
│       ├── views/
│       ├── app.js
│       ├── firestore.indexes.json
│       ├── index.js
│       ├── jest.config.js
│       └── package.json
├── SIDIDI-web/
│   ├── app/
│   ├── components/
│   ├── services/
│   ├── hooks/
│   ├── types/
│   └── public/
├── AGENT.md
├── summarize.md
└── README.md
```

Jangan membuat struktur folder baru tanpa alasan yang jelas.

## Firebase Rules

Gunakan Firestore sebagai database utama.

Collection utama:

```text
users
foods
daily_food_logs
blood_pressures
weight_logs
recommendations
educations
compliance_scores
```

Hindari nested collection yang tidak diperlukan. Gunakan snapshot data untuk histori.

## API Rules

Semua endpoint wajib menggunakan prefix:

```text
/api/v1
```

Contoh endpoint:

```text
/api/v1/auth/login
/api/v1/auth/register
/api/v1/foods
/api/v1/blood-pressures
/api/v1/recommendations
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

## Environment Rules

Backend hanya menggunakan environment yang benar-benar diperlukan.

Contoh:

```env
GOOGLE_APPLICATION_CREDENTIALS=
FIREBASE_PROJECT_ID=
PORT=
```

Jangan menambahkan environment variable tanpa alasan yang jelas.

## UI/UX Rules

### Mobile App

Target mobile adalah ibu usia 35-60 tahun.

Desain harus:

- Premium Wellness App
- Modern Healthcare
- Friendly
- Mudah digunakan
- Font besar
- Card besar
- Tombol besar
- Banyak whitespace
- Bahasa Indonesia
- Warna bertema kesehatan

Inspirasi:

- Samsung Health
- Google Fit
- MyFitnessPal
- Flo
- Calm

Hindari:

- Neobrutalism ekstrem
- Dark mode sebagai default
- Tampilan rumah sakit
- UI terlalu teknis

### Web Dashboard

Target web dashboard adalah dosen, peneliti, dan tenaga kesehatan.

Desain harus:

- Modern SaaS
- Data-centric
- Clean Analytics
- Responsive
- Profesional

Inspirasi:

- Stripe Dashboard
- Linear
- Notion
- Metabase

Hindari:

- Template bootstrap lama
- Dashboard terlalu ramai
- Warna berlebihan

## Design References

Referensi desain tersedia di folder ref:

- ref/app untuk mobile app
- ref/web untuk web dashboard

## Coding Rules

Selalu gunakan:

- Clean Code
- Reusable component
- Modular structure
- Separation of concerns
- Consistent naming convention

Hindari:

- Hardcoded value tanpa alasan jelas
- Duplicate code
- Business logic di UI layer
- Query Firestore langsung dari Flutter Widget

## Documentation Rules

Setiap fitur baru wajib memiliki dokumentasi minimal:

1. Tujuan fitur
2. File yang dibuat
3. File yang diubah
4. Endpoint baru
5. Database yang digunakan
6. Catatan implementasi

Seluruh perubahan wajib dicatat pada summarize.md.

## Definition of Done

Sebuah task dianggap selesai jika:

- Requirement terpenuhi
- Kode berhasil dibuat
- Struktur project tetap konsisten
- summarize.md diperbarui
- Dokumentasi diperbarui
- Tidak ada error yang diketahui

Jika summarize.md belum diperbarui, task dianggap belum selesai.

## Final Goal

Membangun aplikasi monitoring hipertensi yang:

- Mudah digunakan oleh ibu-ibu Indonesia
- Mendukung penelitian dosen
- Memiliki dashboard analitik yang kuat
- Mudah dikembangkan
- Siap digunakan untuk 100-200 responden
- Memiliki dokumentasi lengkap
- Dapat dilanjutkan oleh AI Agent manapun hanya dengan membaca AGENT.md dan summarize.md
