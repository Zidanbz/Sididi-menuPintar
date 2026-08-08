# Dokumen Pengisian Google Play Console — SIDIDI

**Tanggal audit:** 17 Juli 2026  
**Aplikasi:** SIDIDI — Sistem Informasi Digital Diet Inovatif  
**Package name:** `id.sididi.app`  
**Bahasa utama:** Indonesia (`id-ID`)

Dokumen ini adalah sumber jawaban siap salin untuk pengisian Google Play Console berdasarkan implementasi aplikasi saat ini. Jawaban bertanda **[WAJIB DIISI]** atau **[BLOCKER]** tidak boleh dikarang. Lengkapi atau perbaiki aplikasinya sebelum mengirim rilis untuk ditinjau.

## 1. Ringkasan keputusan

| Bagian | Jawaban SIDIDI |
|---|---|
| Jenis | Aplikasi |
| Gratis/berbayar | Gratis |
| Kategori | Medical |
| Target pengguna | Dewasa, responden penelitian usia 35–60 tahun |
| Target age group Play Console | 18 and over |
| Iklan | Tidak ada |
| Login diperlukan | Ya |
| Membuat akun di aplikasi | Ya |
| Fitur kesehatan | Ya |
| Penelitian subjek manusia | Ya |
| Aplikasi perangkat medis | Tidak |
| Health Connect | Tidak digunakan |
| Fitur finansial | Tidak ada |
| Aplikasi berita/majalah | Bukan |
| Aplikasi pemerintah | Bukan, kecuali ada penugasan resmi pemerintah |
| Data dikumpulkan | Ya |
| Data dibagikan | Tidak, **hanya jika** Gemini memakai layanan berbayar dan data tidak diberikan kepada pihak luar institusi |
| Enkripsi saat transit | Ya |
| Penghapusan akun/data | Belum tersedia; wajib dibuat sebelum production |
| Negara distribusi awal | Indonesia |
| Track yang disarankan saat ini | Internal testing, lalu closed testing |

## 2. Informasi yang wajib dilengkapi pemilik penelitian

Jangan menyimpan password asli akun reviewer di repository ini. Masukkan password hanya langsung ke Play Console.

- **[WAJIB DIISI] Nama legal institusi/pengembang:** `[NAMA INSTANSI/UNIVERSITAS]`
- **[WAJIB DIISI] Nama penanggung jawab penelitian:** `[NAMA PENELITI UTAMA]`
- **[WAJIB DIISI] Email publik dukungan dan privasi:** `[EMAIL RESMI INSTANSI]`
- **[WAJIB DIISI] Nomor telepon publik:** `[+62...]`
- **[WAJIB DIISI] Website institusi:** `[HTTPS URL]`
- **[WAJIB DIISI] URL kebijakan privasi:** `[HTTPS URL PUBLIK]`
- **[WAJIB DIISI] URL permintaan penghapusan akun:** `[HTTPS URL PUBLIK]`
- **[WAJIB DIISI] Nomor dan tanggal persetujuan komite etik/IRB:** `[NOMOR PERSETUJUAN]`
- **[WAJIB DIISI] Nama komite etik:** `[NAMA KOMITE ETIK]`
- **[WAJIB DIISI] Masa retensi data penelitian:** `[DURASI SESUAI PROTOKOL ETIK]`
- **[WAJIB DIISI] Email akun reviewer:** isi langsung di Play Console
- **[WAJIB DIISI] Password akun reviewer:** isi langsung di Play Console

## 3. Blocker sebelum rilis production

### 3.1 Akun developer harus bertipe Organization

SIDIDI adalah aplikasi kesehatan sekaligus penelitian subjek manusia. Google Play mewajibkan penyedia health apps dan Human Subjects Research apps mendaftar sebagai **Organization**, bukan akun personal. Pastikan nama organisasi, alamat legal, website, email domain organisasi, dan D-U-N-S konsisten.

### 3.2 Penghapusan akun dan seluruh data terkait belum tersedia

Aplikasi memungkinkan registrasi akun, tetapi kode saat ini hanya menyediakan logout dan penghapusan catatan makanan. Sebelum production, sediakan:

