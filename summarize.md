# summarize.md

## Nama Project

SIDIDI

## Deskripsi Project

SIDIDI adalah sistem monitoring hipertensi berbasis Mobile App dan Web Dashboard untuk mendukung penelitian kesehatan masyarakat. Aplikasi ditujukan untuk responden ibu usia 35-60 tahun, sedangkan dashboard ditujukan untuk dosen, peneliti, dan tenaga kesehatan.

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
- Firebase Firestore
- Firebase Storage
- Firebase Cloud Messaging (FCM)
- Firebase Functions Gen 2

Web dashboard:

- Next.js
- Tailwind CSS
- Recharts

## Struktur Folder

```text
SIDIDI/
├── SIDIDI-fe/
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
│       └── index.js
├── SIDIDI-web/
├── ref/
├── .gitignore
├── AGENT.md
├── agent.md
├── list.md
├── summarize.md
└── README.md
```

Catatan: `AGENT.md` adalah dokumen aturan utama yang sudah dirapikan. `agent.md` masih ada sebagai file awal dari user.

## Database Schema

Database utama menggunakan Firebase Firestore.

Collection utama:

- `users` - Profil responden/admin dan baseline awal penelitian. Document ID menggunakan Firebase UID. Field utama: `uid`, `role`, `fullName`, `email`, `phoneNumber`, `age`, `heightCm`, `baselineWeightKg`, `baselineSystolic`, `baselineDiastolic`, `baselineCompleted`, `baselineCompletedAt`, `isActive`, `createdAt`, `updatedAt`, `lastLoginAt`.
- `foods` - Master data makanan. Field utama: `name`, `category`, `servingLabel`, `servingSize`, `servingUnit`, `caloriesKcal`, `sodiumMg`, `sugarGram`, `isActive`, `createdBy`, `createdAt`, `updatedAt`.
- `daily_food_logs` - Catatan makanan responden per tanggal dan kategori makan. Business key: `userId + logDate + mealCategory`. Field utama: `userId`, `logDate`, `mealCategory`, `foods`, `totals`, `notes`, `createdAt`, `updatedAt`. Array `foods` wajib menyimpan snapshot `foodId`, `foodName`, `portion`, `servingLabel`, `caloriesKcal`, `sodiumMg`, dan `sugarGram`.
- `blood_pressures` - Histori tekanan darah responden. Field utama: `userId`, `systolic`, `diastolic`, `pulseBpm`, `measuredAt`, `measuredDate`, `notes`, `createdAt`, `updatedAt`.
- `weight_logs` - Histori berat badan responden. Field utama: `userId`, `weightKg`, `measuredAt`, `measuredDate`, `notes`, `createdAt`, `updatedAt`.
- `recommendations` - Menu atau rekomendasi harian dari admin. Field utama: `title`, `description`, `mealCategory`, `items`, `isActive`, `validFrom`, `validTo`, `createdBy`, `createdAt`, `updatedAt`.
- `recipes` - Resep/menu sehat yang dikelola admin. Field utama: `title`, `description`, `imageUrl`, `tags`, `mealCategories`, `ingredients`, `instructions`, `caloriesKcal`, `sodiumMg`, `sugarGram`, `isActive`, `createdBy`, `updatedBy`, `createdAt`, `updatedAt`.
- `educations` - Artikel edukasi kesehatan. Field utama: `title`, `excerpt`, `content`, `category`, `imageUrl`, `isPublished`, `publishedAt`, `createdBy`, `createdAt`, `updatedAt`.
- `compliance_scores` - Skor kepatuhan responden untuk dashboard penelitian. Document ID: `{userId}_{periodStart}_{periodEnd}`. Field utama: `userId`, `periodStart`, `periodEnd`, `foodLogDays`, `expectedFoodLogDays`, `bloodPressureUpdated`, `weightUpdated`, `scorePercent`, `status`, `calculatedAt`.

Schema lengkap tersedia di `SIDIDI-be/functions/public/documents/firestore-schema.md`.

Index awal sudah dicatat di `SIDIDI-be/functions/firestore.indexes.json`.

## API Endpoint

Prefix semua endpoint backend:

```text
/api/v1
```

Endpoint awal:

- `GET /api/v1/health` - Health check backend SIDIDI.
- `POST /api/v1/auth/register` - Membuat profil user di Firestore setelah akun Firebase Auth dibuat.
- `POST /api/v1/auth/login` - Verifikasi Firebase ID token dan update `lastLoginAt`.
- `GET /api/v1/auth/me` - Mengambil profil user yang sedang login.
- `PUT /api/v1/users/me/baseline` - Melengkapi baseline penelitian responden.
- `GET /api/v1/recipes` - Mengambil seluruh resep aktif.
- `GET /api/v1/recipes/:id` - Mengambil detail resep aktif.
- `POST /api/v1/recipes` - Admin membuat resep dengan `imageUrl`.
- `PUT /api/v1/recipes/:id` - Admin mengubah resep dan gambar.
- `DELETE /api/v1/recipes/:id` - Admin menonaktifkan resep.
- `GET /api/v1/foods` - Mengambil master makanan aktif.
- `GET|POST /api/v1/daily-food-logs` - Mengambil dan membuat catatan makanan responden.
- `PUT|DELETE /api/v1/daily-food-logs/:id` - Mengubah dan menghapus catatan makanan milik responden.
- `GET|POST /api/v1/blood-pressures` - Histori dan input tekanan darah responden.
- `GET|POST /api/v1/weight-logs` - Histori dan input berat badan responden.
- `GET /api/v1/admin/dashboard-summary` - Ringkasan awal dashboard khusus admin.
- `GET /api/v1/admin/respondents` - Daftar responden khusus admin.
- `GET /api/v1/admin/respondents/:uid` - Detail dan histori kesehatan responden khusus admin.

Endpoint backend tambahan yang sudah tersedia:

- CRUD admin `/api/v1/foods`
- CRUD admin `/api/v1/recommendations`
- CRUD admin `/api/v1/educations`
- `/api/v1/users/me/home-summary`
- `/api/v1/admin/statistics`
- `/api/v1/admin/compliance/recalculate`
- `/api/v1/admin/activities`
- `/api/v1/admin/export`
- `/api/v1/admin/uploads/signed-url`

Kontrak API detail tersedia di `SIDIDI-be/functions/public/documents/api-contract.md`.

## Deployment Backend

Backend SIDIDI sudah dideploy ke Firebase Functions Gen 2.

Firebase project:

```text
sididi-menupintar
```

Function:

```text
sididiApi
```

Region:

```text
asia-southeast2
```

Base URL API production:

```text
https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1
```

Health check production:

```text
https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1/health
```

Dokumentasi deploy tersedia di `SIDIDI-be/functions/public/documents/firebase-functions-deploy.md`.

## Progress Project

Status saat ini: fondasi auth/backend production dan UI mobile awal sudah berjalan.

Progress terbaru:

