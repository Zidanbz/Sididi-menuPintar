# sididi

A new Flutter project.

## Menjalankan project dari SSD ExFAT di macOS

macOS membuat file metadata AppleDouble (`._*`) pada volume ExFAT. File ini
dapat terbaca sebagai resource Android dan menyebabkan
`parseDebugLocalResources` gagal. Gunakan wrapper berikut agar output build
ditulis ke cache internal macOS:

```bash
./tool/flutter_exfat.sh run
```

Perintah Flutter lain juga dapat diteruskan melalui wrapper:

```bash
./tool/flutter_exfat.sh test test/widget_test.dart
./tool/flutter_exfat.sh build apk --debug
./tool/flutter_exfat.sh clean
```

Jika terdapat folder `build` biasa, wrapper memindahkannya ke folder backup di
`$TMPDIR` sebelum membuat symlink. Wrapper tidak menghapus source aplikasi.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
