# list.md

File ini berisi planning pengembangan SIDIDI. Setiap task wajib diberi status agar progress project mudah dilanjutkan tanpa membaca riwayat chat.

## Status Legend

- `[x] SELESAI` - Task sudah dieksekusi, diverifikasi, dan dicatat di `summarize.md`.
- `[~] SEDANG` - Task sedang dikerjakan atau sebagian sudah ada, tetapi belum selesai sepenuhnya.
- `[ ] BELUM` - Task belum dikerjakan.

## Aturan Update

- Jika task selesai, ubah status menjadi `[x] SELESAI`.
- Jika task baru mulai dikerjakan, ubah status menjadi `[~] SEDANG`.
- Jika task belum disentuh, biarkan `[ ] BELUM`.
- Setelah task development selesai, update juga `summarize.md`.
- Jika task membuat endpoint, schema database, file baru, atau file berubah, catat detailnya di `summarize.md`.

## Phase 0 - Dokumentasi dan Fondasi Project

- [x] SELESAI - Menentukan nama project: SIDIDI.
- [x] SELESAI - Membuat `AGENT.md` sebagai aturan utama project.
- [x] SELESAI - Membuat `summarize.md` sebagai source of truth status project.
- [x] SELESAI - Membuat `README.md` untuk orientasi developer.
- [x] SELESAI - Membuat `.gitignore`.
- [x] SELESAI - Membuat struktur folder awal `SIDIDI-fe`, `SIDIDI-be`, dan `SIDIDI-web`.
- [x] SELESAI - Menyimpan referensi desain di `ref/app` dan `ref/web`.
- [ ] BELUM - Memutuskan apakah `agent.md` lama akan dihapus, dipertahankan, atau dijadikan pointer ke `AGENT.md`.

## Phase 1 - Backend Foundation

- [x] SELESAI - Membuat backend Express awal.
- [x] SELESAI - Mengubah folder backend menjadi pola `SIDIDI-be/functions` seperti referensi user.
- [x] SELESAI - Membuat response helper standar `success` dan `error`.
- [x] SELESAI - Membuat endpoint `GET /api/v1/health`.
- [x] SELESAI - Membuat konfigurasi awal Firebase Admin di `SIDIDI-be/functions/public/javascripts/config/firebase.js`.
- [x] SELESAI - Menghubungkan Firebase credential project asli.
- [x] SELESAI - Membuat middleware autentikasi Firebase token.
- [x] SELESAI - Membuat middleware error handler terstruktur dengan request ID, invalid JSON handling, dan pemetaan error Firestore.
- [x] SELESAI - Membuat service/repository Firestore untuk seluruh collection utama backend.
- [x] SELESAI - Mendetailkan schema Firestore per collection di `summarize.md`.
- [x] SELESAI - Mendetailkan kontrak API bisnis backend.

## Phase 2 - Authentication dan Baseline

- [x] SELESAI - Implementasi endpoint auth register.
- [x] SELESAI - Implementasi endpoint auth login atau token verification flow.
- [x] SELESAI - Implementasi role user dan flow bootstrap/pengelolaan akses admin.
- [x] SELESAI - Implementasi baseline data responden: umur, tinggi badan, berat badan awal, tekanan darah awal.
- [x] SELESAI - Membuat rule bahwa user tidak bisa masuk beranda sebelum baseline lengkap.
- [x] SELESAI - Membuat UI mobile registrasi.
- [x] SELESAI - Membuat UI mobile login.
- [x] SELESAI - Membuat UI mobile baseline onboarding.
- [x] SELESAI - Mengaktifkan Firebase Authentication Email/Password di Firebase Console.

## Phase 3 - Mobile App Responden