1. Jalur di aplikasi, misalnya `Profil > Pengaturan > Hapus akun dan data`.
2. Halaman web publik yang tetap dapat digunakan setelah aplikasi dihapus.
3. Proses penghapusan Firebase Authentication dan semua data UID terkait dari `users`, `daily_food_logs`, `blood_pressures`, `weight_logs`, `compliance_scores`, serta data lain yang terkait.
4. Penjelasan data yang dipertahankan, alasan legal/etik, dan durasinya.
5. Penghapusan cache lokal dan foto lokal saat akun dihapus.

Jangan memilih **Yes** pada pertanyaan dukungan penghapusan akun sampai mekanismenya benar-benar aktif.

### 3.3 Kebijakan privasi belum siap dipublikasikan

File `SIDIDI-fe/PRIVACY_POLICY.md` masih memiliki placeholder dan belum menjelaskan secara lengkap:

- identitas legal pengendali data dan kontak privasi;
- tinggi badan, berat badan, tekanan darah, catatan makanan, catatan bebas, dan hasil analisis;
- pengiriman foto makanan ke backend dan Gemini;
- perbedaan foto profil lokal dengan foto makanan yang dikirim untuk analisis;
- tujuan penelitian, dasar/persetujuan partisipan, pihak yang dapat melihat data, dan ekspor data;
- retensi dan penghapusan data;
- hak partisipan dan cara menarik persetujuan;
- penggunaan penyimpanan lokal pada perangkat;
- disclaimer bahwa hasil AI adalah perkiraan;
- tautan kebijakan privasi Firebase/Google dan Gemini yang relevan.

Kebijakan harus berada di URL HTTPS yang aktif, publik, tidak dibatasi wilayah, bukan PDF, dan juga dapat dibuka dari dalam aplikasi.

### 3.4 Persetujuan etik dan informed consent

Sebelum merekrut responden, siapkan bukti persetujuan komite etik/IRB atau dasar pengecualiannya. Aplikasi juga harus menampilkan informed consent yang menjelaskan tujuan, data yang dikumpulkan, risiko/manfaat, sifat sukarela, penarikan diri, kontak peneliti, dan persetujuan pemrosesan foto oleh AI bila fitur itu digunakan. Jangan menganggap tombol registrasi sebagai informed consent penelitian.

### 3.5 Gemini harus menggunakan paid tier untuk data responden

Foto makanan dikirim oleh backend ke Gemini. Pada free/unpaid tier, konten dapat digunakan Google untuk meningkatkan produknya. Hal tersebut tidak cocok untuk foto responden dan data penelitian kesehatan. Sebelum fitur diaktifkan untuk responden:

- gunakan project/API key Gemini **paid tier**;
- jangan membagikan log/dataset ke Google untuk product improvement;
- batasi log dan retensi;
- jangan kirim nama, email, UID, tekanan darah, atau metadata identitas ke prompt;
- tampilkan disclosure dan persetujuan sebelum foto pertama dikirim;
- sediakan pilihan input makanan manual tanpa mengunggah foto.

Jika tetap memakai free tier, deklarasi **Data shared** harus dievaluasi ulang dan kebijakan privasi harus menjelaskan penggunaan data oleh Google. Opsi ini tidak direkomendasikan.

### 3.6 Disclaimer kesehatan wajib terlihat

Tambahkan disclaimer pada deskripsi Play Store dan di dalam aplikasi:

> SIDIDI bukan perangkat medis dan tidak digunakan untuk mendiagnosis, mengobati, menyembuhkan, atau mencegah kondisi medis. Informasi dan estimasi dalam aplikasi bukan pengganti saran tenaga kesehatan. Konsultasikan keputusan medis kepada tenaga kesehatan yang berkualifikasi.

### 3.7 Kredensial dummy tidak boleh tertanam di form login production

Form login saat ini terisi otomatis dengan email dan password dummy. Hapus nilai default tersebut dari build production. Buat akun reviewer khusus dengan data sintetis, role `responden`, baseline lengkap, dan tanpa akses admin.

### 3.8 Data kesehatan lokal perlu diperkuat

Catatan kesehatan disimpan di `SharedPreferences` dan path foto disimpan secara lokal. Untuk production, gunakan penyimpanan terenkripsi untuk cache sensitif, tetapkan aturan Android backup/data extraction agar data kesehatan tidak ikut backup tanpa kontrol, dan hapus data lokal pada logout/penghapusan akun sesuai flow bisnis yang disepakati.

### 3.9 Artefak rilis dan aset belum konsisten