- Project diberi nama SIDIDI.
- Struktur awal frontend mobile, backend, dan web dashboard dibuat.
- `AGENT.md` dibuat sebagai versi rapi dari aturan project.
- `summarize.md` dibuat sebagai source of truth status project.
- Backend Express minimal dibuat dengan endpoint health check.
- Mobile Flutter minimal dibuat dengan halaman beranda awal.
- Web Next.js minimal dibuat dengan dashboard penelitian awal.
- README root dibuat untuk orientasi developer.
- Dependency backend, mobile, dan web sudah di-install.
- Backend dependency naik ke `firebase-admin` 13.10.0 setelah audit.
- Web dependency naik ke `next` 16.2.7 setelah audit.
- Verifikasi backend syntax check, Flutter test, dan Next build sudah berhasil.
- `list.md` dibuat sebagai planning checklist project dengan status `SELESAI`, `SEDANG`, dan `BELUM`.
- Folder backend diubah mengikuti referensi user menjadi `SIDIDI-be/functions`.
- Entry backend baru berada di `SIDIDI-be/functions/index.js`, app Express di `SIDIDI-be/functions/app.js`, dan route di `SIDIDI-be/functions/routes`.
- Helper response dipindahkan ke `SIDIDI-be/functions/public/javascripts/DTO/response/apiResponse.js`.
- Health service dipindahkan ke `SIDIDI-be/functions/public/javascripts/service/health.service.js`.
- Firebase credential lokal sudah terhubung melalui `.env` dan `serviceAccountKey.json` di `SIDIDI-be/functions`.
- Firebase Admin dan Firestore client berhasil diinisialisasi dari konfigurasi lokal.
- Schema Firestore awal dibuat di `SIDIDI-be/functions/public/documents/firestore-schema.md`.
- Index Firestore awal ditambahkan ke `SIDIDI-be/functions/firestore.indexes.json`.
- Middleware autentikasi Firebase token dibuat.
- Repository Firestore untuk collection `users` dibuat.
- Service auth dan user baseline dibuat.
- Endpoint `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `GET /api/v1/auth/me`, dan `PUT /api/v1/users/me/baseline` dibuat.
- Kontrak API backend dibuat di `SIDIDI-be/functions/public/documents/api-contract.md`.
- Test backend awal dibuat menggunakan Jest dan Supertest.
- Mobile auth flow dibuat dengan halaman registrasi, login, baseline onboarding, dan guard `baselineCompleted`.
- Mobile auth state dibuat menggunakan Provider `AuthController`.
- Mobile repository auth dibuat dengan dua mode: Firebase/backend live mode dan local demo fallback.
- Mobile API client dibuat untuk komunikasi ke backend `/api/v1`.
- Mobile default API base URL memakai Firebase Functions production.
- Mobile test auth + baseline onboarding dibuat.
- Firebase Flutter platform config dibuat melalui FlutterFire di `SIDIDI-fe/lib/firebase_options.dart`.
- Folder native Flutter dibuat dengan `flutter create .`.
- Android package/application id disamakan menjadi `id.sididi.app`.
- Mobile Firebase initialization memakai `DefaultFirebaseOptions.currentPlatform`.
- Firebase Authentication Email/Password sudah diaktifkan di Firebase Console berdasarkan konfirmasi user.
- Konfigurasi deploy Firebase Functions dibuat di root `firebase.json` dan `.firebaserc`.
- Backend Express diekspor sebagai Firebase HTTPS Function Gen 2 `sididiApi` di `asia-southeast2`.
- Backend berhasil dideploy ke Firebase project `sididi-menupintar`.
- Artifact Registry cleanup policy berhasil dipasang untuk image Functions di region `asia-southeast2`.
- Health check production berhasil mengembalikan HTTP 200 dari Firebase Functions.
- Default base URL mobile diarahkan ke backend production Firebase Functions, sehingga `flutter run` biasa langsung terkoneksi tanpa `--dart-define`.
- UI mobile diperbarui berdasarkan referensi `ref/app` dengan bottom navigation Beranda, Catatan, Perkembangan, dan Profil.
- Halaman Beranda dibuat ulang dengan gaya premium wellness: inspirasi harian, skor kesehatan, kartu tekanan darah, metrik natrium, gula, dan kalori.
- Halaman Catatan Kesehatan, Perkembangan, dan Profil dibuat sebagai UI statis awal.
- Konfigurasi Android diperbaiki agar `MainActivity` memakai package `id.sididi.app`.
- Google Services Gradle plugin dipasang agar `android/app/google-services.json` diproses oleh build Android.
- UI mobile dipoles lagi agar lebih eye-catching: theme app, auth, baseline onboarding, hero Beranda, kartu Catatan, dan bottom navigation.
- Hero besar auth dipindahkan menjadi splash screen animasi smooth.
- Splash screen mobile diperbarui menjadi landing sebelum login dengan logo SIDIDI, logo institusi dari `assets/logo/LOGO-LOGO.png`, identitas penelitian, dan tombol eksplisit `Masuk Aplikasi`.
- Build Android pada SSD ExFAT diperbaiki dengan mengarahkan `SIDIDI-fe/build` ke cache internal macOS dan menyediakan wrapper `SIDIDI-fe/tool/flutter_exfat.sh` untuk mencegah resource AppleDouble `._*` masuk ke output Gradle.
- Startup mobile diperbaiki agar splash SIDIDI dirender segera sementara Firebase/session disiapkan di background; plugin notifikasi diinisialisasi setelah frame pertama dan izin baru diminta secara kontekstual saat user mengaktifkan Pengingat Harian.
- Cache Next.js/Turbopack pada SSD ExFAT diperbaiki dengan pre-script `SIDIDI-web/tools/prepare-next-cache.mjs` yang mengarahkan `.next` ke cache internal macOS dan membackup cache lama sebelum `dev` atau `build`.
- Hero besar Beranda dihapus agar aplikasi terasa lebih compact dan langsung menampilkan kartu kesehatan utama.
- Auth mobile default masuk ke mode login dan memakai akun dummy `s@gmail.com` dengan password `zxczxc`.
- Catatan mobile diubah menjadi fokus input makanan, sisa batas garam/kalori/gula/nutrisi, dan rekomendasi resep dari folder `resep`.
- Tekanan darah dan berat badan dipindahkan ke Profile sebagai pemantauan tubuh.
- Perkembangan mobile diubah menjadi tab Kalori, Garam, Gula, dan Nutrisi; grafik tekanan darah harian tidak lagi ditampilkan.
- Panel sisa batas harian dipindahkan ke Beranda agar menjadi ringkasan utama saat aplikasi dibuka.
- Catatan Makanan dibuat lebih fokus pada aksi input makanan dan resep rendah garam, dengan hero compact untuk input dan resep yang lebih mudah terlihat.
- Typography mobile diperkecil pada theme, splash, auth, baseline, dan home agar tampilan lebih compact dan tidak terasa terlalu besar.
- Skor kesehatan di Beranda digabungkan ke tengah panel sisa batas harian sehingga tidak lagi berdiri sebagai kartu terpisah.
- Skor kesehatan di panel sisa batas harian disesuaikan menjadi overlay tengah pada grid 2x2 tanpa menambah baris/space baru.
- Lingkaran persentase skor kesehatan pada overlay dikembalikan ke gaya ring score sebelumnya, bukan lingkaran hijau solid.
- Overlay skor kesehatan dirapikan agar berada di cross gap tengah, tidak menutup teks/progress kartu, dan border-nya terasa menyatu dengan kartu batas harian.
- Revisi APK mobile dilakukan: skor kesehatan dashboard dihapus, hero `Catat makan dulu` di Catatan dihapus, appbar dirapikan, background dibuat lebih hidup, dan tab Perkembangan diganti menjadi kartu kategori 2x2.
- Dua file Excel di folder `resep` diimplementasikan ke backend sebagai seed data.
- `resep/Tabel komposisi pangan.xlsx` diekstrak menjadi `seed-food-composition.json` berisi 1.146 master makanan/komposisi pangan per 100 gram BDD.
- `resep/REVISI SIKLUS MENU 8 HARI.xlsx` diekstrak menjadi `seed-cycle-recipes.json` berisi 48 menu siklus 8 hari untuk collection `recipes`.
- Script backend `npm run seed:resep` ditambahkan untuk seed master makanan dan resep Excel secara idempotent ke Firestore.
- `resep/gambar dan resep.docx` diekstrak menjadi `seed-docx-recipes.json` berisi 12 resep baru beserta 12 gambar yang diunggah lewat script `seed:resep`.
- Resep DOCX yang awalnya minim detail dilengkapi bahan dan langkah memasak dari referensi internet, lalu dokumen Firestore terkait diperbarui tanpa membuat duplikat.
- Menu baru dari DOCX diberi metadata `cycleDay: 9` sehingga tampil sebagai tab Hari 9 setelah siklus menu Hari 8 di aplikasi.
- Background hitam di belakang bottom navigation diperbaiki dengan memberi base color pada `Scaffold` dan membungkus bottom navigation memakai `AppBackground`.
- Flow input makanan FE dibuat untuk tombol Pagi, Siang, Malam, dan Camilan dengan bottom sheet pemilihan makanan, pengaturan porsi, catatan, preview kalori/garam/gula, dan ringkasan makanan tersimpan.
- Flow input makanan FE diperbarui menjadi search dan multi-select; satu waktu makan dapat berisi beberapa makanan dengan porsi berbeda dan total nutrisi gabungan.
- Bottom sheet input makanan didesain ulang agar lebih eye-catching dan compact dengan header emerald, rekomendasi terbatas, kartu hasil pencarian rapat, serta kontrol porsi satu baris.
- Hint nutrisi otomatis ditambahkan pada input makanan untuk menjelaskan apakah total menu rendah garam, masih aman, atau cukup tinggi garam.
- Kartu resep mobile diubah menjadi kartu foto makanan full-bleed yang eye-catching dengan overlay judul, deskripsi, tag, dan CTA.
- Backend CRUD resep disiapkan dengan field `imageUrl` agar admin nantinya dapat mengunggah gambar ke Firebase Storage dan menyimpan URL-nya.
- Backend makanan, catatan makanan harian, tekanan darah, dan berat badan dibuat dengan pembatasan data berdasarkan Firebase UID.
- Backend admin awal dibuat dengan middleware role admin, ringkasan dashboard, daftar responden, dan detail histori responden.
- Mobile catatan makanan, tekanan darah, dan berat badan terhubung ke backend dengan fallback SharedPreferences saat offline atau demo mode.
- Web memiliki `services/adminApi.ts` dan `.env.example` sebagai fondasi integrasi dashboard setelah autentikasi admin dibuat.
- Verifikasi integrasi terbaru: 14 test backend lulus, syntax check backend lulus, Flutter analyze/test lulus, dan Next.js production build lulus.
- Backend lokal dituntaskan sebelum deploy: CRUD makanan, rekomendasi, edukasi, role/status user, home summary, statistik penelitian, compliance score, aktivitas, filter, export CSV, dan signed URL upload Firebase Storage.
- Tooling backend ditambahkan: `npm run seed:foods`, `npm run bootstrap-admin`, dan `npm run check`.
- Error handler backend kini memakai request ID, menangani invalid JSON, membatasi body 1 MB, serta mendukung konfigurasi CORS.
- Audit dependency backend memakai versi terbaru `firebase-admin` 13.10.0 dan `firebase-functions` 7.2.5; risiko moderate dependency transitif dicatat di `public/documents/security-notes.md`.
- Firestore dan Storage rules disiapkan untuk menolak akses langsung client; data bisnis diakses melalui Firebase Functions.
- Dokumen readiness backend tersedia di `SIDIDI-be/functions/public/documents/backend-readiness.md`.
- Verifikasi backend final sebelum deploy: 28 test lulus, syntax check seluruh JavaScript lulus, konfigurasi JSON valid, dan tidak ada vulnerability high/critical.
- Firebase Emulator integration test ditambahkan untuk registrasi Auth, persistence Firestore, ownership data responden, dan role admin; 4 integration test lulus.
- Backend terbaru berhasil dideploy pada 6 Juni 2026 ke revision Cloud Run `sididiapi-00002-pog`; Firestore rules dan indexes juga berhasil dideploy.
- Production berhasil diverifikasi melalui health, foods, recommendations, educations, dan perlindungan endpoint admin.
- Seed production berhasil menambahkan 7 master makanan awal.
- Firebase Storage bucket regional `sididi-menupintar.firebasestorage.app` berhasil diaktifkan dan Storage rules berhasil dideploy.
- Akses langsung bucket production terverifikasi ditolak dengan HTTP 403, sedangkan endpoint signed URL admin tetap dilindungi token.
- Web admin diubah dari dashboard statis menjadi workspace operasional dengan Firebase login, guard role admin, sidebar responsif, data backend production, daftar/detail responden, grafik, statistik, aktivitas, export CSV, dan katalog konten.
- Login web diverifikasi secara visual pada viewport desktop 1440x1000 dan mobile 390x844; layout responsif tidak mengalami overlap.
- Firebase Web SDK ditambahkan dan ESLint disamakan ke versi 9 yang kompatibel dengan Next.js 16.

## Fitur Selesai

- Dokumentasi aturan project awal.
- Dokumentasi status project awal.
- Struktur folder awal:
  - `SIDIDI-fe`
  - `SIDIDI-be`
  - `SIDIDI-web`
- Backend health check.
- Foldering backend pola `functions` sesuai referensi user.
- Firebase credential lokal untuk backend.
- Schema Firestore awal untuk collection utama.
- Index Firestore awal.
- Middleware autentikasi Firebase token.
- Repository/service `users` untuk register, login token verification, profil user, dan baseline.
- Endpoint auth/profile/baseline backend.
- Kontrak API auth/profile/baseline.
- Mobile UI registrasi.
- Mobile UI login.
- Mobile baseline onboarding.
- Mobile guard agar user belum bisa masuk beranda sebelum baseline lengkap.
- Mobile auth provider/controller.
- Firebase Flutter platform config.
- Firebase Authentication Email/Password untuk mobile auth.
- Bottom navigation mobile Beranda, Catatan, Perkembangan, dan Profil.
- UI mobile premium wellness berdasarkan referensi `ref/app`.
- UI statis Catatan Kesehatan.
- UI statis Perkembangan dengan chart custom painter.
- UI statis Profil dan Pengaturan.
- Polish visual mobile eye-catching untuk auth, baseline, dan shell 4 tab.
- Splash screen animasi smooth sebelum masuk auth/baseline/home.
- Layout mobile compact tanpa hero besar Beranda.
- Login-first auth dengan akun dummy `s@gmail.com`.
- UI Catatan Makanan dengan sisa batas garam, kalori, gula, nutrisi, tombol input Pagi/Siang/Malam/Camilan, dan resep rendah garam.
- UI Beranda dengan panel sisa batas harian dan shortcut input makanan/resep.
- UI Beranda dengan skor kesehatan inline di tengah panel sisa batas harian.
- UI Beranda dengan skor kesehatan overlay di pusat grid Garam/Kalori/Gula/Nutrisi.
- UI Catatan Makanan yang lebih menonjolkan input makanan Pagi/Siang/Malam/Camilan serta resep rendah garam.
- Typography mobile compact untuk headline, section title, angka metrik, tombol, dan input field.
- UI Perkembangan Asupan dengan tab Kalori, Garam, Gula, dan Nutrisi.
- Pemantauan tekanan darah dan berat badan di Profile.
- Deploy backend ke Firebase Functions Gen 2.
- Dokumentasi deploy backend Firebase Functions.
- Tampilan awal mobile beranda SIDIDI.
- Tampilan awal web dashboard penelitian SIDIDI.
- Dependency lockfile backend, mobile, dan web.
- `.gitignore` untuk dependency, build output, env, dan cache lokal.
- `list.md` sebagai roadmap eksekusi project.
- Verifikasi:
  - `node -c` untuk file backend utama berhasil.
  - `GET /api/v1/health` berhasil mengembalikan response sukses lewat server ephemeral yang langsung ditutup dari folder `SIDIDI-be/functions`.
  - Firebase Admin dan Firestore client berhasil dibuat dari `.env` tanpa menampilkan isi secret.
  - `npm test -- --runInBand` di `SIDIDI-be/functions` berhasil, 4 test passed.
  - `flutter analyze` di `SIDIDI-fe` berhasil tanpa issue.
  - `flutter test` di `SIDIDI-fe` berhasil, 2 test passed.
  - `npm run build` di `SIDIDI-web` berhasil.
  - `firebase deploy --only functions:sididi-be:sididiApi --project sididi-menupintar --non-interactive` berhasil membuat function `sididiApi`.
  - `curl https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1/health` berhasil dengan HTTP 200.
  - `flutter analyze` di `SIDIDI-fe` berhasil setelah update UI mobile.
  - `flutter test` di `SIDIDI-fe` berhasil, 2 test passed setelah update UI mobile.
  - `flutter build apk --debug` di `SIDIDI-fe` berhasil.
  - APK debug berhasil di-install dan `id.sididi.app/.MainActivity` berhasil dibuka di WayDroid tanpa crash `ClassNotFoundException`.
  - Setelah polish desain eye-catching, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - APK hasil polish berhasil di-install dan dibuka di WayDroid; Firebase init berhasil dan tidak ada fatal crash.
  - Setelah perubahan splash/compact, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - APK hasil perubahan splash/compact berhasil dibuka di WayDroid; Firebase init berhasil dan tidak ada fatal crash.
  - Setelah perubahan Catatan/Profile/Perkembangan, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - APK hasil perubahan Catatan/Profile/Perkembangan berhasil dibuka di WayDroid; Firebase init berhasil dan tidak ada fatal crash.
  - Setelah pemindahan sisa batas harian ke Beranda dan highlight input/resep, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah revisi typography compact, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah skor kesehatan digabung ke panel sisa batas harian, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah skor kesehatan diubah menjadi overlay tengah grid 2x2, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah lingkaran persentase skor kesehatan dikembalikan ke ring score, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah overlay skor kesehatan dirapikan agar tidak menutup tulisan dan border lebih menyatu, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah revisi APK mobile lima poin, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah perbaikan background bottom navigation, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah implementasi flow input makanan FE, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah input makanan diubah menjadi search dan multi-select, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah redesign compact input makanan, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah penambahan hint nutrisi otomatis, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.
  - Setelah implementasi kartu resep bergambar dan backend resep, test backend 7 passed, `flutter analyze`, `flutter test`, dan `flutter build apk --debug` berhasil.

## Fitur Berjalan

- Fondasi aplikasi masih berupa scaffold awal.
- Integrasi Firebase backend dasar sudah dilakukan.
- Service/repository Firestore `users` sudah dibuat.
- Auth/profile/baseline backend sudah dibuat.
- Mobile auth/baseline UI sudah dibuat.
- Mobile shell 4 tab sudah dibuat.
- UI mobile Catatan, Perkembangan, dan Profil sudah tersedia sebagai tampilan statis.
- Integrasi mobile auth live ke Firebase sudah dikonfigurasi di sisi Flutter.
- Backend production sudah live di Firebase Functions.
- Mobile app secara default sudah mengarah ke backend production.
- Pengujian live auth dengan backend berjalan belum dilakukan.
- Fitur catatan harian, tekanan darah lanjutan, berat badan lanjutan, rekomendasi, edukasi, dan laporan belum diimplementasikan.

## Next Task

Rekomendasi task berikutnya:

1. Uji mobile auth live dengan Firebase Auth asli dan backend production.
2. Implementasi endpoint master makanan `/api/v1/foods`.
3. Implementasi endpoint daily food logs `/api/v1/daily-food-logs` dengan snapshot makanan.
4. Hubungkan Beranda, Catatan, Perkembangan, dan Profil mobile ke data backend asli.

## Dokumentasi Implementasi Task Resep Bergambar dan Backend Recipes

Tujuan fitur:

- Membuat kartu resep mobile lebih eye-catching dengan foto makanan.
- Menyiapkan backend agar admin dapat menambah, mengubah, dan menghapus resep dengan gambar.

File aset yang dibuat menggunakan built-in image generation:

- `SIDIDI-fe/assets/images/recipes/ikan-pallumara-kangkung.png`
- `SIDIDI-fe/assets/images/recipes/sup-ikan-tahu-kukus.png`
- `SIDIDI-fe/assets/images/recipes/pecel-sayur.png`

File yang diubah/dibuat:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-be/functions/routes/recipes.routes.js`
- `SIDIDI-be/functions/routes/index.js`
- `SIDIDI-be/functions/public/javascripts/repo/recipe.repo.js`
- `SIDIDI-be/functions/public/javascripts/service/recipe.service.js`
- `SIDIDI-be/functions/public/documents/api-contract.md`
- `SIDIDI-be/functions/public/documents/firestore-schema.md`
- `SIDIDI-be/functions/__tests__/app.test.js`
- `list.md`
- `summarize.md`

