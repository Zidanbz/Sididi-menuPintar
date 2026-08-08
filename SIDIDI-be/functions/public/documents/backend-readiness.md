# Backend Readiness SIDIDI

Status: Functions, Firestore, dan Storage telah dideploy pada 6 Juni 2026.

## Fitur Backend Tersedia

- Firebase Auth token verification dan role `responden`/`admin`.
- Baseline, profil, dan home summary responden.
- Master makanan dan catatan makanan harian.
- Histori tekanan darah dan berat badan.
- CRUD resep, rekomendasi, dan artikel edukasi.
- Dashboard summary, daftar/detail responden, statistik, aktivitas, compliance,
  follow-up indicator, filter, pagination, dan export CSV.
- Signed URL upload gambar Firebase Storage.
- Seed makanan dan bootstrap admin.
- Request ID, CORS config, body limit, error mapping, Firestore rules, dan Storage rules.

## Pemeriksaan Sebelum Deploy

```bash
npm install
npm test -- --runInBand
npm run check
npm audit --omit=dev
```

## Setup Data

```bash
npm run seed:foods
npm run seed:resep
npm run bootstrap-admin -- admin@example.com "Nama Admin"
```

`npm run seed:resep` juga menambahkan rekomendasi 7 hari dari
`resep/Tambahan Menu 7 hari.docx` ke collection `recommendations`.

Jika akun Firebase Authentication belum ada, tambahkan password sebagai argumen
terakhir agar script membuat akun sekaligus.

Tooling setup data mengubah Firestore project aktif. Jalankan hanya setelah memastikan
credential dan project ID mengarah ke project yang benar.

## Catatan Tersisa

- Firebase Emulator integration test tersedia melalui `npm run test:emulator` dan
  memerlukan Java 21+.
- Dependency audit masih memiliki temuan moderate transitif Firebase/Google Cloud;
  mitigasi dicatat di `security-notes.md`.
- Firebase Storage bucket regional `sididi-menupintar.firebasestorage.app` aktif
  dan menolak akses langsung client; upload menggunakan endpoint admin signed URL.

Verifikasi terakhir:

- 28 unit/route test dan 4 Firebase Emulator integration test lulus.
- Syntax check seluruh file JavaScript lulus.
- Konfigurasi JSON valid.
- Tidak ada vulnerability high atau critical pada production dependency.
- Function production revision `sididiapi-00002-pog` aktif.
- Seed awal tersedia untuk 7 master makanan demo, 1.146 komposisi pangan dari Excel,
  48 menu siklus 8 hari dari Excel, dan 12 resep dari DOCX.