- APK yang ada di `SIDIDI-fe/release/playstore/` terbaca sebagai `0.1.0` (`versionCode 1`), sedangkan `pubspec.yaml` saat ini menyatakan `1.0.0+1`.
- Nama file AAB juga masih `SIDIDI-0.1.0+1-release.aab`.
- Belum tersedia aset Play Store berupa ikon 512×512, feature graphic 1024×500, dan screenshot siap unggah.
- Jika `versionCode 1` pernah diunggah, build berikutnya wajib memakai angka yang lebih besar.

Bangun AAB final dari commit yang sama dengan deklarasi dan uji kembali login, baseline, pencatatan, foto, notifikasi, logout, serta penghapusan akun.

## 4. Create app

Isi saat membuat aplikasi baru:

| Field | Nilai |
|---|---|
| Default language | Indonesian – `id-ID` |
| App or game | App |
| App name | SIDIDI |
| Free or paid | Free |
| Developer Program Policies | Centang setelah seluruh deklarasi sesuai |
| US export laws | Centang setelah diverifikasi oleh pemilik akun |

Setelah aplikasi pernah ditawarkan gratis, Google Play umumnya tidak mengizinkan aplikasi yang sama diubah menjadi berbayar. SIDIDI tidak memiliki billing atau pembelian dalam aplikasi.

## 5. Store settings

### App category

- **Application type:** App
- **Category:** Medical
- **Tags:** pilih maksimal lima yang benar-benar tersedia dan relevan di Console, dengan prioritas `Nutrition`, `Diet`, `Health tracking`, `Healthy eating`, dan `Recipes`. Jangan memilih tag yang tidak muncul atau tidak sesuai pengalaman aplikasi.

### Store listing contact details

- **Email:** `[EMAIL RESMI INSTANSI]` — wajib dan harus aktif
- **Phone:** `[+62...]`
- **Website:** `[HTTPS URL WEBSITE INSTANSI]`

### App availability

- **Countries/regions awal:** Indonesia
- **Device categories:** Phone dan tablet Android saja
- Jangan aktifkan Android TV, Wear OS, Automotive, atau XR karena aplikasi tidak dirancang untuk perangkat tersebut.

Untuk penelitian dengan responden yang diundang, gunakan closed testing selama UAT. Production hanya setelah protokol rekrutmen, persetujuan etik, privacy policy, dan account deletion siap.

## 6. Main store listing — teks siap salin

### App name

```text
SIDIDI
```

### Short description

```text
Pendamping diet dan pencatatan kesehatan untuk responden hipertensi
```

### Full description

```text
SIDIDI (Sistem Informasi Digital Diet Inovatif) adalah aplikasi pendamping bagi responden dewasa dalam penelitian hipertensi. Aplikasi membantu responden mencatat pola makan dan perkembangan kesehatan secara teratur selama mengikuti penelitian.

Fitur utama SIDIDI:
• Mencatat makanan harian untuk sarapan, makan siang, makan malam, dan camilan.
• Melihat ringkasan kalori, natrium, gula, dan nutrisi.
• Menyimpan catatan tekanan darah dan berat badan.
• Melihat perkembangan harian dan tujuh hari.
• Mengakses resep rendah garam, rekomendasi menu, dan edukasi kesehatan.
• Mengatur pengingat harian pada perangkat.
• Memilih foto makanan untuk memperoleh perkiraan jenis makanan dan nutrisi berbantuan AI. Hasil wajib diperiksa kembali oleh pengguna.

SIDIDI ditujukan untuk responden penelitian yang telah menerima penjelasan dan memberikan persetujuan untuk berpartisipasi. Data yang dicatat dapat diakses oleh tim penelitian yang berwenang sesuai protokol penelitian dan kebijakan privasi.

SIDIDI bukan perangkat medis dan tidak digunakan untuk mendiagnosis, mengobati, menyembuhkan, atau mencegah kondisi medis. Informasi dan estimasi dalam aplikasi bukan pengganti saran tenaga kesehatan. Konsultasikan keputusan medis kepada tenaga kesehatan yang berkualifikasi.
```

Jangan menambahkan klaim seperti “menurunkan hipertensi”, “mencegah penyakit”, “diagnosis otomatis”, atau “akurasi AI” tanpa bukti ilmiah dan persetujuan regulasi yang sesuai.