Endpoint baru:

- `GET /api/v1/recipes` - Public, daftar resep aktif.
- `GET /api/v1/recipes/:id` - Public, detail resep aktif.
- `POST /api/v1/recipes` - Admin membuat resep.
- `PUT /api/v1/recipes/:id` - Admin memperbarui resep.
- `DELETE /api/v1/recipes/:id` - Admin menonaktifkan resep.

Catatan implementasi:

- Kartu resep memakai foto full-bleed dengan overlay gradient, tag, judul, deskripsi, dan CTA.
- Bagian resep ditempatkan tepat setelah app bar pada halaman Catatan, menggunakan kartu compact dalam daftar horizontal.
- Folder `assets/images/recipes/` didaftarkan eksplisit di `pubspec.yaml` karena deklarasi folder aset Flutter tidak mencakup subfolder secara otomatis.
- Kartu resep diperkecil menjadi landscape compact berukuran `220 x 128` dan aset lokal memiliki fallback jika gagal dimuat.
- Daftar resep menggunakan `ScrollConfiguration` yang menerima drag dari touch, mouse, trackpad, dan stylus agar dapat digeser pada perangkat maupun emulator.
- Judul `Catatan Makanan` dan deskripsi pengantar dihapus agar setelah resep pengguna langsung melihat bagian input makanan.
- Kartu resep kini membuka halaman detail berisi foto, kalori, garam, durasi, bahan, langkah memasak, dan tips rendah garam.
- `HomePage` menjadi sumber local state untuk catatan makanan, tekanan darah, dan berat badan agar seluruh tab memakai data yang sama.
- Catatan makanan mendukung banyak riwayat serta aksi edit/hapus; nilainya langsung memperbarui sisa batas Beranda dan Perkembangan.
- Perkembangan memiliki pilihan `Hari ini` dan `7 hari` dengan ringkasan tren asupan.
- Profil memiliki bottom sheet untuk update tekanan darah dan berat badan beserta ringkasan riwayat terbaru.
- Ringkasan Perkembangan diubah menjadi line chart dengan titik data, garis bantu, label waktu, dan area tren.
- Tombol `Update Data` pada tekanan darah Beranda membuka form input dan memperbarui data Beranda serta Profil melalui local state yang sama.
- Login screen didesain ulang dengan header brand SIDIDI, form yang lebih fokus, background visual lembut, password visibility, dan perpindahan Login/Daftar berbentuk tautan.
- Panel pengantar `Masuk dan lanjut catatan` serta segmented control Login/Daftar yang padat telah dihapus.
- Area branding login tidak lagi berbentuk kartu/pill interaktif; label fitur tampil polos dengan pemisah tipis.
- Background login memakai bidang hijau organik, garis kontur, gelombang lembut, serta aksen coral untuk memberi kedalaman visual.
- Section tekanan darah terakhir dihapus dari Beranda agar tidak menduplikasi fitur pemantauan tubuh di Profil.
- Pusat notifikasi FE tersedia dari ikon lonceng dengan aksi membaca notifikasi.
- Login memiliki flow lupa password lokal berupa bottom sheet pengiriman tautan reset.
- Profil mendukung edit nama, umur, dan tinggi secara lokal serta pengaturan reminder dan bantuan.
- Menu `Hubungkan Alat` dihapus karena koneksi tensimeter Bluetooth tidak termasuk kebutuhan aplikasi.
- Riwayat kesehatan lengkap dapat dibuka dari ringkasan riwayat di Profil.
- Library resep memiliki pencarian, filter kategori, favorit lokal, dan navigasi detail resep.
- Penghapusan catatan makanan kini meminta konfirmasi terlebih dahulu.
- Catatan makanan memiliki navigasi tanggal, filter riwayat per hari, dan checklist Pagi/Siang/Malam/Camilan.
- Beranda memiliki panel tips kesehatan dan halaman daftar tips.
- Halaman riwayat kesehatan menampilkan grafik tekanan darah serta berat badan.
- Data inti FE berupa catatan makanan, tekanan darah, dan berat badan disimpan lokal menggunakan `shared_preferences`.
- Profil, path foto profil, favorit resep, pengaturan reminder, dan status baca notifikasi juga disimpan lokal.
- Reminder harian menggunakan `flutter_local_notifications` dan menjadwalkan notifikasi sistem perangkat.
- Reset password menggunakan Firebase Authentication `sendPasswordResetEmail`.
- Foto profil dapat dipilih dari galeri menggunakan `image_picker`.
- Grafik tekanan darah dan berat badan membaca riwayat aktual pengguna, bukan data visual statis.
- Input tekanan darah dan berat badan memiliki validasi rentang nilai.
- Tips kesehatan memiliki halaman detail artikel; data lokal tetap menjadi fallback sebelum endpoint artikel tersedia.
- `RecipeSuggestionCard` mendukung `imageAsset` untuk data demo dan `imageUrl` untuk data resep dari backend.
- Jika gambar dari `imageUrl` gagal dimuat, kartu menampilkan `RecipeImageFallback` agar layout tetap rapi.
- Backend menyimpan gambar sebagai `imageUrl`; dashboard admin nantinya mengunggah file ke Firebase Storage dan mengirim URL pada create/update resep.
- CRUD tulis mengecek Firebase token dan role user `admin`.
- Delete menggunakan soft delete melalui `isActive: false`.
- Backend recipes belum dideploy ke Firebase Functions production pada task ini.
- Prompt gambar menggunakan gaya photorealistic natural food photography untuk ikan pallumara + tumis kangkung, sup ikan kuah bening + tahu kukus, dan pecel sayur.
- Syntax check backend berhasil.
- `npm test -- --runInBand` berhasil dengan 7 test passed.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Flow Input Makanan FE

