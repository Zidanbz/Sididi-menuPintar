# Backend Security Notes

## Dependency Audit

Pada 6 Juni 2026 backend menggunakan versi terbaru:

- `firebase-admin` 13.10.0
- `firebase-functions` 7.2.5

`npm audit --omit=dev` masih melaporkan vulnerability moderate dari dependency
transitif Google Cloud, terutama `uuid`, `google-gax`, Firestore, dan Storage.
Saran otomatis npm adalah downgrade Firebase major version sehingga tidak diterapkan.

Mitigasi:

- Endpoint protected selalu memverifikasi Firebase ID token.
- Endpoint responden memverifikasi profil aktif dan role `responden`.
- Endpoint admin memverifikasi profil aktif dan role `admin`.
- Upload dibatasi ke format gambar dan signed URL berlaku 15 menit.
- Body JSON dibatasi 1 MB.
- Error internal tidak dikirim ke client.
- Dependency perlu diaudit ulang ketika Firebase merilis versi baru.

## Admin Bootstrap

Admin pertama harus sudah dibuat di Firebase Authentication, lalu jalankan:

```bash
npm run bootstrap-admin -- admin@example.com "Nama Admin"
```

Untuk sekaligus membuat akun Firebase Authentication baru:

```bash
npm run bootstrap-admin -- admin@example.com "Nama Admin" "password-minimal-6-karakter"
```

Admin berikutnya dapat mengubah role/status user melalui:

```text
PATCH /api/v1/admin/users/:uid/access
```