### Release name

```text
SIDIDI 1.0.0
```

### Release notes

```text
Rilis awal SIDIDI untuk responden penelitian hipertensi. Tersedia pencatatan makanan, ringkasan nutrisi, histori tekanan darah dan berat badan, resep, edukasi kesehatan, pengingat harian, serta perkiraan makanan dari foto.
```

## 7. Graphic assets

| Aset | Persyaratan | Status |
|---|---|---|
| App icon | PNG 32-bit, 512×512 px, maksimal 1 MB | Siap: `SIDIDI-fe/release/playstore-assets/sididi-app-icon-512.png` |
| Feature graphic | JPEG/PNG 24-bit tanpa alpha, 1024×500 px | Siap: `SIDIDI-fe/release/playstore-assets/sididi-feature-graphic-1024x500.jpg` |
| Phone screenshots | Minimal 2; disarankan 4–8 portrait 9:16 | **[BELUM ADA]** |
| Preview video | Opsional, URL YouTube publik/unlisted tanpa iklan | Tidak perlu untuk rilis awal |

Screenshot yang disarankan:

1. Login/identitas SIDIDI tanpa kredensial terlihat.
2. Beranda dan ringkasan nutrisi dengan data sintetis.
3. Catatan makanan dan rekomendasi resep.
4. Grafik perkembangan.
5. Profil, tekanan darah, dan berat badan dengan data sintetis.
6. Edukasi kesehatan atau reminder.

Jangan gunakan data responden nyata, email, nama lengkap, foto wajah, token, atau hasil kesehatan nyata pada screenshot.

## 8. App content

### 8.1 Privacy policy

- **Privacy policy URL:** `[HTTPS URL PUBLIK KEBIJAKAN PRIVASI]`
- URL harus menyebut `SIDIDI` dan nama legal developer yang sama dengan store listing.
- Tambahkan tautan yang sama di halaman login dan menu Profil/Bantuan.

### 8.2 Ads

Pertanyaan: **Does your app contain ads?**  
Jawaban: **No**

Tidak ditemukan SDK iklan atau tampilan iklan pada implementasi saat ini.

### 8.3 App access / Sign-in details

Pertanyaan: **Are all or some features restricted?**  
Jawaban: **All or some functionality is restricted**

Template instruksi reviewer:

```text
SIDIDI memerlukan login untuk membuka fitur responden.

Email: [MASUKKAN LANGSUNG DI PLAY CONSOLE]
Password: [MASUKKAN LANGSUNG DI PLAY CONSOLE]

Langkah akses:
1. Buka aplikasi dan tunggu splash screen selesai.
2. Pilih mode Login.
3. Masukkan email dan password reviewer di atas.
4. Akun reviewer sudah memiliki role responden dan baseline lengkap.
5. Setelah login, reviewer dapat membuka Beranda, Catatan, Perkembangan, dan Profil.

Tidak ada OTP, MFA, paywall, pembatasan lokasi, atau langkah khusus lain. Akun ini menggunakan data sintetis dan akan tetap aktif selama proses review. Jika fitur analisis foto sedang tidak tersedia, seluruh pencatatan makanan tetap dapat diuji melalui input manual.
```

Jangan memberi akun admin kepada reviewer. Pastikan kredensial benar-benar diuji pada build AAB yang diunggah.

### 8.4 Target audience and content

- **Target age group:** `18 and over` saja
- **Restrict minor access:** disarankan **Enable**, karena protokol aplikasi hanya untuk responden usia 35–60 tahun
- **Designed for children:** No
- **Store listing may appeal to children:** No
- **Families policy:** Tidak ikut program Families

Ubah kebijakan privasi yang saat ini hanya menyatakan “tidak ditujukan di bawah 13 tahun” menjadi “khusus responden dewasa dan tidak ditujukan bagi pengguna di bawah 18 tahun.”

### 8.5 Content rating (IARC)

Gunakan email resmi institusi. Untuk implementasi saat ini, jawab **No** pada bagian berikut:

- violence atau graphic violence;
- sexual content atau nudity;
- profanity atau crude humor;
- gambling, simulated gambling, atau kontes berhadiah;
- controlled substances, alkohol, atau tembakau;
- fear/horror;
- pembelian digital;
- berbagi lokasi pengguna;
- komunikasi publik antarpengguna;
- berbagi konten buatan pengguna kepada publik.