Tujuan fitur:

- Membuat flow input makanan saat user menekan Pagi, Siang, Malam, atau Camilan.
- Menyediakan pemilihan makanan, pengaturan porsi, catatan, dan estimasi nutrisi sebelum simpan.
- Menampilkan ringkasan makanan terakhir yang disimpan di halaman Catatan.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.
- Data input makanan masih state lokal di halaman Catatan sampai persistence/backend dibuat.

Catatan implementasi:

- `HealthNotesTab` diubah menjadi stateful untuk menyimpan draft makanan terakhir.
- `MealInputButton` menerima `onPressed` dan membuka `FoodInputSheet`.
- `FoodInputSheet` menyediakan search berdasarkan nama/tag dan multi-select makanan.
- Daftar demo ditambah dengan Nasi putih, Ikan goreng, Tahu kukus, dan Sayur bening.
- User bisa memilih beberapa makanan, mengatur porsi masing-masing per 0.5, menghapus item, mengisi catatan, dan melihat total Kalori/Garam/Gula gabungan sebelum simpan.
- Tombol simpan nonaktif sampai minimal satu makanan dipilih.
- Tampilan default hanya menampilkan empat rekomendasi; daftar lain diakses melalui search agar sheet tidak terlalu panjang.
- Header input memakai panel emerald compact, kartu pilihan dipadatkan, menu terpilih memakai kontrol porsi satu baris, dan preview nutrisi dibuat lebih ringkas.
- `NutritionResultHint` berubah real-time berdasarkan total menu: rendah garam (`<=0.5g`), masih aman (`>0.5g` sampai `0.8g`), atau cukup tinggi (`>0.8g`).
- Hint rendah garam juga memberi catatan tambahan ketika gula menu cukup tinggi.
- `LastFoodLogCard` menampilkan ringkasan makanan terakhir setelah simpan.
- Test widget memvalidasi flow Pagi: cari Nasi putih, cari dan tambah Ikan goreng, ubah porsi Ikan goreng, simpan dua makanan, dan melihat ringkasan.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Fix Background Navbar

Tujuan fitur:

- Menghilangkan area hitam di belakang bottom navigation.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `list.md`
- `summarize.md`

Catatan implementasi:

- Penyebab bug: `Scaffold` transparan sementara `bottomNavigationBar` berada di luar `body` yang memakai `AppBackground`.
- `Scaffold.backgroundColor` diubah menjadi warna dasar cream.
- `bottomNavigationBar` dibungkus dengan `AppBackground` agar area belakang navbar mengikuti background aplikasi.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Revisi APK Mobile

Tujuan fitur:

- Menghapus `Skor Kesehatan` dari dashboard.
- Menghapus hero `Catat makan dulu` dari halaman Catatan.
- Merapikan appbar mobile.
- Membuat background aplikasi lebih menarik.
- Mengubah tab Perkembangan agar lebih user friendly.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.

Catatan implementasi:

- `HypertensionLimitPanel` kembali hanya menampilkan Garam, Kalori, Gula, dan Nutrisi.
- `InlineHealthScore` tidak lagi dipanggil di dashboard.
- `FoodInputHeroCard` tidak lagi dipanggil di halaman Catatan.
- Komponen lama `HealthScoreCard`, `InlineHealthScore`, `FoodInputHeroCard`, dan `RingScorePainter` dihapus dari `home_page.dart` karena tidak lagi digunakan.
- `AppHeader` diubah menjadi pill appbar dengan brand `SIDIDI`, icon monitor heart, title, dan tombol notifikasi.
- `AppBackground` dan `AppBackgroundPainter` ditambahkan untuk background gradient dengan band halus.
- `ProgressTab` diubah menjadi stateful dan memakai kartu kategori 2x2, bukan `TabBar` horizontal.
- Test widget diperbarui untuk memastikan skor kesehatan dan `Catat makan dulu` tidak muncul di flow utama.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Skor di Panel Sisa Batas Harian

Tujuan fitur:

- Menggabungkan `Skor Kesehatan` ke dalam panel `Sisa batas hari ini`.
- Menghapus kartu skor kesehatan terpisah di Beranda agar layout lebih compact.
- Menempatkan skor di tengah panel batas harian, di antara batas Garam/Kalori dan Gula/Nutrisi.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.

Catatan implementasi:

- `HealthScoreCard` tidak lagi dipanggil di `WellnessHomeTab`.
- `InlineHealthScore` ditambahkan sebagai overlay pill di tengah grid 2x2 batas harian.
- `HypertensionLimitPanel` sekarang menampilkan skor 85% `sangat baik` di pusat grid Garam, Kalori, Gula, dan Nutrisi tanpa menambah baris baru.
- Lingkaran persentase pada `InlineHealthScore` memakai `RingScorePainter`, bukan circle hijau solid.
- Grid batas harian memakai tinggi kartu stabil dan cross gap tengah agar overlay skor tidak menutup teks atau progress.
- Border overlay memakai warna pale amber yang sama dengan aksen panel/kartu dan shadow diperlunak agar terlihat menyatu.
- Test widget diperbarui untuk memastikan `Skor Kesehatan` muncul di Beranda.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Typography Compact Mobile

Tujuan fitur:

- Mengecilkan tulisan yang terasa terlalu besar di aplikasi mobile.
- Membuat tampilan lebih compact tanpa mengorbankan keterbacaan.
- Mengurangi dominasi angka metrik dan headline besar di layar utama.

File yang diubah:

- `SIDIDI-fe/lib/core/theme/app_theme.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_page.dart`
- `SIDIDI-fe/lib/features/baseline/presentation/baseline_page.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/lib/features/splash/presentation/splash_page.dart`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.

Catatan implementasi:

- Ukuran teks tombol dan padding input di theme dikurangi.
- Splash headline, subtitle, metrik, dan panel mini diperkecil.
- Auth brand, intro, dan judul form diperkecil.
- Baseline headline, judul form, dan teks pendamping diperkecil.
- Home page title, app header, section title, angka skor, tekanan darah, limit, progress intake, target, dan settings row diperkecil.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Highlight Input dan Resep Mobile

Tujuan fitur:

- Memindahkan panel `Sisa batas hari ini` dari Catatan ke Beranda.
- Membuat input makanan dan resep lebih ter-highlight.
- Membuat Catatan lebih fokus sebagai tempat input makanan dan melihat resep.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.
- Data batas harian, input makanan, dan resep masih statis/dummy sampai endpoint fitur dibuat.

Catatan implementasi:

- `HypertensionLimitPanel` sekarang tampil di Beranda setelah header.
- Ringkasan nutrisi lama di Beranda diganti dengan panel sisa batas harian agar tidak terasa dobel.
- Beranda mendapatkan shortcut `Makanan hari ini` untuk input makanan dan resep aman.
- Catatan tidak lagi menampilkan panel sisa batas harian.
- Catatan mendapatkan hero compact `Catat makan dulu` sebelum tombol Pagi, Siang, Malam, dan Camilan.
- Test widget diperbarui agar memvalidasi panel sisa batas di Beranda dan input/resep di Catatan.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Revisi Catatan dan Perkembangan Mobile

Tujuan fitur:

- Membuat aplikasi default masuk ke Login, bukan Daftar.
- Menjadikan Catatan fokus pada pencatatan makanan dan batas asupan untuk hipertensi.
- Memindahkan tekanan darah dan berat badan ke Profile.
- Mengubah Perkembangan agar tidak menampilkan grafik tekanan darah harian.

File yang diubah:

- `SIDIDI-fe/lib/features/auth/presentation/auth_page.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.
- Data Catatan, Profile, dan Perkembangan masih statis/dummy sampai endpoint fitur dibuat.

Referensi resep:

- `resep/Menu hipertensi dua - === MENU HARIAN 7 HARI MAROS ===.pdf`
- `resep/Menu hipertensi dua - Daftar makanan tinggi garam.pdf`

Catatan implementasi:

- Auth default mode menjadi Login dengan email `s@gmail.com` dan password `zxczxc`.
- Catatan tidak lagi menampilkan Aktivitas, Tekanan Darah, atau Berat Badan sebagai pilihan utama.
- Catatan menampilkan sisa batas Garam, Kalori, Gula, dan Nutrisi.
- Catatan memiliki tombol input makanan terpisah untuk Pagi, Siang, Malam, dan Camilan.
- Catatan menampilkan rekomendasi resep rendah garam dari daftar menu hipertensi: ikan pallumara, sup ikan kuah bening, dan pecel sayur.
- Profile menampilkan kartu pemantauan tekanan darah terakhir dan berat badan terakhir.
- Perkembangan memakai tab internal: Kalori, Garam, Gula, Nutrisi.
- Grafik tekanan darah harian tidak ditampilkan di Perkembangan karena tekanan darah tidak wajib dites setiap hari.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- APK debug berhasil di-install dan dibuka via ADB di WayDroid; Firebase native initialization berhasil dan tidak ada fatal crash.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task UI Mobile Referensi App

Tujuan fitur:

- Menerapkan gaya visual dari `ref/app` ke Flutter mobile.
- Membuat shell mobile dengan bottom navigation.
- Menyediakan UI awal untuk Beranda, Catatan, Perkembangan, dan Profil.
- Memperbaiki crash Android akibat package `MainActivity` yang belum sesuai dengan application id.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `SIDIDI-fe/android/app/src/main/kotlin/id/sididi/app/MainActivity.kt`
- `SIDIDI-fe/android/app/build.gradle.kts`
- `SIDIDI-fe/android/settings.gradle.kts`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.
- Data Beranda, Catatan, Perkembangan, dan Profil masih statis/dummy sampai endpoint fitur dibuat.

Catatan implementasi:

- `HomePage` sekarang menjadi shell 4 tab: Beranda, Catatan, Perkembangan, dan Profil.
- Beranda mengikuti referensi premium wellness dengan kartu inspirasi, skor kesehatan, tekanan darah, natrium, gula, dan kalori.
- Catatan menampilkan pilihan metrik tekanan darah, makanan, berat badan, aktivitas, serta aktivitas hari ini.
- Perkembangan menampilkan ringkasan mingguan dan chart custom painter untuk tekanan darah serta berat badan.
- Profil menampilkan identitas user, target kesehatan, pengaturan, dan tombol keluar akun.
- Android `MainActivity` dipindahkan ke package `id.sididi.app`.
- Google Services Gradle plugin ditambahkan agar Firebase native config dari `google-services.json` diproses.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- APK debug berhasil di-install dan dibuka via ADB di WayDroid tanpa crash `ClassNotFoundException`.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Polish UI Mobile Eye-Catching

Tujuan fitur:

- Membuat tampilan mobile terasa lebih menarik, kontras, dan modern untuk pengguna responden.
- Memperkuat first impression di auth dan baseline.
- Membuat Beranda, Catatan, dan bottom navigation terasa lebih premium.

File yang diubah:

- `SIDIDI-fe/lib/core/theme/app_theme.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_page.dart`
- `SIDIDI-fe/lib/features/baseline/presentation/baseline_page.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.
- Data visual utama masih statis/dummy sampai endpoint fitur dibuat.

Catatan implementasi:

- Theme mobile memakai background cream hangat, emerald gelap, coral, amber, mint, input filled, segmented button custom, dan button style lebih kuat.
- Auth screen dibuat ulang dengan brand header, hero panel gelap, metric badges, mini chart, dan form card.
- Baseline screen dibuat ulang dengan gradient header, progress card, dan field berikon.
- Beranda mendapatkan hero dashboard gelap, pattern custom painter, mini dashboard card, dan visual scoring yang lebih kuat.
- Kartu Catatan dibuat lebih hidup dengan gradient, icon badge, dan aksen visual.
- Bottom navigation diberi styling lebih premium dengan indicator emerald dan shadow.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- APK debug berhasil di-install dan dibuka via ADB di WayDroid; Firebase native initialization berhasil dan tidak ada fatal crash.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Splash dan Compact Mobile

Tujuan fitur:

- Mengubah hero besar auth menjadi splash screen animasi yang smooth.
- Menghapus hero besar Beranda.
- Membuat layout mobile terasa lebih compact.

File yang dibuat:

- `SIDIDI-fe/lib/features/splash/presentation/splash_page.dart`

File yang diubah:

- `SIDIDI-fe/lib/main.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_page.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.

Catatan implementasi:

- `SplashGate` ditambahkan di `main.dart` untuk menampilkan splash sekitar 1.85 detik sebelum masuk ke `AppGate`.
- Splash memakai animasi fade, slide, dan scale dengan `AnimationController` serta transisi `AnimatedSwitcher`.
- Auth page dibuat compact dengan brand header, intro kecil, dan form card; hero besar tidak lagi tampil di auth.
- Hero besar Beranda dihapus dari `WellnessHomeTab`, sehingga layar langsung menampilkan skor kesehatan, tekanan darah, dan metrik nutrisi.
- Padding dan spacing tab Beranda, Catatan, Perkembangan, dan Profil dirapatkan.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- `flutter build apk --debug` berhasil.
- APK debug berhasil di-install dan dibuka via ADB di WayDroid; Firebase native initialization berhasil dan tidak ada fatal crash.
- Dev server tidak dinyalakan.

## Known Issue

- File `agent.md` lama masih ada dan berisi format markdown yang kurang rapi di bagian akhir.
- `npm audit --omit=dev` di `SIDIDI-be/functions` masih melaporkan 8 moderate vulnerability dari dependency transitif Google/Firebase terkait `uuid`.
- `npm audit --omit=dev` di `SIDIDI-web` masih melaporkan 2 moderate vulnerability dari dependency transitif `next`/`postcss`.
- `eslint-config-next` 16.2.7 meminta peer `eslint >=9.0.0`, sementara project masih memakai `eslint` 8.57.0 dari konfigurasi awal. Build tetap berhasil.

## Technical Debt

- Perlu sinkronisasi final apakah `agent.md` lama akan dihapus, dipertahankan, atau dijadikan pointer ke `AGENT.md`.
- Perlu pendetailan kontrak API sebelum endpoint bisnis dibuat.
- Test backend protected route baru mencakup skenario tanpa token; skenario token valid belum dibuat karena belum memakai Firebase Auth emulator.
- `android/app/google-services.json` sudah tersedia dan mobile juga memakai `lib/firebase_options.dart`.
- Pengujian mobile auth live membutuhkan backend berjalan.

## Dokumentasi Implementasi Task Ini

Tujuan fitur:

- Menginisialisasi project SIDIDI agar siap dikembangkan sesuai aturan AGENT.md.

File yang dibuat:

- `AGENT.md`
- `.gitignore`
- `list.md`
- `summarize.md`
- `README.md`
- `SIDIDI-fe/pubspec.yaml`
- `SIDIDI-fe/pubspec.lock`
- `SIDIDI-fe/lib/main.dart`
- `SIDIDI-fe/lib/firebase_options.dart`
- `SIDIDI-fe/android/app/google-services.json`
- `SIDIDI-fe/firebase.json`
- Folder native Flutter di `SIDIDI-fe/android`, `SIDIDI-fe/ios`, `SIDIDI-fe/web`, `SIDIDI-fe/linux`, `SIDIDI-fe/macos`, dan `SIDIDI-fe/windows`.
- `SIDIDI-fe/lib/core/constants/app_constants.dart`
- `SIDIDI-fe/lib/core/network/api_client.dart`
- `SIDIDI-fe/lib/core/theme/app_theme.dart`
- `SIDIDI-fe/lib/features/auth/data/auth_repository.dart`
- `SIDIDI-fe/lib/features/auth/domain/baseline_payload.dart`
- `SIDIDI-fe/lib/features/auth/domain/user_profile.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_controller.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_page.dart`
- `SIDIDI-fe/lib/features/baseline/presentation/baseline_page.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `SIDIDI-be/functions/package.json`
- `SIDIDI-be/functions/package-lock.json`
- `SIDIDI-be/functions/.env.example`
- `SIDIDI-be/functions/.eslintrc.js`
- `SIDIDI-be/functions/.gitignore`
- `SIDIDI-be/functions/app.js`
- `SIDIDI-be/functions/index.js`
- `SIDIDI-be/functions/firestore.indexes.json`
- `SIDIDI-be/functions/jest.config.js`
- `SIDIDI-be/functions/serviceAccountKey.example.json`
- `SIDIDI-be/functions/public/documents/firestore-schema.md`
- `SIDIDI-be/functions/public/documents/api-contract.md`
- `SIDIDI-be/functions/routes/index.js`
- `SIDIDI-be/functions/routes/health.routes.js`
- `SIDIDI-be/functions/routes/auth.routes.js`
- `SIDIDI-be/functions/routes/users.routes.js`
- `SIDIDI-be/functions/public/javascripts/config/firebase.js`
- `SIDIDI-be/functions/public/javascripts/DTO/response/apiResponse.js`
- `SIDIDI-fe/pubspec.yaml`
- `SIDIDI-fe/pubspec.lock`
- `SIDIDI-fe/lib/main.dart`
- `SIDIDI-fe/android/app/build.gradle.kts`
- `SIDIDI-fe/lib/core/constants/app_constants.dart`
- `SIDIDI-fe/lib/core/theme/app_theme.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `SIDIDI-be/functions/public/javascripts/helper/asyncHandler.js`
- `SIDIDI-be/functions/public/javascripts/helper/validation.js`
- `SIDIDI-be/functions/public/javascripts/middleware/auth.middleware.js`
- `SIDIDI-be/functions/public/javascripts/repo/user.repo.js`
- `SIDIDI-be/functions/public/javascripts/service/auth.service.js`
- `SIDIDI-be/functions/public/javascripts/service/health.service.js`
- `SIDIDI-be/functions/public/javascripts/service/user.service.js`
- `SIDIDI-be/functions/__tests__/app.test.js`
- `SIDIDI-be/functions/public/documents/.gitkeep`
- `SIDIDI-be/functions/public/images/.gitkeep`
- `SIDIDI-be/functions/public/javascripts/entity/.gitkeep`
- `SIDIDI-be/functions/public/javascripts/helper/.gitkeep`
- `SIDIDI-be/functions/public/javascripts/middleware/.gitkeep`
- `SIDIDI-be/functions/public/javascripts/repo/.gitkeep`
- `SIDIDI-be/functions/public/javascripts/util/.gitkeep`
- `SIDIDI-be/functions/public/stylesheets/.gitkeep`
- `SIDIDI-be/functions/views/.gitkeep`
- `SIDIDI-web/package.json`
- `SIDIDI-web/package-lock.json`
- `SIDIDI-web/next.config.mjs`
- `SIDIDI-web/tsconfig.json`
- `SIDIDI-web/next-env.d.ts`
- `SIDIDI-web/postcss.config.js`
- `SIDIDI-web/tailwind.config.ts`
- `SIDIDI-web/app/layout.tsx`
- `SIDIDI-web/app/page.tsx`
- `SIDIDI-web/app/globals.css`
- `SIDIDI-web/components/MetricCard.tsx`
- `SIDIDI-web/components/ResearchTrendChart.tsx`
- `SIDIDI-web/services/dashboardData.ts`
- `SIDIDI-web/types/dashboard.ts`

File yang diubah:

- `summarize.md`
- `AGENT.md`
- `README.md`
- `list.md`
- `.gitignore`
- `SIDIDI-be/functions/firestore.indexes.json`
- `SIDIDI-be/functions/public/javascripts/config/firebase.js`
- `SIDIDI-be/functions/package.json`
- `SIDIDI-be/functions/package-lock.json`
- `SIDIDI-be/functions/routes/index.js`
- `SIDIDI-be/functions/public/javascripts/DTO/response/apiResponse.js`
- Beberapa file baru sempat diperbaiki setelah verifikasi:
  - `SIDIDI-fe/lib/core/theme/app_theme.dart` memakai `CardThemeData` agar kompatibel dengan Flutter 3.41.6.
  - `SIDIDI-fe/test/widget_test.dart` diberi provider mock.
  - Struktur backend lama dipindahkan ke `SIDIDI-be/functions` sesuai request user.
  - `SIDIDI-web/tsconfig.json` disesuaikan otomatis oleh Next.js 16 saat build.

File backend lama yang dihapus karena digantikan struktur `functions`:

- `SIDIDI-be/.env.example`
- `SIDIDI-be/package.json`
- `SIDIDI-be/package-lock.json`
- `SIDIDI-be/server.js`
- `SIDIDI-be/controllers/health.controller.js`
- `SIDIDI-be/routes/index.js`
- `SIDIDI-be/routes/health.routes.js`
- `SIDIDI-be/services/.gitkeep`
- `SIDIDI-be/middlewares/.gitkeep`
- `SIDIDI-be/src/app.js`
- `SIDIDI-be/src/config/firebase.js`
- `SIDIDI-be/utils/apiResponse.js`

Endpoint baru:

- `GET /api/v1/health`

Database yang digunakan:

- Belum ada operasi database pada task ini.

Catatan implementasi:

- Dev server tidak dinyalakan pada task ini.
- Referensi desain berada di `ref/app` dan `ref/web`.
- Dependency install dijalankan untuk backend dan web dengan NPM, serta mobile dengan `flutter pub get`.
- Audit dependency sudah dicoba dengan `npm audit fix --force`; beberapa vulnerability transitif masih tersisa dan dicatat sebagai known issue.
- `list.md` dipakai untuk melihat planning dan status eksekusi task secara cepat.
- Backend dependency sekarang dijalankan dari `SIDIDI-be/functions`.
- `serviceAccountKey.json` asli tidak dibuat karena berisi credential rahasia; project hanya menyediakan `serviceAccountKey.example.json`.

## Dokumentasi Implementasi Task Foldering Backend

Tujuan fitur:

- Mengubah folder backend agar mengikuti referensi user seperti struktur `MENTORME-BE/functions`.

File yang dibuat:

- `SIDIDI-be/functions/app.js`
- `SIDIDI-be/functions/index.js`
- `SIDIDI-be/functions/package.json`
- `SIDIDI-be/functions/package-lock.json`
- `SIDIDI-be/functions/.env.example`
- `SIDIDI-be/functions/.eslintrc.js`
- `SIDIDI-be/functions/.gitignore`
- `SIDIDI-be/functions/firestore.indexes.json`
- `SIDIDI-be/functions/jest.config.js`
- `SIDIDI-be/functions/serviceAccountKey.example.json`
- `SIDIDI-be/functions/routes/index.js`
- `SIDIDI-be/functions/routes/health.routes.js`
- `SIDIDI-be/functions/public/javascripts/config/firebase.js`
- `SIDIDI-be/functions/public/javascripts/DTO/response/apiResponse.js`
- `SIDIDI-be/functions/public/javascripts/service/health.service.js`
- `.gitkeep` pada folder kosong `documents`, `images`, `entity`, `helper`, `middleware`, `repo`, `util`, `stylesheets`, dan `views`.

File yang diubah:

- `AGENT.md`
- `README.md`
- `list.md`
- `summarize.md`
- `.gitignore`

File yang dihapus:

- `SIDIDI-be/.env.example`
- `SIDIDI-be/package.json`
- `SIDIDI-be/package-lock.json`
- `SIDIDI-be/server.js`
- `SIDIDI-be/controllers/health.controller.js`
- `SIDIDI-be/routes/index.js`
- `SIDIDI-be/routes/health.routes.js`
- `SIDIDI-be/services/.gitkeep`
- `SIDIDI-be/middlewares/.gitkeep`
- `SIDIDI-be/src/app.js`
- `SIDIDI-be/src/config/firebase.js`
- `SIDIDI-be/utils/apiResponse.js`

Endpoint baru:

- Tidak ada endpoint baru. Endpoint `GET /api/v1/health` tetap dipertahankan.

Database yang digunakan:

- Belum ada operasi database pada task ini.

Catatan implementasi:

- Dependency backend dipasang ulang di `SIDIDI-be/functions`.
- Syntax check backend berhasil dari struktur baru.
- `GET /api/v1/health` berhasil dites dengan server ephemeral dan server langsung ditutup.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Mobile Auth dan Baseline Onboarding

Tujuan fitur:

- Membuat mobile auth flow dan baseline onboarding sesuai first login flow penelitian: registrasi/login, lengkapi data awal penelitian, lalu beranda.

File yang dibuat:

- `SIDIDI-fe/lib/core/network/api_client.dart`
- `SIDIDI-fe/lib/features/auth/data/auth_repository.dart`
- `SIDIDI-fe/lib/features/auth/domain/baseline_payload.dart`
- `SIDIDI-fe/lib/features/auth/domain/user_profile.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_controller.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_page.dart`
- `SIDIDI-fe/lib/features/baseline/presentation/baseline_page.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`

File yang diubah:

- `SIDIDI-fe/pubspec.yaml`
- `SIDIDI-fe/pubspec.lock`
- `SIDIDI-fe/lib/main.dart`
- `SIDIDI-fe/lib/core/constants/app_constants.dart`
- `SIDIDI-fe/lib/core/theme/app_theme.dart`
- `SIDIDI-fe/test/widget_test.dart`
- `README.md`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint backend baru.
- Mobile repository sudah menargetkan endpoint:
  - `POST /api/v1/auth/register`
  - `POST /api/v1/auth/login`
  - `PUT /api/v1/users/me/baseline`

Database yang digunakan:

- Belum ada operasi database langsung dari Flutter.
- Flutter berkomunikasi melalui backend API.

Catatan implementasi:

- App memakai `AuthController` dengan Provider untuk menentukan halaman aktif.
- Flow halaman: `AuthPage` -> `BaselinePage` jika `baselineCompleted` false -> `HomePage` jika baseline lengkap.
- `FirebaseBackendAuthRepository` siap memakai Firebase Auth dan backend API.
- Firebase initialization memakai `DefaultFirebaseOptions.currentPlatform` dari FlutterFire.
- `LocalDemoAuthRepository` dipakai sebagai fallback jika Firebase gagal initialize pada platform yang belum dikonfigurasi, sehingga UI tetap bisa diuji.
- API base URL default memakai Firebase Functions production.
- API base URL tetap dapat dioverride dengan `--dart-define=SIDIDI_API_BASE_URL=...` untuk backend lokal atau environment lain.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Firebase Flutter Live Config

Tujuan fitur:

- Menambahkan konfigurasi Firebase Flutter agar mobile auth dapat memakai Firebase Auth live.

File yang dibuat:

- `SIDIDI-fe/lib/firebase_options.dart`
- `SIDIDI-fe/firebase.json`
- Folder native Flutter hasil `flutter create .`, termasuk `android`, `ios`, `web`, `linux`, `macos`, dan `windows`.

File yang diubah:

- `SIDIDI-fe/lib/main.dart`
- `SIDIDI-fe/android/app/build.gradle.kts`
- `README.md`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Tidak ada operasi database baru.

Catatan implementasi:

- Android app id yang terdaftar di Firebase adalah `id.sididi.app`.
- `main.dart` sudah memakai `DefaultFirebaseOptions.currentPlatform`.
- `android/app/google-services.json` dan konfigurasi Dart Firebase tersedia.
- Firebase Authentication Email/Password sudah aktif di Firebase Console.
- `flutter analyze` berhasil tanpa issue.
- `flutter test` berhasil dengan 2 test passed.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Auth Foundation dan Baseline Backend

Tujuan fitur:

- Membuat fondasi autentikasi backend dengan Firebase ID token.
- Membuat repository/service `users`.
- Membuat endpoint register profile, login token verification, current user, dan baseline responden.

File yang dibuat:

- `SIDIDI-be/functions/routes/auth.routes.js`
- `SIDIDI-be/functions/routes/users.routes.js`
- `SIDIDI-be/functions/public/javascripts/helper/asyncHandler.js`
- `SIDIDI-be/functions/public/javascripts/helper/validation.js`
- `SIDIDI-be/functions/public/javascripts/middleware/auth.middleware.js`
- `SIDIDI-be/functions/public/javascripts/repo/user.repo.js`
- `SIDIDI-be/functions/public/javascripts/service/auth.service.js`
- `SIDIDI-be/functions/public/javascripts/service/user.service.js`
- `SIDIDI-be/functions/public/documents/api-contract.md`
- `SIDIDI-be/functions/__tests__/app.test.js`

File yang diubah:

- `SIDIDI-be/functions/routes/index.js`
- `SIDIDI-be/functions/public/javascripts/DTO/response/apiResponse.js`
- `SIDIDI-be/functions/package.json`
- `SIDIDI-be/functions/package-lock.json`
- `README.md`
- `list.md`
- `summarize.md`

Endpoint baru:

- `POST /api/v1/auth/register`
- `POST /api/v1/auth/login`
- `GET /api/v1/auth/me`
- `PUT /api/v1/users/me/baseline`

Database yang digunakan:

- Collection `users`.

Catatan implementasi:

- Endpoint protected memakai header `Authorization: Bearer <firebase_id_token>`.
- `POST /api/v1/auth/register` membuat user role `responden`; flow admin belum dibuat.
- `PUT /api/v1/users/me/baseline` mengisi `age`, `heightCm`, `baselineWeightKg`, `baselineSystolic`, `baselineDiastolic`, dan mengubah `baselineCompleted` menjadi `true`.
- Test backend dibuat untuk health check dan protected endpoint tanpa token.
- `npm test -- --runInBand` berhasil.
- Dev server tidak dinyalakan.

## Dokumentasi Implementasi Task Firebase Credential dan Firestore Schema

Tujuan fitur:

- Menyelesaikan konfigurasi Firebase credential lokal dan mendetailkan schema Firestore awal agar backend auth/baseline dapat dibangun dengan kontrak data yang jelas.

File yang dibuat:

- `SIDIDI-be/functions/public/documents/firestore-schema.md`

File yang diubah:

- `SIDIDI-be/functions/public/javascripts/config/firebase.js`
- `SIDIDI-be/functions/firestore.indexes.json`
- `README.md`
- `list.md`
- `summarize.md`

Endpoint baru:

- Tidak ada endpoint baru.

Database yang digunakan:

- Firebase Firestore.
- Collection yang sudah didefinisikan: `users`, `foods`, `daily_food_logs`, `blood_pressures`, `weight_logs`, `recommendations`, `educations`, dan `compliance_scores`.

Catatan implementasi:

- `.env` dan `serviceAccountKey.json` lokal sudah valid.
- Firebase Admin dan Firestore client berhasil diinisialisasi.
- `serviceAccountKey.json` tetap tidak boleh dicatat ke Git.
- Schema lengkap dan index awal sudah terdokumentasi.
- Dev server tidak dinyalakan.
## Dokumentasi Implementasi Website Admin Lengkap

Tujuan fitur:

- Menjadikan website SIDIDI sebagai pusat kendali penelitian dan konten aplikasi responden.

File yang dibuat:

- `SIDIDI-web/components/admin/ContentManager.tsx`

File yang diubah:

- `SIDIDI-web/app/page.tsx`
- `SIDIDI-web/app/globals.css`
- `SIDIDI-web/services/adminApi.ts`
- `list.md`
- `summarize.md`

Fitur website:

- Filter dan pencarian responden, aktivasi/nonaktivasi akun, serta promosi responden menjadi admin.
- Detail responden dengan baseline, skor kepatuhan, grafik tekanan darah, grafik berat badan, dan histori makanan.
- Filter periode statistik dan aktivitas, hitung ulang skor kepatuhan, serta export CSV berdasarkan periode.
- CRUD makanan, resep, rekomendasi, dan artikel edukasi.
- Upload gambar resep dan edukasi memakai signed URL Firebase Storage.
- Timeout verifikasi sesi admin agar halaman tidak berhenti tanpa batas pada loader.

Catatan verifikasi:

- `npm run lint` berhasil.
- `npm run build` berhasil.
- Endpoint production `/api/v1/foods` berhasil merespons.
- Dev server sementara untuk pemeriksaan visual sudah dimatikan.
- Uji aksi admin terautentikasi secara langsung tetap memerlukan login akun admin aktif.
## Dokumentasi Sinkronisasi Profil Mobile ke Web

Tujuan fitur:

- Menyimpan perubahan nama, umur, dan tinggi responden ke Firestore agar data yang tampil di mobile dan web admin konsisten.

Endpoint baru:

- `PUT /api/v1/users/me/profile`

File yang diubah:

- `SIDIDI-be/functions/routes/users.routes.js`
- `SIDIDI-be/functions/public/javascripts/service/user.service.js`
- `SIDIDI-be/functions/public/javascripts/repo/user.repo.js`
- `SIDIDI-be/functions/public/documents/api-contract.md`
- `SIDIDI-be/functions/__tests__/app.test.js`
- `SIDIDI-fe/lib/features/auth/data/auth_repository.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_controller.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`

Catatan implementasi:

- Edit profil tidak lagi hanya menyimpan data ke `SharedPreferences`.
- Profil diperbarui di Firestore dan Firebase Authentication display name.
- Website admin akan menampilkan nama terbaru setelah data responden dimuat ulang.
- Endpoint telah dideploy ke Firebase Functions production revision `sididiapi-00003-vin`.
- Endpoint production tanpa token terverifikasi mengembalikan status `401`.
- Backend unit test: 29 passed; `flutter analyze` bersih; Flutter test: 2 passed.
## Dokumentasi Migrasi Konten Dummy ke Backend

Tujuan fitur:

- Menjadikan backend dan website admin sebagai satu-satunya sumber konten makanan, resep, rekomendasi, dan edukasi pada APK.

File yang dibuat:

- `SIDIDI-be/functions/public/documents/seed-content.json`
- `SIDIDI-be/functions/scripts/seed-content.js`

File yang diubah:

- `SIDIDI-be/functions/package.json`
- `SIDIDI-fe/lib/core/network/sididi_data_api.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/pubspec.yaml`
- `SIDIDI-fe/test/widget_test.dart`
- `list.md`
- `summarize.md`

Catatan implementasi:

- Seed production berhasil menambahkan 2 makanan, 3 resep, 2 rekomendasi, dan 5 artikel edukasi.
- Tiga gambar resep lokal diunggah ke Firebase Storage dan URL-nya disimpan di Firestore.
- APK mengambil makanan, resep, rekomendasi, serta edukasi melalui public content API.
- Beranda menampilkan rekomendasi admin dan artikel edukasi admin.
- Catatan menampilkan resep serta master makanan admin.
- Konten dummy dan fallback konten lokal dihapus dari APK; bila API kosong/gagal, aplikasi menampilkan empty state.
- Asset gambar resep tidak lagi dibundel ke APK.
- Script `npm run seed:content` bersifat idempotent.
- Production API terverifikasi berisi 10 makanan, 3 resep, 2 rekomendasi, dan 5 artikel edukasi.
- URL gambar resep production terverifikasi merespons `200 image/png`.
- `flutter analyze` bersih dan 2 Flutter test berhasil.
- Backend syntax check serta 29 backend test berhasil.
## Dokumentasi Penyempurnaan Detail Responden Web

Tujuan fitur:

- Membuat modal detail responden lebih luas, mudah dipindai, dan menampilkan tren asupan harian.

File yang diubah:

- `SIDIDI-web/app/page.tsx`
- `SIDIDI-web/app/globals.css`
- `list.md`
- `summarize.md`

Catatan implementasi:

- Modal detail menggunakan lebar hingga 1180 px dan tinggi hampir satu viewport.
- Header responden tetap terlihat ketika isi modal di-scroll.
- Grafik tekanan darah dan berat badan ditampilkan berdampingan pada desktop.
- Catatan makanan diagregasi per tanggal untuk grafik natrium, kalori, dan gula.
- Grafik asupan ditampilkan tiga kolom pada desktop dan satu kolom pada mobile.
- `npm run lint` dan `npm run build` berhasil.
## Dokumentasi Penerapan Logo Resmi SIDIDI

Tujuan fitur:

- Menggunakan logo resmi SIDIDI secara konsisten pada splash, auth, baseline, header aplikasi, dan ikon launcher.

File yang dibuat:

- `SIDIDI-fe/lib/core/widgets/sididi_logo.dart`

File yang diubah:

- `SIDIDI-fe/lib/core/constants/app_constants.dart`
- `SIDIDI-fe/lib/features/splash/presentation/splash_page.dart`
- `SIDIDI-fe/lib/features/auth/presentation/auth_page.dart`
- `SIDIDI-fe/lib/features/baseline/presentation/baseline_page.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-fe/pubspec.yaml`
- `SIDIDI-fe/web/manifest.json`
- Ikon launcher Android, iOS, dan Flutter web.

Catatan implementasi:

- `logo1.png` digunakan sebagai logo compact dan ikon launcher.
- `logo2.png` digunakan sebagai lockup lengkap pada login.
- Splash menampilkan logo, `SIDIDI`, serta kepanjangan `Sistem Informasi Digital Diet Inovatif`.
- `flutter analyze` bersih dan 2 Flutter test berhasil.
- Build APK debug berhasil di `SIDIDI-fe/build/app/outputs/flutter-apk/app-debug.apk`.
## Dokumentasi Carousel Rekomendasi Mobile

Tujuan fitur:

- Membuat kartu rekomendasi harian pada Beranda mobile bisa digeser manual dan otomatis bergerak berkala.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `list.md`
- `summarize.md`

Catatan implementasi:

- `RecommendationPanel` diubah menjadi `StatefulWidget`.
- Carousel memakai `ScrollController` dan `Timer.periodic` setiap 4 detik.
- Scroll horizontal mendukung touch, mouse, trackpad, dan stylus.
- Jika mencapai ujung daftar, carousel kembali ke awal.
- `flutter analyze` bersih dan 2 Flutter test berhasil.

## Dokumentasi Koreksi Data Perkembangan Mobile

Tujuan fitur:

- Membuat data Perkembangan mobile sesuai periode yang dipilih.
- Mode `Hari ini` hanya memakai konsumsi pada tanggal berjalan.
- Mode `7 hari` memakai akumulasi tujuh hari terakhir.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `list.md`
- `summarize.md`

Catatan implementasi:

- Beranda bagian `Sisa batas hari ini` dan `Makanan hari ini` kini memakai filter tanggal hari ini.
- Perkembangan mode `Hari ini` menghitung kalori, garam, gula, dan nutrisi dari log hari ini saja.
- Perkembangan mode `7 hari` menghitung target dan progres dari akumulasi tujuh hari terakhir.
- Chart `Rincian hari ini` memakai data per waktu makan, sedangkan chart `Tren 7 hari` memakai data per tanggal.
- Parser catatan makanan backend memakai `recordedAt`, lalu fallback ke `logDate`, supaya filter tanggal tidak keliru.
- `flutter analyze` bersih dan 2 Flutter test berhasil.

## Dokumentasi Koreksi Profil Mobile Per Akun

Tujuan fitur:

- Mencegah profil akun baru menampilkan nama, umur, tinggi, atau foto profil dari akun sebelumnya.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `list.md`
- `summarize.md`

Catatan implementasi:

- Key `SharedPreferences` profil sekarang memakai identitas user (`uid` atau email) sebagai scope.
- Default profil diambil dari `auth.user` akun yang sedang login sebelum membaca cache lokal.
- Foto profil lokal juga dipisahkan per akun.
- `flutter analyze` bersih dan 2 Flutter test berhasil.

## Dokumentasi MVP Foto Makanan Mobile

Tujuan fitur:

- Menambahkan alur foto makanan pada menu input makanan.
- Membuat hasil foto masuk sebagai field tambahan pada catatan makanan.
- Membantu user mengisi lebih dari satu makanan dari kandidat hasil foto.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-be/functions/public/javascripts/service/dailyFoodLog.service.js`
- `list.md`
- `summarize.md`