- [x] SELESAI - Membuat tampilan awal beranda mobile SIDIDI.
- [x] SELESAI - Menyiapkan theme mobile dengan gaya premium wellness dan modern healthcare berdasarkan referensi `ref/app`.
- [x] SELESAI - Membuat routing mobile feature-first untuk auth, baseline, dan beranda.
- [x] SELESAI - Membuat provider state untuk auth session.
- [x] SELESAI - Membuat bottom navigation mobile: Beranda, Catatan, Perkembangan, dan Profil.
- [x] SELESAI - Membuat UI statis Catatan Kesehatan sesuai referensi.
- [x] SELESAI - Membuat UI statis Perkembangan dengan grafik tekanan darah dan berat badan.
- [x] SELESAI - Membuat UI statis Profil dan Pengaturan.
- [x] SELESAI - Memperbaiki konfigurasi Android `MainActivity` untuk application id `id.sididi.app`.
- [x] SELESAI - Memoles UI mobile agar lebih eye-catching: theme, auth, baseline, hero Beranda, kartu catatan, dan bottom navigation.
- [x] SELESAI - Mengubah hero auth menjadi splash screen animasi smooth.
- [x] SELESAI - Menghapus hero besar Beranda dan membuat layout mobile lebih compact.
- [x] SELESAI - Mengubah auth agar default masuk ke mode login dengan akun dummy `s@gmail.com`.
- [x] SELESAI - Mengubah Catatan menjadi fokus input makanan dan batas hipertensi.
- [x] SELESAI - Memindahkan tekanan darah dan berat badan ke Profile.
- [x] SELESAI - Mengubah Perkembangan menjadi tab Kalori, Garam, Gula, dan Nutrisi.
- [x] SELESAI - Memindahkan sisa batas harian ke Beranda dan membuat input makanan serta resep lebih ter-highlight.
- [x] SELESAI - Mengecilkan typography mobile agar tampilan aplikasi lebih compact dan nyaman dibaca.
- [x] SELESAI - Menggabungkan skor kesehatan ke tengah panel sisa batas harian di Beranda.
- [x] SELESAI - Mengubah skor kesehatan menjadi overlay tengah pada grid 2x2 sisa batas harian.
- [x] SELESAI - Mengembalikan lingkaran persentase skor kesehatan ke gaya ring score sebelumnya.
- [x] SELESAI - Merapikan overlay skor kesehatan agar tidak menutup tulisan dan bordernya menyatu dengan kartu batas harian.
- [x] SELESAI - Revisi APK mobile: hapus skor kesehatan dashboard, hapus hero Catat makan dulu, rapikan appbar, perbaiki background, dan ubah tab Perkembangan menjadi kartu kategori.
- [x] SELESAI - Memperbaiki background hitam di belakang bottom navigation mobile.
- [x] SELESAI - Membuat flow input makanan FE untuk Pagi, Siang, Malam, dan Camilan dengan pilihan makanan, porsi, catatan, dan estimasi nutrisi.
- [x] SELESAI - Mengubah input makanan FE menjadi search dan multi-select dengan porsi berbeda untuk setiap makanan.
- [x] SELESAI - Mendesain ulang bottom sheet input makanan agar lebih eye-catching dan compact.
- [x] SELESAI - Menambahkan hint hasil nutrisi otomatis untuk menu rendah, aman, atau tinggi garam.
- [x] SELESAI - Mengubah kartu resep mobile menjadi kartu foto makanan yang eye-catching.
- [x] SELESAI - Memindahkan resep ke bagian atas Catatan dan mengubahnya menjadi daftar horizontal yang compact.
- [x] SELESAI - Memperbaiki asset bundle gambar resep dan mengecilkan kartu resep menjadi landscape compact.
- [x] SELESAI - Mengaktifkan gesture geser horizontal resep untuk touch, mouse, trackpad, dan stylus.
- [x] SELESAI - Menghapus judul dan deskripsi Catatan Makanan agar halaman Catatan lebih ringkas.
- [x] SELESAI - Membuat local state home summary yang menghitung batas harian dari catatan makanan.
- [x] SELESAI - Membuat halaman detail resep berisi gambar, nutrisi, bahan, dan langkah memasak.
- [x] SELESAI - Membuat riwayat makanan harian dengan aksi edit dan hapus.
- [x] SELESAI - Membuat Perkembangan FE harian dan 7 hari menggunakan data local/dummy.
- [x] SELESAI - Membuat form update dan riwayat tekanan darah serta berat badan di Profil.
- [x] SELESAI - Mengubah grafik Perkembangan menjadi line chart tren naik-turun.
- [x] SELESAI - Mengaktifkan tombol Update Data tekanan darah pada Beranda.
- [x] SELESAI - Mendesain ulang login screen agar lebih eye-catching, ringkas, dan user friendly.
- [x] SELESAI - Mengubah branding login agar tidak terlihat interaktif dan memperkaya background organik.
- [x] SELESAI - Mengganti seluruh branding mobile dan ikon launcher dengan logo resmi SIDIDI dari folder assets.
- [x] SELESAI - Mengubah splash screen menjadi logo SIDIDI dengan teks Sistem Informasi Digital Diet Inovatif.
- [x] SELESAI - Menghapus section tekanan darah terakhir dari Beranda karena tersedia di Profil.
- [x] SELESAI - Mengaktifkan pusat notifikasi FE dan aksi tandai dibaca.
- [x] SELESAI - Membuat flow lupa password FE.
- [x] SELESAI - Mengaktifkan edit profil lokal dan pengaturan Profil.
- [x] SELESAI - Menyinkronkan perubahan nama, umur, dan tinggi profil mobile ke backend agar tampil di web admin.
- [x] SELESAI - Membuat halaman histori kesehatan lengkap.
- [x] SELESAI - Membuat pencarian, filter, dan favorit resep lokal.
- [x] SELESAI - Menambahkan konfirmasi sebelum menghapus catatan makanan.
- [x] SELESAI - Mengaktifkan pengingat harian dan bantuan pada Profil.
- [x] SELESAI - Menghapus menu Hubungkan Alat dari Profil.
- [x] SELESAI - Membuat navigasi tanggal dan checklist waktu makan pada Catatan.
- [x] SELESAI - Membuat halaman tips kesehatan FE.
- [x] SELESAI - Menampilkan grafik tekanan darah dan berat badan pada histori kesehatan.
- [x] SELESAI - Menyimpan catatan makanan, tekanan darah, dan berat badan secara lokal dengan SharedPreferences.
- [x] SELESAI - Menyimpan profil, foto profil, favorit resep, reminder, dan status notifikasi secara lokal.
- [x] SELESAI - Mengaktifkan reset password melalui Firebase Authentication.
- [x] SELESAI - Mengaktifkan notifikasi sistem Android/iOS terjadwal untuk reminder harian.
- [x] SELESAI - Membuat upload foto profil dari galeri.
- [x] SELESAI - Mengubah grafik kesehatan agar memakai data riwayat pengguna.
- [x] SELESAI - Menambahkan validasi tekanan darah dan berat badan.
- [x] SELESAI - Membuat halaman detail artikel kesehatan dan fallback data lokal.
- [x] SELESAI - Membuat fitur catatan harian makanan berdasarkan kategori sarapan, makan siang, makan malam, dan camilan dengan persistence lokal dan backend.
- [x] SELESAI - Menyimpan snapshot makanan pada histori catatan harian lokal.
- [x] SELESAI - Membuat fitur update tekanan darah dengan penyimpanan lokal dan backend.
- [x] SELESAI - Membuat reminder kesehatan berkala melalui notifikasi sistem perangkat.
- [x] SELESAI - Membuat fitur update berat badan dengan penyimpanan lokal dan backend.
- [x] SELESAI - Membuat halaman laporan grafik tekanan darah, berat badan, natrium, kalori, gula, dan nutrisi pada FE.
- [x] SELESAI - Membuat halaman profil dan pengaturan responden pada FE.
- [x] SELESAI - Menghubungkan mobile app ke backend API untuk auth, baseline, catatan makanan, tekanan darah, berat badan, makanan, resep, rekomendasi, dan edukasi.
- [x] SELESAI - Memperbaiki Perkembangan dan ringkasan Beranda agar mode hari ini memakai konsumsi tanggal berjalan, sedangkan mode 7 hari memakai akumulasi tujuh hari terakhir.
- [x] SELESAI - Memperbaiki cache profil mobile agar nama, umur, tinggi, dan foto profil tersimpan per akun, bukan terbaca dari akun sebelumnya.
- [x] SELESAI - Membuat MVP foto makanan di input makanan mobile dengan preview foto, kandidat makanan, konfirmasi ke list makanan terpilih, dan field `mealPhoto` pada catatan makanan.
- [x] SELESAI - Memperjelas kandidat foto makanan dengan label AI/perkiraan, confidence, serta ringkasan kalori, natrium, dan gula per kandidat.
- [x] SELESAI - Menghapus fallback kandidat foto acak dan mengizinkan Gemini mengembalikan estimasi makanan di luar katalog seperti Ayam goreng.

