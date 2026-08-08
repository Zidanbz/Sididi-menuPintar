class AppConstants {
  const AppConstants._();

  static const appName = 'SIDIDI';
  static const appFullName = 'Sistem Informasi Digital Diet Inovatif';
  static const apiBaseUrl = String.fromEnvironment(
    'SIDIDI_API_BASE_URL',
    defaultValue:
        'https://asia-southeast2-sididi-menupintar.cloudfunctions.net/sididiApi/api/v1',
  );
  static const sodiumDailyLimitMg = 2000;
  static const sugarDailyLimitG = 50;
  static const calorieDailyTarget = 1800;
}