Catatan implementasi:

- Bottom sheet input makanan sekarang memiliki card `Foto makanan` dengan aksi `Kamera` dan `Galeri`.
- Foto yang dipilih tampil sebagai preview compact.
- Setelah foto dipilih, aplikasi menampilkan kandidat makanan dari master data agar user bisa mengonfirmasi ke `Menu terpilih`.
- `FoodLogDraft` memiliki field `photoScan`.
- Payload backend menyimpan metadata `mealPhoto` berisi `imageUrl`, `detectedItems`, dan `source`.
- Path lokal foto hanya disimpan di cache mobile, bukan dikirim ke backend.
- Deteksi gambar AI asli belum diaktifkan; kandidat saat ini memakai master data lokal sebagai MVP agar UI dan schema siap.
- Verifikasi: `flutter analyze`, `flutter test`, dan test backend Jest 29 test berhasil.

## Dokumentasi Integrasi Deteksi Foto Makanan Backend

Tujuan fitur:

- Menghubungkan foto makanan dari mobile ke backend agar analisis foto bisa dilakukan terpusat.
- Menyiapkan integrasi Gemini Vision melalui REST API `generateContent`.
- Menyediakan fallback katalog makanan jika `GEMINI_API_KEY` belum tersedia atau AI gagal memberi hasil.