## Phase 4 - Data Makanan dan Catatan Harian

- [x] SELESAI - Membuat endpoint master makanan `/api/v1/foods`.
- [x] SELESAI - Membuat endpoint catatan makanan harian `/api/v1/daily-food-logs`.
- [x] SELESAI - Membuat validasi kategori makanan: `sarapan`, `makan_siang`, `makan_malam`, `camilan`.
- [x] SELESAI - Membuat kalkulasi total natrium, gula, dan kalori harian.
- [x] SELESAI - Membuat fitur admin untuk mengelola data makanan.
- [x] SELESAI - Menentukan seed data makanan awal untuk kebutuhan penelitian.
- [x] SELESAI - Menyimpan metadata foto makanan dan kandidat hasil deteksi pada backend catatan makanan.
- [x] SELESAI - Membuat endpoint deteksi foto makanan Gemini-ready tanpa fallback kandidat acak.
- [x] SELESAI - Menghubungkan mobile input foto makanan ke endpoint deteksi backend.
- [x] SELESAI - Menyiapkan binding Firebase Functions Secret Manager untuk `GEMINI_API_KEY`.
- [x] SELESAI - Menambahkan `Ayam goreng` ke seed master makanan.
- [ ] BELUM - Mengaktifkan billing/prepayment Gemini API atau mengganti API key aktif agar deteksi foto AI tidak terkena `RESOURCE_EXHAUSTED`.

