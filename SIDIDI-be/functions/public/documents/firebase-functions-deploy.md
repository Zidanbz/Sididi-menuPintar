# Firebase Functions Deploy Guide

Backend SIDIDI dideploy sebagai HTTPS Firebase Function bernama:

```text
sididiApi
```

Region:

```text
asia-southeast2
```

Firebase project:

```text
sididi-menupintar
```

## Struktur Deploy

Root Firebase CLI berada di folder project utama:

```text
/home/zidan-bsa/Documents/SIDIDI
```

Konfigurasi deploy:

```text
firebase.json
.firebaserc
```

Source functions:

```text
SIDIDI-be/functions
```

## Command Deploy

Dari root project:

```bash
firebase deploy --only functions:sididi-be:sididiApi
```

Atau dari folder functions:

```bash
npm run deploy
```

Deploy rules dan index setelah review:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage
```

## URL API

Deploy production saat ini:

```text
https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi
```

Karena Express app tetap memakai prefix `/api/v1`, base URL mobile perlu diarahkan ke:

```text
https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1
```

Health check:

```text
https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1/health
```

## Catatan Secret

File berikut tidak boleh ikut deploy atau commit:

```text
SIDIDI-be/functions/.env
SIDIDI-be/functions/serviceAccountKey.json
```

Di Firebase Functions, Admin SDK memakai credential bawaan runtime Firebase/GCP. `serviceAccountKey.json` hanya untuk development lokal.

Variabel `.env` lokal memakai prefix `SIDIDI_*` karena Firebase Functions menolak beberapa key reserved seperti `FIREBASE_PROJECT_ID` dan `PORT` saat deploy.

Runtime deploy menggunakan Node.js 22.

Artifact Registry cleanup policy sudah dipasang untuk repository `gcf-artifacts` di region `asia-southeast2` agar image Functions lama otomatis dibersihkan.

## Secret Gemini

Deteksi foto makanan memakai secret runtime:

```text
GEMINI_API_KEY
```

Set secret dari root project sebelum deploy:

```bash
firebase functions:secrets:set GEMINI_API_KEY
```

Saat command meminta input, tempel API key Gemini yang aktif. Jangan simpan key ini di repo.

Function `sididiApi` sudah mengikat secret tersebut melalui opsi `secrets`, sehingga backend dapat membaca `process.env.GEMINI_API_KEY` saat runtime.

Untuk development lokal, gunakan nama env berikut agar tidak bentrok dengan secret production saat deploy:

```text
SIDIDI_GEMINI_API_KEY
```

Jangan menaruh `GEMINI_API_KEY` di `SIDIDI-be/functions/.env`, karena Firebase CLI dapat mengirimnya sebagai environment variable biasa dan menyebabkan konflik dengan secret bernama sama.

## Verifikasi Sebelum Deploy

```bash
cd SIDIDI-be/functions
npm test -- --runInBand
npm run check
```

Persiapan data awal setelah credential lokal tersedia:

```bash
npm run seed:foods
npm run seed:resep
npm run bootstrap-admin -- admin@example.com "Nama Admin"
```

## Verifikasi Setelah Deploy

```bash
curl https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1/health
```

Response sukses:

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

## Firebase Storage

Firebase Storage aktif pada bucket regional:

```text
sididi-menupintar.firebasestorage.app
```

Storage rules telah dideploy dan menolak akses langsung client. Pastikan variabel
berikut berisi bucket project:

```text
SIDIDI_FIREBASE_STORAGE_BUCKET=sididi-menupintar.firebasestorage.app
```

Endpoint admin `/api/v1/admin/uploads/signed-url` membuat URL upload gambar yang
berlaku 15 menit. Client wajib mengirim seluruh `requiredHeaders` dari response.