File yang diubah:

- `SIDIDI-fe/lib/core/network/sididi_data_api.dart`
- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-be/functions/app.js`
- `SIDIDI-be/functions/index.js`
- `SIDIDI-be/functions/routes/daily-food-logs.routes.js`
- `SIDIDI-be/functions/public/javascripts/service/dailyFoodLog.service.js`
- `SIDIDI-be/functions/public/documents/firebase-functions-deploy.md`
- `SIDIDI-be/functions/.env.example`
- `SIDIDI-be/functions/__tests__/app.test.js`
- `list.md`
- `summarize.md`

Endpoint baru:

- `POST /api/v1/daily-food-logs/detect-photo`

Payload mobile:

```json
{
  "imageBase64": "...",
  "mimeType": "image/jpeg",
  "mealCategory": "sarapan"
}
```

Response:

```json
{
  "detections": [
    {
      "foodName": "Nasi merah",
      "servingLabel": "1 porsi",
      "confidence": 0.72,
      "caloriesKcal": 180,
      "sodiumMg": 10,
      "sugarGram": 0.2,
      "source": "gemini"
    }
  ],
  "source": "gemini",
  "reason": null,
  "detectionMessage": null
}
```

Catatan implementasi:

- Mobile membaca foto sebagai base64 lalu memanggil endpoint deteksi.
- Jika endpoint gagal, sesi token tidak tersedia, API key Gemini kosong, atau kuota Gemini habis, mobile menampilkan pesan penyebab dan meminta user memakai pencarian manual.
- Backend memakai `GEMINI_API_KEY` dan `GEMINI_MODEL` dari env.
- Firebase Function `sididiApi` sudah mengikat secret `GEMINI_API_KEY` melalui Firebase Functions Secret Manager.
- Local development memakai `SIDIDI_GEMINI_API_KEY` agar tidak overlap dengan secret production saat deploy.
- `SIDIDI_GEMINI_API_KEY` dipindahkan ke `.env.local` agar tidak ikut terkirim sebagai env biasa saat deploy.
- Default `GEMINI_MODEL` adalah `gemini-2.5-flash`.
- Default body JSON limit dinaikkan menjadi `4mb` melalui `SIDIDI_JSON_LIMIT`.
- Endpoint dilindungi Firebase token dan role `responden`.
- Verifikasi: `flutter analyze`, `flutter test`, `npm run check`, dan backend Jest 30 test berhasil.

## Dokumentasi Perbaikan Kandidat Foto Makanan

Tujuan fitur:

- Membuat kandidat hasil foto lebih jelas dan tidak terlihat sebagai hasil pasti ketika AI belum memberi hasil kuat.
- Mencegah foto ayam atau lauk lain menghasilkan kandidat acak seperti bubur/nasi ketika AI tidak aktif.

File yang diubah:

- `SIDIDI-fe/lib/features/home/presentation/home_page.dart`
- `SIDIDI-be/functions/public/javascripts/service/dailyFoodLog.service.js`
- `SIDIDI-be/functions/public/documents/seed-foods.json`
- `SIDIDI-be/functions/public/documents/seed-content.json`
- `list.md`
- `summarize.md`

Catatan implementasi:

- Kandidat foto tidak lagi tampil sebagai chip singkat.
- Kandidat tampil sebagai kartu dengan nama makanan, sumber `AI` atau `Perkiraan`, confidence bila tersedia, kalori, natrium, dan gula.
- Fallback kandidat acak dari mobile/backend dimatikan agar aplikasi tidak menyarankan makanan yang tidak tampak.
- Jika AI tidak berhasil membaca foto, UI menampilkan pesan agar user mencoba foto lebih terang/dekat atau memakai pencarian manual.
- Prompt Gemini diubah agar boleh mengembalikan estimasi makanan luar katalog, misalnya `Ayam goreng`, beserta estimasi nutrisi.
- Response AI estimasi diberi source `gemini_estimate` dan tetap tampil sebagai kandidat `AI`.
- Seed master makanan ditambah `Ayam goreng`.
- Backend sekarang mengembalikan `reason` dan `detectionMessage` saat Gemini gagal, termasuk kondisi `quota_exhausted`.
- Tes API Gemini lokal menunjukkan key aktif saat ini terkena `429 RESOURCE_EXHAUSTED` karena prepayment credits habis.
- User diberi arahan untuk memilih hanya makanan yang benar-benar ada di foto atau memakai pencarian manual.
- `flutter analyze`, `flutter test`, `npm run check`, dan backend Jest 30 test berhasil.

## Dokumentasi Tambahan Menu 7 Hari dan Lupa Password

- Fitur lupa password mobile sudah terhubung ke Firebase Auth saat app memakai `FirebaseBackendAuthRepository`.
- Tombol `Lupa password?` membuka bottom sheet reset dan memanggil `sendPasswordResetEmail`.
- Jika Firebase gagal inisialisasi dan app masuk `LocalDemoAuthRepository`, reset password hanya simulasi demo/offline.
- `resep/Tambahan Menu 7 hari.docx` sudah diekstrak menjadi seed rekomendasi harian.
- File seed baru: `SIDIDI-be/functions/public/documents/seed-seven-day-recommendations.json`.
- `npm run seed:resep` sekarang ikut menambahkan 7 dokumen `recommendations` dari menu hipertensi 7 hari.
- Seed production berhasil dijalankan dengan hasil `{ foods: 0, recipes: 0, recommendations: 7 }`.
- Endpoint production `/recommendations` terverifikasi mengembalikan 9 rekomendasi aktif: 2 rekomendasi lama dan 7 menu hipertensi baru.