## Phase 5 - Tekanan Darah dan Berat Badan

- [x] SELESAI - Membuat endpoint tekanan darah `/api/v1/blood-pressures`.
- [x] SELESAI - Membuat endpoint berat badan `/api/v1/weight-logs`.
- [x] SELESAI - Membuat query tekanan darah terakhir per responden melalui urutan histori.
- [x] SELESAI - Membuat query histori tekanan darah per responden.
- [x] SELESAI - Membuat query histori berat badan per responden.
- [ ] BELUM - Menampilkan tekanan darah terakhir di beranda mobile dari data backend.
- [ ] BELUM - Menampilkan grafik tekanan darah dan berat badan di laporan mobile.

## Phase 6 - Rekomendasi dan Edukasi

- [x] SELESAI - Menyiapkan backend CRUD resep dengan `imageUrl` untuk gambar yang dikelola admin.
- [x] SELESAI - Membuat endpoint rekomendasi harian `/api/v1/recommendations`.
- [x] SELESAI - Membuat endpoint artikel edukasi `/api/v1/educations`.
- [x] SELESAI - Membuat tampilan rekomendasi harian di mobile dari backend.
- [x] SELESAI - Membuat carousel rekomendasi mobile bisa digeser manual dan bergerak otomatis berkala.
- [x] SELESAI - Membuat tampilan tips kesehatan di mobile dari backend.
- [x] SELESAI - Membuat fitur backend admin untuk mengelola rekomendasi.
- [x] SELESAI - Membuat fitur backend admin untuk mengelola artikel edukasi.

## Phase 7 - Web Dashboard Penelitian