Pilih **Yes** hanya pada pertanyaan umum tentang konektivitas online bila Console menanyakannya, karena aplikasi mengakses backend, Firebase Authentication, konten resep/edukasi, dan Gemini. Rating final ditentukan otomatis oleh IARC; dengan konten saat ini hasil yang diharapkan adalah rating umum/rendah, tetapi jangan menetapkan rating sendiri.

### 8.6 News and magazine apps

Jawaban: **No, this is not a news or magazine app.**

Artikel edukasi kesehatan bukan berita dan bukan fungsi utama penerbitan jurnalistik.

### 8.7 Financial features

Jawaban: **My app doesn't provide any financial features.**

Tidak ada pembayaran, dompet, transfer, pinjaman, investasi, asuransi, reward points, atau financial advice.

### 8.8 Government apps

Jawaban default: **No.**

Jika SIDIDI dibuat atau diterbitkan atas nama instansi pemerintah, memakai lambang/otorisasi pemerintah, atau menyampaikan layanan pemerintah, ubah menjadi **Yes** dan siapkan bukti otorisasi. Status universitas negeri saja tidak otomatis boleh diklaim sebagai aplikasi pemerintah.

### 8.9 Health apps declaration

Pilih seluruh fitur berikut:

- **Activity and Fitness** — aplikasi mencatat berat badan.
- **Nutrition and Weight Management** — aplikasi mencatat makanan, nutrisi, dan rekomendasi diet.
- **Diseases and Conditions Management** — aplikasi mendukung pemantauan responden hipertensi.
- **Medical Reference and Education** — aplikasi menyediakan artikel edukasi dan resep terkait kesehatan.

Jawaban tambahan:

| Pertanyaan | Jawaban |
|---|---|
| Is this a regulated medical device app? | No |
| Does it connect to regulated medical hardware? | No |
| Does it use Health Connect? | No |
| Does it request Android health permissions? | No |
| Is it a Human Subjects Research app? | Yes |
| Does it diagnose or determine treatment? | No |
| Is informed consent obtained? | Yes, **hanya setelah flow consent benar-benar tersedia** |
| Ethics/IRB approval | `[NAMA KOMITE, NOMOR, TANGGAL]` |

Jika Console meminta penjelasan, gunakan:

```text
SIDIDI mendukung penelitian kesehatan pada responden dewasa usia 35–60 tahun dengan membantu pencatatan makanan, berat badan, dan tekanan darah. SIDIDI tidak mendiagnosis penyakit, tidak menentukan terapi, tidak terhubung ke perangkat medis, dan bukan perangkat medis. Partisipan menerima penjelasan penelitian dan memberikan informed consent sesuai persetujuan komite etik [NAMA KOMITE, NOMOR, TANGGAL]. Data hanya dapat diakses oleh tim penelitian yang berwenang sesuai protokol dan kebijakan privasi.
```

## 9. Data safety — jawaban yang direkomendasikan

Jawaban berikut berlaku setelah blocker penghapusan akun, kebijakan privasi, dan konfigurasi Gemini paid tier selesai.

### 9.1 Data collection and security

| Pertanyaan | Jawaban |
|---|---|
| Does your app collect or share user data? | Yes |
| Is all user data encrypted in transit? | Yes |
| Do you provide a way for users to request deletion? | Yes, **setelah mekanisme aktif** |
| Independent security review? | No, kecuali sudah ada audit independen yang memenuhi syarat |
| UPI payments badge? | No |

### 9.2 Data types

Pilih hanya data berikut:

| Kategori Play Console | Collected | Shared | Required/optional | Ephemeral | Tujuan |
|---|---:|---:|---|---:|---|
| Personal info — Name | Yes | No | Required | No | App functionality; Account management |
| Personal info — Email address | Yes | No | Required | No | App functionality; Account management; Fraud prevention/security |
| Personal info — User IDs | Yes | No | Required/automatic | No | App functionality; Account management; Fraud prevention/security |
| Personal info — Phone number | Yes | No | Optional | No | App functionality; Account management |
| Personal info — Other info | Yes | No | Required | No | App functionality; Analytics; Account management |
| Health and fitness — Health info | Yes | No | Required | No | App functionality; Analytics |
| Photos and videos — Photos | Yes | No | Optional | Yes untuk foto mentah | App functionality |
| App activity — Other user-generated content | Yes | No | Optional | No | App functionality |

