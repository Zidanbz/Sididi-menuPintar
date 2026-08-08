# SIDIDI

SIDIDI adalah sistem monitoring hipertensi berbasis Mobile App dan Web Dashboard untuk mendukung penelitian kesehatan masyarakat.

## Struktur Project

```text
SIDIDI/
├── SIDIDI-fe/   # Flutter mobile app
├── SIDIDI-be/   # Express.js backend API
├── SIDIDI-web/  # Next.js web dashboard
├── ref/         # Referensi desain mobile dan web
├── AGENT.md
└── summarize.md
```

## Komponen

- `SIDIDI-fe`: aplikasi mobile untuk responden ibu usia 35-60 tahun.
- `SIDIDI-be`: backend API dengan prefix `/api/v1`.
- `SIDIDI-web`: dashboard penelitian untuk dosen, peneliti, dan tenaga kesehatan.

## Menjalankan Backend

```bash
cd SIDIDI-be/functions
npm install
npm run dev
```

Health check:

```text
GET /api/v1/health
```

Backend production Firebase Functions:

```text
https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1
```

Dokumentasi deploy:

```text
SIDIDI-be/functions/public/documents/firebase-functions-deploy.md
```

Schema Firestore awal:

```text
SIDIDI-be/functions/public/documents/firestore-schema.md
```

Kontrak API backend:

```text
SIDIDI-be/functions/public/documents/api-contract.md
```

Struktur backend mengikuti pola `functions`:

```text
SIDIDI-be/
└── functions/
    ├── public/
    │   ├── documents/
    │   ├── images/
    │   ├── javascripts/
    │   │   ├── config/
    │   │   ├── DTO/response/
    │   │   ├── entity/
    │   │   ├── helper/
    │   │   ├── middleware/
    │   │   ├── repo/
    │   │   ├── service/
    │   │   └── util/
    │   └── stylesheets/
    ├── routes/
    ├── views/
    ├── app.js
    └── index.js
```

## Menjalankan Web Dashboard

```bash
cd SIDIDI-web
npm install
npm run dev
```

## Menjalankan Mobile App

```bash
cd SIDIDI-fe
flutter pub get
flutter run
```

Secara default mobile app langsung memakai backend production Firebase Functions:

```text
https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1
```

Jika perlu override ke backend lokal:

```bash
flutter run --dart-define=SIDIDI_API_BASE_URL=http://10.0.2.2:4000/api/v1
```

Catatan mobile auth:

- UI login, registrasi, baseline onboarding, dan guard baseline sudah tersedia.
- Firebase Flutter sudah memakai `lib/firebase_options.dart`.
- Jika Firebase gagal initialize pada platform yang belum dikonfigurasi, app fallback ke mode demo lokal agar flow tetap bisa diuji.
- Android package/application id: `id.sididi.app`.
- Untuk mode live production, cukup jalankan `flutter run`.

## Catatan Development

- Baca `AGENT.md` dan `summarize.md` sebelum development.
- Seluruh perubahan fitur wajib dicatat di `summarize.md`.
- Jika dev server dinyalakan untuk uji coba, matikan kembali setelah selesai.