- [x] SELESAI - Membuat tampilan awal dashboard web SIDIDI.
- [x] SELESAI - Membuat metric card dashboard.
- [x] SELESAI - Membuat chart awal tekanan darah dengan Recharts.
- [x] SELESAI - Membuat autentikasi dan guard role admin dashboard.
- [x] SELESAI - Menghubungkan dashboard web ke backend API production.
- [x] SELESAI - Membuat halaman daftar dan pencarian responden.
- [x] SELESAI - Membuat halaman/detail modal responden.
- [x] SELESAI - Membuat grafik tekanan darah per responden.
- [x] SELESAI - Membuat halaman statistik penelitian.
- [x] SELESAI - Membuat halaman log aktivitas responden.
- [x] SELESAI - Membuat fitur export CSV penelitian.
- [x] SELESAI - Membuat fitur filter tanggal dan segmentasi responden aktif/nonaktif.
- [x] SELESAI - Membuat kontrol status akun dan promosi role admin dari daftar responden.
- [x] SELESAI - Membuat detail histori responden: baseline, kepatuhan, tekanan darah, berat badan, dan makanan.
- [x] SELESAI - Memperbesar modal detail responden dan menambahkan grafik natrium, kalori, serta gula harian.
- [x] SELESAI - Membuat pengelolaan konten web untuk makanan, resep, rekomendasi, dan edukasi.
- [x] SELESAI - Menghubungkan upload gambar resep dan edukasi ke signed URL Firebase Storage.
- [x] SELESAI - Membuat aksi hitung ulang kepatuhan berdasarkan periode penelitian.

## Phase 8 - Compliance dan Analitik

- [x] SELESAI - Membuat collection dan persistence `compliance_scores`.
- [x] SELESAI - Membuat perhitungan kepatuhan pencatatan harian.
- [x] SELESAI - Membuat agregasi rata-rata tekanan darah.
- [x] SELESAI - Membuat agregasi rata-rata natrium.
- [x] SELESAI - Membuat agregasi rata-rata gula.
- [x] SELESAI - Membuat filter responden aktif dan tidak aktif.
- [x] SELESAI - Membuat indikator responden yang perlu follow-up.

## Phase 9 - Quality Assurance

- [x] SELESAI - Menjalankan syntax check backend awal.
- [x] SELESAI - Menjalankan `flutter test` awal.
- [x] SELESAI - Menjalankan `npm run build` untuk web awal.
- [x] SELESAI - Membuat test backend: 28 route/protection/helper test dan 4 Firebase Auth/Firestore Emulator integration test.
- [x] SELESAI - Membuat test mobile untuk auth dan baseline flow.
- [ ] BELUM - Membuat test web untuk dashboard component.
- [x] SELESAI - Memitigasi vulnerability dependency backend dan mencatat risiko dependency transitif Firebase terbaru.
- [ ] BELUM - Menyelesaikan atau memitigasi vulnerability dependency web.
- [x] SELESAI - Menyamakan peer dependency ESLint dengan Next.js 16 dan menambahkan flat config.

## Phase 10 - Release Preparation

- [x] SELESAI - Membuat konfigurasi Firebase Functions production backend.
- [x] SELESAI - Membuat dokumentasi deployment backend.
- [x] SELESAI - Deploy backend Express ke Firebase Functions Gen 2 sebagai `sididiApi`.
- [ ] BELUM - Membuat dokumentasi deployment web dashboard.
- [ ] BELUM - Membuat dokumentasi build mobile app.
- [x] SELESAI - Menyiapkan Firebase project production `sididi-menupintar` untuk backend Functions.
- [ ] BELUM - Menyiapkan checklist UAT untuk 100-200 responden.
- [ ] BELUM - Menyiapkan dokumentasi penggunaan untuk admin penelitian.
- [ ] BELUM - Menyiapkan dokumentasi penggunaan untuk responden.

## Current Recommendation

Task berikutnya yang paling disarankan:

1. Jalankan mobile auth live dengan Firebase Auth asli dan backend production.
2. Lakukan UAT website admin menggunakan akun admin aktif dan data penelitian riil.
3. Siapkan deployment website admin dan dokumentasi penggunaan admin.