Penjelasan pemetaan:

- **Other info:** usia pengguna.
- **Health info:** tinggi badan, berat badan, tekanan darah sistolik/diastolik, waktu pengukuran, catatan makanan, estimasi kalori/natrium/gula/nutrisi, dan perkembangan kesehatan.
- **Photos:** foto makanan dikirim sementara untuk analisis; foto profil saat ini hanya lokal, tetapi tipe Photos tetap harus dipilih karena fitur foto makanan.
- **Other user-generated content:** catatan bebas pada pencatatan makanan atau kesehatan.
- **Analytics untuk Health info/Other info:** data digunakan untuk statistik dan analisis penelitian. Ini bukan Firebase/Google Analytics.

Jangan pilih data berikut berdasarkan implementasi saat ini:

- location;
- address;
- race/ethnicity, religion, political belief, atau sexual orientation;
- financial info;
- messages;
- audio;
- files and documents;
- contacts atau calendar;
- browsing history;
- advertising ID;
- crash logs/diagnostics, karena Crashlytics tidak terpasang;
- in-app search history, karena pencarian makanan/resep tidak dikirim ke server;
- fitness activity/exercise, karena aplikasi tidak mencatat olahraga.

Catatan: Firebase Authentication otomatis memproses IP address dan user-agent untuk keamanan. Firebase UID sudah dideklarasikan sebagai **User IDs**. Evaluasi ulang **Device or other IDs**, diagnostics, dan analytics setiap kali menambah Firebase Analytics, Crashlytics, Performance Monitoring, FCM, App Check, atau SDK lain.

### 9.3 Kapan “Shared = No” tidak lagi benar

Ubah deklarasi sharing jika salah satu kondisi ini terjadi:

- Gemini menggunakan unpaid/free tier yang mengizinkan konten dipakai untuk peningkatan produk;
- foto, data kesehatan, atau data identitas diberikan kepada mitra di luar institusi/pengendali data;
- data diekspor ke sponsor, peneliti eksternal, rumah sakit, atau pihak lain yang bukan sekadar pemroses data atas instruksi institusi;
- SDK iklan/analytics pihak ketiga ditambahkan;
- data digunakan untuk pemasaran atau profiling di luar tujuan penelitian.

Firebase/Google Cloud dan Gemini paid tier dapat diperlakukan sebagai service provider hanya jika kontrak, konfigurasi, dan praktik aktual memang membatasi pemrosesan atas instruksi institusi.

### 9.4 Account deletion questions

Setelah fitur selesai, isi:

| Pertanyaan | Jawaban |
|---|---|
| Does the app allow users to create an account? | Yes |
| Can users request account deletion? | Yes |
| In-app deletion path | `Profil > Pengaturan > Hapus akun dan data` atau tautan langsung ke halaman web |
| Account deletion URL | `[HTTPS URL PUBLIK]` |
| Can users request deletion of some data without deleting account? | Yes, untuk catatan makanan; perluas ke data lain bila tersedia |

Halaman web penghapusan minimal harus menyebut SIDIDI dan developer, memverifikasi identitas pemohon secara aman, menjelaskan data yang dihapus/dipertahankan, durasi penyelesaian, serta tidak mewajibkan pengguna memasang ulang aplikasi.

## 10. Permissions dan deklarasi teknis

Permission yang terbaca pada APK rilis saat audit:

- `INTERNET`
- `ACCESS_NETWORK_STATE`
- `POST_NOTIFICATIONS`
- `RECEIVE_BOOT_COMPLETED`
- `VIBRATE`
- `READ_GSERVICES`
- permission receiver internal aplikasi

Jawaban praktis:

- **Sensitive/high-risk permissions declaration:** tidak diperlukan untuk daftar di atas.
- **Advertising ID declaration:** No; permission `com.google.android.gms.permission.AD_ID` tidak ditemukan.
- Kamera dan galeri digunakan melalui Android system picker/camera intent; APK tidak mendeklarasikan `CAMERA` atau storage permission.
- Jelaskan sebelum meminta notifikasi bahwa permission digunakan untuk reminder pencatatan kesehatan.
- `RECEIVE_BOOT_COMPLETED` diperlukan agar reminder terjadwal dapat dipulihkan setelah perangkat restart.

