import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sididi/features/auth/data/auth_repository.dart';
import 'package:sididi/core/widgets/sididi_logo.dart';
import 'package:sididi/main.dart';

void main() {
  Future<void> enterApp(WidgetTester tester) async {
    await tester.pumpAndSettle();
    final enterButton = find.byKey(const Key('enter-sididi-button'));
    await tester.ensureVisible(enterButton);
    await tester.pumpAndSettle();
    await tester.tap(enterButton);
    await tester.pumpAndSettle();
  }

  testWidgets('shows SIDIDI welcome splash before auth page', (tester) async {
    await tester.pumpWidget(
      SididiRoot(authRepository: LocalDemoAuthRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('SIDIDI'), findsOneWidget);
    expect(find.text('MENU PINTAR HIPERTENSI'), findsOneWidget);
    expect(find.text('TIM PENELITI SIDIDI'), findsOneWidget);
    expect(find.text('Universitas Muslim Indonesia'), findsOneWidget);
    expect(find.byKey(const Key('enter-sididi-button')), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsNothing);
  });

  testWidgets('starts on auth page', (tester) async {
    await tester.pumpWidget(
      SididiRoot(authRepository: LocalDemoAuthRepository()),
    );
    await enterApp(tester);

    expect(find.byType(SididiLogo), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
    expect(find.text('s@gmail.com'), findsOneWidget);
    expect(find.text('Masuk dan lanjut catatan'), findsNothing);
    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.textContaining('Pendamping sehat'), findsOneWidget);

    final passwordField = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('auth-password-field')),
        matching: find.byType(EditableText),
      ),
    );
    expect(passwordField.obscureText, isTrue);
    await tester.tap(find.byKey(const Key('toggle-password-visibility')));
    await tester.pumpAndSettle();
    final visiblePasswordField = tester.widget<EditableText>(
      find.descendant(
        of: find.byKey(const Key('auth-password-field')),
        matching: find.byType(EditableText),
      ),
    );
    expect(visiblePasswordField.obscureText, isFalse);

    await tester.tap(find.byKey(const Key('forgot-password-button')));
    await tester.pumpAndSettle();
    expect(find.text('Reset password'), findsOneWidget);
    Navigator.of(tester.element(find.text('Reset password'))).pop();
    await tester.pumpAndSettle();

    final authModeToggle = find.byKey(const Key('toggle-auth-mode'));
    await tester.scrollUntilVisible(
      authModeToggle,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(authModeToggle);
    await tester.pumpAndSettle();
    expect(find.text('Buat akun SIDIDI'), findsOneWidget);
  });

  testWidgets('logs in, completes baseline, then opens home tabs',
      (tester) async {
    await tester.pumpWidget(
      SididiRoot(authRepository: LocalDemoAuthRepository()),
    );
    await enterApp(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Lengkapi data awal'), findsOneWidget);

    final saveBaselineButton =
        find.widgetWithText(FilledButton, 'Simpan Data Awal');
    await tester.dragUntilVisible(
      saveBaselineButton,
      find.byType(Scrollable).first,
      const Offset(0, -500),
    );
    await tester.tap(saveBaselineButton);
    await tester.pumpAndSettle();

    expect(find.textContaining('Selamat Pagi'), findsOneWidget);
    expect(find.text('Sisa batas hari ini'), findsOneWidget);
    expect(find.text('Skor Kesehatan'), findsNothing);
    await tester.tap(find.byKey(const Key('open-notifications')).first);
    await tester.pumpAndSettle();
    expect(find.text('Notifikasi'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Makanan hari ini'), 500);
    expect(find.text('Makanan hari ini'), findsOneWidget);
    expect(find.text('Tekanan Darah Terakhir'), findsNothing);

    await tester.tap(find.text('Catatan'));
    await tester.pumpAndSettle();
    expect(find.text('Catatan Makanan'), findsNothing);
    expect(
      find.text('Input makanan dan pilih resep rendah garam untuk hari ini.'),
      findsNothing,
    );
    expect(find.text('Catat makan dulu'), findsNothing);
    expect(find.text('Input makanan hari ini'), findsOneWidget);
    expect(find.text('Resep menu rendah garam'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-recipe-library')));
    await tester.pumpAndSettle();
    expect(find.text('Rekomendasi harian'), findsOneWidget);
    expect(find.byKey(const Key('recipe-search-field')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Belum ada resep dari admin.'), findsOneWidget);
    await tester.tap(find.text('Beranda'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perkembangan'));
    await tester.pumpAndSettle();
    expect(find.text('Perkembangan Asupan'), findsOneWidget);
    expect(find.text('Pilih kategori untuk melihat progres dan saran harian.'),
        findsOneWidget);
    expect(find.text('Kalori'), findsWidgets);
    expect(find.text('Hari ini'), findsOneWidget);
    expect(find.text('7 hari'), findsOneWidget);
    final progressScroll = find
        .ancestor(
          of: find.text('Perkembangan Asupan'),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.byKey(const Key('intake-line-chart')),
      400,
      scrollable: progressScroll,
    );
    expect(find.byKey(const Key('intake-line-chart')), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil Ibu'), findsWidgets);
    expect(find.text('Pemantauan tubuh'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-profile-button')));
    await tester.pumpAndSettle();
    expect(find.text('Edit profil'), findsWidgets);
    Navigator.of(tester.element(find.text('Edit profil').last)).pop();
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('update-Tekanan darah terakhir')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('systolic-field')), '118');
    await tester.enterText(find.byKey(const Key('diastolic-field')), '78');
    await tester.tap(find.byKey(const Key('save-health-metric')));
    await tester.pumpAndSettle();
    expect(find.text('118/78'), findsOneWidget);
  });
}