## 11. App bundle dan release checklist

Konfigurasi yang terverifikasi dari artefak/repository:

| Item | Nilai |
|---|---|
| Application ID | `id.sididi.app` |
| Minimum Android SDK | 24 |
| Target Android SDK | 36 |
| Version code artefak lama | 1 |
| Version name APK lama | `0.1.0` |
| Version di `pubspec.yaml` | `1.0.0+1` |
| Format upload | Android App Bundle (`.aab`) |

Checklist sebelum upload:

- [ ] Semua blocker pada Bagian 3 selesai.
- [ ] Akun Play Console adalah Organization dan data legal terverifikasi.
- [ ] Privacy policy publik dan tautan in-app aktif.
- [ ] Account/data deletion diuji end-to-end.
- [ ] Informed consent dan bukti komite etik siap.
- [ ] Gemini paid tier aktif, log tidak dibagikan, dan fallback manual bekerja.
- [ ] Nilai default email/password di halaman login dihapus.
- [ ] AAB dibangun ulang dari source final dengan version code unik.
- [ ] AAB ditandatangani release key yang aman; key tidak masuk Git.
- [ ] `flutter test` dan uji perangkat fisik lulus.
- [ ] Tidak ada data responden nyata di build, screenshot, log, atau akun reviewer.
- [ ] Akun reviewer aktif, baseline lengkap, dan menggunakan data sintetis.
- [ ] Icon, feature graphic, dan minimal dua screenshot sudah sesuai ukuran.
- [ ] Full description memuat disclaimer medis.
- [ ] Data safety sama dengan perilaku build dan backend production.
- [ ] Retensi/penghapusan data sama dengan protokol etik dan privacy policy.

Jika akun developer personal dibuat setelah 13 November 2023, jalankan closed test dengan minimal 12 tester yang tetap opted-in selama 14 hari berturut-turut sebelum mengajukan akses production.

## 12. Urutan pengisian yang disarankan

1. Verifikasi akun Organization dan identitas legal.
2. Selesaikan privacy policy, informed consent, dan account deletion.
3. Aktifkan Gemini paid tier atau nonaktifkan fitur foto dari build release.
4. Buat akun reviewer dan aset store listing.
5. Isi Store settings dan Main store listing.
6. Isi App access, Ads, Target audience, Content rating, Financial, News, Government, dan Health apps.
7. Isi Data safety terakhir setelah build dan backend final diaudit.
8. Upload AAB ke Internal testing dan lakukan smoke test.
9. Lanjutkan Closed testing/UAT.
10. Ajukan Production hanya setelah hasil UAT, keamanan, dan kepatuhan disetujui penanggung jawab penelitian.

## 13. Referensi resmi

- [Prepare your app for review — Play Console Help](https://support.google.com/googleplay/android-developer/answer/9859455)
- [Create and set up your app/store listing](https://support.google.com/googleplay/android-developer/answer/9859152)
- [Add preview assets](https://support.google.com/googleplay/android-developer/answer/9866151)
- [Data safety form](https://support.google.com/googleplay/android-developer/answer/10787469)
- [Account deletion requirements](https://support.google.com/googleplay/android-developer/answer/13327111)
- [Health Content and Services policy](https://support.google.com/googleplay/android-developer/answer/16679511)
- [Health apps declaration](https://support.google.com/googleplay/android-developer/answer/14738291)
- [Firebase data disclosure guidance](https://firebase.google.com/docs/android/play-data-disclosure)
- [Gemini Developer API pricing and data use](https://ai.google.dev/gemini-api/docs/pricing)
- [Gemini API Additional Terms](https://ai.google.dev/gemini-api/terms)
- [Financial features declaration](https://support.google.com/googleplay/android-developer/answer/13849271)
- [Target audience and content](https://support.google.com/googleplay/android-developer/answer/9867159)
- [Closed testing requirements for new personal accounts](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Play Console account requirements](https://support.google.com/googleplay/android-developer/answer/10788890)

---

**Catatan hukum:** dokumen ini adalah panduan teknis dan produk berdasarkan kode yang diaudit, bukan nasihat hukum atau pengganti penilaian komite etik. Penanggung jawab penelitian dan institusi tetap harus mengesahkan deklarasi, periode retensi, informed consent, serta dasar pemrosesan data sebelum publikasi.
