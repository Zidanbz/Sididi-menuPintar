import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/network/sididi_data_api.dart';
import '../../../core/widgets/sididi_logo.dart';
import '../../auth/presentation/auth_controller.dart';

class BloodPressureEntry {
  const BloodPressureEntry({
    this.backendId,
    required this.systolic,
    required this.diastolic,
    required this.label,
  });

  final String? backendId;
  final int systolic;
  final int diastolic;
  final String label;

  String get value => '$systolic/$diastolic';

  Map<String, dynamic> toJson() => {
        'backendId': backendId,
        'systolic': systolic,
        'diastolic': diastolic,
        'label': label,
      };

  factory BloodPressureEntry.fromBackend(Map<String, dynamic> json) {
    return BloodPressureEntry(
      backendId: json['id'] as String?,
      systolic: (json['systolic'] as num).round(),
      diastolic: (json['diastolic'] as num).round(),
      label: _dateLabel(json['measuredAt']?.toString()),
    );
  }

  factory BloodPressureEntry.fromJson(Map<String, dynamic> json) {
    return BloodPressureEntry(
      backendId: json['backendId'] as String?,
      systolic: json['systolic'] as int,
      diastolic: json['diastolic'] as int,
      label: json['label'] as String,
    );
  }
}

class WeightEntry {
  const WeightEntry({this.backendId, required this.value, required this.label});

  final String? backendId;
  final double value;
  final String label;

  Map<String, dynamic> toJson() =>
      {'backendId': backendId, 'value': value, 'label': label};

  factory WeightEntry.fromJson(Map<String, dynamic> json) {
    return WeightEntry(
      backendId: json['backendId'] as String?,
      value: (json['value'] as num).toDouble(),
      label: json['label'] as String,
    );
  }

  factory WeightEntry.fromBackend(Map<String, dynamic> json) {
    return WeightEntry(
      backendId: json['id'] as String?,
      value: (json['weightKg'] as num).toDouble(),
      label: _dateLabel(json['measuredAt']?.toString()),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _foodLogsKey = 'sididi_food_logs';
  static const _bloodPressureKey = 'sididi_blood_pressure';
  static const _weightKey = 'sididi_weight';

  int _selectedIndex = 0;
  final SididiDataApi _dataApi = SididiDataApi();
  final List<FoodLogDraft> _foodLogs = [];
  final List<FoodItem> _foodItems = [];
  final List<RecipeData> _recipes = [];
  final List<RecommendationData> _recommendations = [];
  final List<EducationData> _educations = [];
  final List<BloodPressureEntry> _bloodPressureHistory = const [
    BloodPressureEntry(systolic: 120, diastolic: 80, label: 'Hari ini, 08:00'),
    BloodPressureEntry(systolic: 122, diastolic: 82, label: '28 Mei 2026'),
  ].toList();
  final List<WeightEntry> _weightHistory = const [
    WeightEntry(value: 62, label: 'Hari ini'),
    WeightEntry(value: 62.4, label: '30 Mei 2026'),
  ].toList();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await _loadLocalData();
    await Future.wait([_loadRemoteData(), _loadRemoteContent()]);
  }

  Future<void> _loadRemoteContent() async {
    try {
      final results = await Future.wait([
        _dataApi.foods(),
        _dataApi.recipes(),
        _dataApi.recommendations(),
        _dataApi.educations(),
      ]);
      if (!mounted) return;
      setState(() {
        _foodItems
          ..clear()
          ..addAll(results[0].map(FoodItem.fromBackend));
        _recipes
          ..clear()
          ..addAll(results[1].map(RecipeData.fromBackend));
        _recommendations
          ..clear()
          ..addAll(results[2].map(RecommendationData.fromBackend));
        _educations
          ..clear()
          ..addAll(results[3].map(EducationData.fromBackend));
      });
    } catch (_) {
      // Empty states remain visible when the public content API is unavailable.
    }
  }

  Future<void> _loadRemoteData() async {
    try {
      final results = await Future.wait([
        _dataApi.foodLogs(),
        _dataApi.bloodPressures(),
        _dataApi.weightLogs(),
      ]);
      if (!mounted) return;
      setState(() {
        _foodLogs
          ..clear()
          ..addAll(results[0].map(FoodLogDraft.fromBackend));
        _bloodPressureHistory
          ..clear()
          ..addAll(results[1].map(BloodPressureEntry.fromBackend));
        _weightHistory
          ..clear()
          ..addAll(results[2].map(WeightEntry.fromBackend));
      });
      await _persistLocalData();
    } catch (_) {
      // Local data remains available while offline or when using demo auth.
    }
  }

  Future<void> _loadLocalData() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final foodJson = preferences.getString(_foodLogsKey);
      final bloodPressureJson = preferences.getString(_bloodPressureKey);
      final weightJson = preferences.getString(_weightKey);
      if (!mounted) return;
      setState(() {
        if (foodJson != null) {
          _foodLogs
            ..clear()
            ..addAll(
              (jsonDecode(foodJson) as List<dynamic>).map((entry) =>
                  FoodLogDraft.fromJson(entry as Map<String, dynamic>)),
            );
        }
        if (bloodPressureJson != null) {
          _bloodPressureHistory
            ..clear()
            ..addAll(
              (jsonDecode(bloodPressureJson) as List<dynamic>).map(
                (entry) => BloodPressureEntry.fromJson(
                  entry as Map<String, dynamic>,
                ),
              ),
            );
        }
        if (weightJson != null) {
          _weightHistory
            ..clear()
            ..addAll(
              (jsonDecode(weightJson) as List<dynamic>).map((entry) =>
                  WeightEntry.fromJson(entry as Map<String, dynamic>)),
            );
        }
      });
    } catch (_) {
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Data lokal lama tidak dapat dibaca. Aplikasi memakai data awal.',
            ),
          ),
        );
      });
    }
  }

  Future<void> _persistLocalData() async {
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.setString(
        _foodLogsKey,
        jsonEncode(_foodLogs.map((log) => log.toJson()).toList()),
      ),
      preferences.setString(
        _bloodPressureKey,
        jsonEncode(
            _bloodPressureHistory.map((entry) => entry.toJson()).toList()),
      ),
      preferences.setString(
        _weightKey,
        jsonEncode(_weightHistory.map((entry) => entry.toJson()).toList()),
      ),
    ]);
  }

  void _saveFoodLog(FoodLogDraft log, {FoodLogDraft? replacing}) {
    setState(() {
      if (replacing != null) {
        final index = _foodLogs.indexOf(replacing);
        if (index >= 0) {
          _foodLogs[index] = log;
          return;
        }
      }
      _foodLogs.add(log);
    });
    _persistLocalData();
    _syncFoodLog(log, replacing: replacing);
  }

  Future<void> _syncFoodLog(FoodLogDraft log, {FoodLogDraft? replacing}) async {
    try {
      final result = replacing?.backendId == null
          ? await _dataApi.createFoodLog(log.toBackend())
          : await _dataApi.updateFoodLog(
              replacing!.backendId!, log.toBackend());
      if (!mounted) return;
      final synced = FoodLogDraft.fromBackend(result);
      final nextLog = synced.hasDetailedNutrition || !log.hasDetailedNutrition
          ? synced
          : log.copyWith(backendId: synced.backendId);
      setState(() {
        final index = _foodLogs.indexOf(log);
        if (index >= 0) _foodLogs[index] = nextLog;
      });
      _persistLocalData();
    } catch (_) {
      // The local draft will be retried manually on the next edit.
    }
  }

  void _deleteFoodLog(FoodLogDraft log) {
    setState(() => _foodLogs.remove(log));
    _persistLocalData();
    if (log.backendId != null) {
      _dataApi.deleteFoodLog(log.backendId!).catchError((_) {});
    }
  }

  void _addBloodPressure(BloodPressureEntry entry) {
    setState(() => _bloodPressureHistory.insert(0, entry));
    _persistLocalData();
    _syncBloodPressure(entry);
  }

  Future<void> _syncBloodPressure(BloodPressureEntry entry) async {
    try {
      final result = await _dataApi.createBloodPressure({
        'systolic': entry.systolic,
        'diastolic': entry.diastolic,
        'measuredAt': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      setState(() {
        final index = _bloodPressureHistory.indexOf(entry);
        if (index >= 0) {
          _bloodPressureHistory[index] = BloodPressureEntry.fromBackend(result);
        }
      });
      _persistLocalData();
    } catch (_) {}
  }

  void _addWeight(WeightEntry entry) {
    setState(() => _weightHistory.insert(0, entry));
    _persistLocalData();
    _syncWeight(entry);
  }

  Future<void> _syncWeight(WeightEntry entry) async {
    try {
      final result = await _dataApi.createWeightLog({
        'weightKg': entry.value,
        'measuredAt': DateTime.now().toIso8601String(),
      });
      if (!mounted) return;
      setState(() {
        final index = _weightHistory.indexOf(entry);
        if (index >= 0) _weightHistory[index] = WeightEntry.fromBackend(result);
      });
      _persistLocalData();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF1),
      body: AppBackground(
        child: SafeArea(
          child: IndexedStack(
            index: _selectedIndex,
            children: [
              WellnessHomeTab(
                auth: auth,
                foodLogs: _foodLogs,
                recommendations: _recommendations,
                educations: _educations,
                onOpenFoodNotes: () => setState(() => _selectedIndex = 1),
              ),
              HealthNotesTab(
                auth: auth,
                foodLogs: _foodLogs,
                foodItems: _foodItems,
                recipes: _recipes,
                onSaveFoodLog: _saveFoodLog,
                onDeleteFoodLog: _deleteFoodLog,
              ),
              ProgressTab(auth: auth, foodLogs: _foodLogs),
              ProfileTab(
                auth: auth,
                bloodPressureHistory: _bloodPressureHistory,
                weightHistory: _weightHistory,
                onAddBloodPressure: _addBloodPressure,
                onAddWeight: _addWeight,
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: AppBackground(
        child: _SididiNavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
        ),
      ),
    );
  }
}

class AppBackground extends StatelessWidget {
  const AppBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFEAF8F0),
            Color(0xFFFFFAF1),
            Color(0xFFF8EEF1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: CustomPaint(
        painter: const AppBackgroundPainter(),
        child: child,
      ),
    );
  }
}

class WellnessHomeTab extends StatelessWidget {
  const WellnessHomeTab({
    required this.auth,
    required this.foodLogs,
    required this.recommendations,
    required this.educations,
    required this.onOpenFoodNotes,
    super.key,
  });

  final AuthController auth;
  final List<FoodLogDraft> foodLogs;
  final List<RecommendationData> recommendations;
  final List<EducationData> educations;
  final VoidCallback onOpenFoodNotes;

  @override
  Widget build(BuildContext context) {
    final todayLogs = _logsForToday(foodLogs);
    final targets = NutritionTargets.forAge(auth.user?.age);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      children: [
        AppHeader(title: 'Selamat Pagi, ${_firstName(auth.user?.fullName)}'),
        const SizedBox(height: 14),
        HypertensionLimitPanel(foodLogs: todayLogs, targets: targets),
        const SizedBox(height: 12),
        HomeFoodShortcutPanel(
          foodLogs: todayLogs,
          onOpenFoodNotes: onOpenFoodNotes,
        ),
        const SizedBox(height: 14),
        if (recommendations.isNotEmpty) ...[
          RecommendationPanel(recommendations: recommendations),
          const SizedBox(height: 14),
        ],
        HealthTipsPanel(educations: educations),
      ],
    );
  }
}

class HealthNotesTab extends StatefulWidget {
  const HealthNotesTab({
    required this.auth,
    required this.foodLogs,
    required this.foodItems,
    required this.recipes,
    required this.onSaveFoodLog,
    required this.onDeleteFoodLog,
    super.key,
  });

  final AuthController auth;
  final List<FoodLogDraft> foodLogs;
  final List<FoodItem> foodItems;
  final List<RecipeData> recipes;
  final void Function(FoodLogDraft log, {FoodLogDraft? replacing})
      onSaveFoodLog;
  final ValueChanged<FoodLogDraft> onDeleteFoodLog;

  @override
  State<HealthNotesTab> createState() => _HealthNotesTabState();
}

class _HealthNotesTabState extends State<HealthNotesTab> {
  DateTime _selectedDate = DateTime.now();

  List<FoodLogDraft> get _selectedLogs => widget.foodLogs
      .where((log) => DateUtils.isSameDay(log.recordedDate, _selectedDate))
      .toList();

  void _openRecipe(RecipeData recipe) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeDetailPage(recipe: recipe),
      ),
    );
  }

  Future<void> _openFoodInput(
    BuildContext context, {
    required String mealTitle,
    required String mealSubtitle,
    FoodLogDraft? existingLog,
  }) async {
    final result = await showModalBottomSheet<FoodLogDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return FoodInputSheet(
          mealTitle: mealTitle,
          mealSubtitle: mealSubtitle,
          initialDraft: existingLog,
          recordedDate: _selectedDate,
          foodItems: widget.foodItems,
        );
      },
    );

    if (result == null || !context.mounted) {
      return;
    }

    widget.onSaveFoodLog(result, replacing: existingLog);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${result.items.length} makanan tersimpan untuk ${result.mealTitle}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      children: [
        AppHeader(
            title: 'Selamat Pagi, ${_firstName(widget.auth.user?.fullName)}'),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(child: SectionTitle('Resep menu rendah garam')),
            TextButton.icon(
              key: const Key('open-recipe-library'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RecipeLibraryPage(recipes: widget.recipes),
                ),
              ),
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Lihat semua'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (widget.recipes.isEmpty)
          const ContentEmptyState(
            icon: Icons.restaurant_menu,
            text: 'Belum ada resep dari admin.',
          )
        else
          SizedBox(
            height: 128,
            child: ScrollConfiguration(
              key: const Key('recipe-scroll-configuration'),
              behavior: const MaterialScrollBehavior().copyWith(
                dragDevices: {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                  PointerDeviceKind.stylus,
                },
                scrollbars: false,
              ),
              child: ListView(
                key: const Key('recipe-horizontal-list'),
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                clipBehavior: Clip.none,
                children: [
                  for (final recipe in widget.recipes.take(6)) ...[
                    SizedBox(
                      width: 220,
                      child: RecipeSuggestionCard(
                        recipe: recipe,
                        onTap: () => _openRecipe(recipe),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 20),
        DateNavigationBar(
          selectedDate: _selectedDate,
          onPrevious: () => setState(() {
            _selectedDate = _selectedDate.subtract(const Duration(days: 1));
          }),
          onNext: DateUtils.isSameDay(_selectedDate, DateTime.now())
              ? null
              : () => setState(() {
                    _selectedDate = _selectedDate.add(const Duration(days: 1));
                  }),
        ),
        const SizedBox(height: 10),
        MealChecklist(logs: _selectedLogs),
        const SizedBox(height: 18),
        const SectionTitle('Input makanan hari ini'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MealInputButton(
                title: 'Pagi',
                subtitle: 'Sarapan',
                icon: Icons.wb_sunny_outlined,
                color: const Color(0xFFFFE8A3),
                iconColor: const Color(0xFF9A6A00),
                onPressed: () => _openFoodInput(
                  context,
                  mealTitle: 'Pagi',
                  mealSubtitle: 'Sarapan',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MealInputButton(
                title: 'Siang',
                subtitle: 'Makan siang',
                icon: Icons.restaurant,
                color: const Color(0xFFD9F4E5),
                iconColor: const Color(0xFF005447),
                onPressed: () => _openFoodInput(
                  context,
                  mealTitle: 'Siang',
                  mealSubtitle: 'Makan siang',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MealInputButton(
                title: 'Malam',
                subtitle: 'Makan malam',
                icon: Icons.nightlight_outlined,
                color: const Color(0xFFDDE6FF),
                iconColor: const Color(0xFF3557A6),
                onPressed: () => _openFoodInput(
                  context,
                  mealTitle: 'Malam',
                  mealSubtitle: 'Makan malam',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: MealInputButton(
                title: 'Camilan',
                subtitle: 'Lainnya',
                icon: Icons.local_cafe_outlined,
                color: const Color(0xFFFFD9D7),
                iconColor: const Color(0xFFA20F22),
                onPressed: () => _openFoodInput(
                  context,
                  mealTitle: 'Camilan',
                  mealSubtitle: 'Lainnya',
                ),
              ),
            ),
          ],
        ),
        if (_selectedLogs.isNotEmpty) ...[
          const SizedBox(height: 20),
          const SectionTitle('Riwayat makanan'),
          const SizedBox(height: 10),
          for (final log in _selectedLogs.reversed) ...[
            FoodLogHistoryCard(
              log: log,
              onEdit: () => _openFoodInput(
                context,
                mealTitle: log.mealTitle,
                mealSubtitle: log.mealSubtitle,
                existingLog: log,
              ),
              onDelete: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Hapus catatan?'),
                    content: Text(
                      'Catatan ${log.mealTitle.toLowerCase()} akan dihapus.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        key: const Key('confirm-delete-food-log'),
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Hapus'),
                      ),
                    ],
                  ),
                );
                if (confirmed != true || !context.mounted) {
                  return;
                }
                widget.onDeleteFoodLog(log);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${log.mealTitle} dihapus')),
                );
              },
            ),
            const SizedBox(height: 8),
          ],
        ],
      ],
    );
  }
}

class ProgressTab extends StatefulWidget {
  const ProgressTab({
    required this.auth,
    required this.foodLogs,
    super.key,
  });

  final AuthController auth;
  final List<FoodLogDraft> foodLogs;

  @override
  State<ProgressTab> createState() => _ProgressTabState();
}

class _ProgressTabState extends State<ProgressTab> {
  int _selectedIndex = 0;
  bool _weekly = false;

  @override
  Widget build(BuildContext context) {
    final scopedLogs = _weekly
        ? _logsForLastSevenDays(widget.foodLogs)
        : _logsForToday(widget.foodLogs);
    final targets = NutritionTargets.forAge(widget.auth.user?.age);
    final items = _buildProgressItems(
      scopedLogs,
      targets: targets,
      days: _weekly ? 7 : 1,
    );
    final selected = items[_selectedIndex];
    final trend = _buildIntakeTrend(
      widget.foodLogs,
      selected.kind,
      targets: targets,
      isWeekly: _weekly,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      children: [
        AppHeader(
            title: 'Selamat Pagi, ${_firstName(widget.auth.user?.fullName)}'),
        const SizedBox(height: 20),
        const Text(
          'Perkembangan Asupan',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: Color(0xFF075747),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Pilih kategori untuk melihat progres dan saran harian.',
          style: TextStyle(
            fontSize: 14,
            color: Color(0xFF5B625A),
          ),
        ),
        const SizedBox(height: 16),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Hari ini')),
            ButtonSegment(value: true, label: Text('7 hari')),
          ],
          selected: {_weekly},
          onSelectionChanged: (selection) {
            setState(() => _weekly = selection.first);
          },
        ),
        const SizedBox(height: 14),
        ProgressCategoryGrid(
          items: items,
          selectedIndex: _selectedIndex,
          onSelected: (index) => setState(() => _selectedIndex = index),
        ),
        const SizedBox(height: 14),
        IntakeProgressPanel(
          title: selected.title,
          value: selected.value,
          unit: selected.unit,
          target: selected.target,
          progress: selected.progress,
          icon: selected.icon,
          color: selected.color,
          notes: selected.notes,
        ),
        const SizedBox(height: 14),
        WeeklyIntakeTrend(
          item: selected,
          isWeekly: _weekly,
          values: trend.values,
          labels: trend.labels,
        ),
      ],
    );
  }
}

enum IntakeMetric { calories, salt, sugar, nutrition }

class IntakeProgressData {
  const IntakeProgressData({
    required this.kind,
    required this.title,
    required this.value,
    required this.unit,
    required this.target,
    required this.progress,
    required this.icon,
    required this.color,
    required this.notes,
  });

  final IntakeMetric kind;
  final String title;
  final String value;
  final String unit;
  final String target;
  final double progress;
  final IconData icon;
  final Color color;
  final List<String> notes;
}

List<IntakeProgressData> _buildProgressItems(
  List<FoodLogDraft> foodLogs, {
  required NutritionTargets targets,
  required int days,
}) {
  final safeDays = math.max(1, days);
  final calorieTarget = targets.calories * safeDays;
  final sodiumTarget = targets.sodiumMg * safeDays;
  final sugarTarget = targets.sugarGram * safeDays;
  final calories = foodLogs.totalCalories;
  final sodium = foodLogs.totalSodiumMg;
  final sugar = foodLogs.totalSugarGram;
  final nutrition = _nutritionCompleteness(foodLogs, targets, days: safeDays);
  final dailyScore = _dailyNutritionStatus(foodLogs, targets);

  return [
    IntakeProgressData(
      kind: IntakeMetric.calories,
      title: 'Kalori',
      value: '$calories',
      unit: 'kkal',
      target: safeDays == 1
          ? 'Target ${targets.calories} kkal'
          : 'Target $calorieTarget kkal',
      progress: (calories / calorieTarget).clamp(0, 1.2).toDouble(),
      icon: Icons.local_fire_department_outlined,
      color: const Color(0xFFE85D4F),
      notes: [
        'Target mengikuti AKG perempuan ${targets.ageGroup}.',
        calories < calorieTarget * .7
            ? 'Kalori masih rendah; tambahkan ubi, nasi, oatmeal, atau sumber energi sehat.'
            : calories > calorieTarget * 1.1
                ? 'Kalori melewati rentang ideal; kurangi porsi gorengan dan minuman manis.'
                : 'Kalori berada di rentang yang baik untuk hari ini.',
      ],
    ),
    IntakeProgressData(
      kind: IntakeMetric.salt,
      title: 'Garam',
      value: sodium.round().toString(),
      unit: 'mg natrium',
      target: safeDays == 1
          ? 'Batas ${targets.sodiumMg.round()} mg/hari'
          : 'Batas ${sodiumTarget.round()} mg/7 hari',
      progress: (sodium / sodiumTarget).clamp(0, 1.2).toDouble(),
      icon: Icons.water_drop_outlined,
      color: const Color(0xFF005447),
      notes: [
        sodium <= sodiumTarget * .8
            ? 'Natrium masih hijau, pertahankan pilihan rendah garam.'
            : sodium <= sodiumTarget
                ? 'Natrium mulai mendekati batas; jangan tambah penyedap atau saus asin.'
                : 'Natrium tinggi; kurangi makanan asin dan makanan kemasan.',
        'Gunakan bawang putih, jahe, serai, tomat, atau jeruk nipis untuk memperkuat rasa.',
      ],
    ),
    IntakeProgressData(
      kind: IntakeMetric.sugar,
      title: 'Gula',
      value: sugar.toStringAsFixed(1),
      unit: 'g',
      target: safeDays == 1
          ? 'Batas ${targets.sugarGram.round()}g/hari'
          : 'Batas ${sugarTarget.round()}g/7 hari',
      progress: (sugar / sugarTarget).clamp(0, 1.2).toDouble(),
      icon: Icons.cookie_outlined,
      color: const Color(0xFFC94B56),
      notes: [
        sugar <= sugarTarget
            ? 'Gula masih dalam batas SIDIDI.'
            : 'Gula melewati batas; batasi teh/kopi manis dan minuman kemasan.',
        'Pilih air putih dan buah utuh dibanding minuman manis.',
      ],
    ),
    IntakeProgressData(
      kind: IntakeMetric.nutrition,
      title: 'Nutrisi',
      value: foodLogs.isEmpty
          ? 'Belum ada'
          : nutrition >= .8
              ? 'Cukup'
              : '${(nutrition * 5).round()}/5',
      unit: '',
      target: safeDays == 1
          ? dailyScore.title
          : 'Rata-rata protein, karbo, lemak, serat, kalium',
      progress: nutrition.toDouble(),
      icon: Icons.eco_outlined,
      color: const Color(0xFF2D7DD2),
      notes: _nutritionNotes(foodLogs, targets),
    ),
  ];
}

class ProfileTab extends StatefulWidget {
  const ProfileTab({
    required this.auth,
    required this.bloodPressureHistory,
    required this.weightHistory,
    required this.onAddBloodPressure,
    required this.onAddWeight,
    super.key,
  });

  final AuthController auth;
  final List<BloodPressureEntry> bloodPressureHistory;
  final List<WeightEntry> weightHistory;
  final ValueChanged<BloodPressureEntry> onAddBloodPressure;
  final ValueChanged<WeightEntry> onAddWeight;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  late String _displayName;
  String _age = '42';
  String _height = '162';
  String? _photoPath;

  String get _profileOwnerKey {
    final user = widget.auth.user;
    final raw = user?.uid.isNotEmpty == true
        ? user!.uid
        : user?.email.isNotEmpty == true
            ? user!.email
            : 'guest';
    return raw.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
  }

  String get _profileNameKey => 'sididi_profile_${_profileOwnerKey}_name';
  String get _profileAgeKey => 'sididi_profile_${_profileOwnerKey}_age';
  String get _profileHeightKey => 'sididi_profile_${_profileOwnerKey}_height';
  String get _profilePhotoKey => 'sididi_profile_${_profileOwnerKey}_photo';

  String get _authName {
    final name = widget.auth.user?.fullName.trim();
    return name == null || name.isEmpty ? 'Ibu SIDIDI' : name;
  }

  String get _authAge => (widget.auth.user?.age ?? 42).toString();

  String get _authHeight {
    final height = widget.auth.user?.heightCm ?? 162;
    return height % 1 == 0
        ? height.toStringAsFixed(0)
        : height.toStringAsFixed(1);
  }

  @override
  void initState() {
    super.initState();
    _resetProfileFromAuth();
    _loadProfile();
  }

  @override
  void didUpdateWidget(covariant ProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldUser = oldWidget.auth.user;
    final nextUser = widget.auth.user;
    final changedUser = oldUser?.uid != nextUser?.uid ||
        oldUser?.email != nextUser?.email ||
        oldUser?.fullName != nextUser?.fullName ||
        oldUser?.age != nextUser?.age ||
        oldUser?.heightCm != nextUser?.heightCm;
    if (changedUser) {
      _resetProfileFromAuth();
      _loadProfile();
    }
  }

  void _resetProfileFromAuth() {
    _displayName = _authName;
    _age = _authAge;
    _height = _authHeight;
    _photoPath = null;
  }

  Future<void> _loadProfile() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _displayName = preferences.getString(_profileNameKey) ?? _authName;
      _age = preferences.getString(_profileAgeKey) ?? _authAge;
      _height = preferences.getString(_profileHeightKey) ?? _authHeight;
      _photoPath = preferences.getString(_profilePhotoKey);
    });
  }

  Future<void> _pickPhoto() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 78,
      maxWidth: 900,
    );
    if (image == null || !mounted) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_profilePhotoKey, image.path);
    setState(() => _photoPath = image.path);
  }

  Future<void> _editProfile() async {
    final name = TextEditingController(text: _displayName);
    final age = TextEditingController(text: _age);
    final height = TextEditingController(text: _height);
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          18,
          18,
          18,
          MediaQuery.viewInsetsOf(context).bottom + 18,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SectionTitle('Edit profil'),
            const SizedBox(height: 14),
            TextField(
              key: const Key('profile-name-field'),
              controller: name,
              decoration: const InputDecoration(labelText: 'Nama'),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: age,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Umur'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: height,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Tinggi cm'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('save-profile-edit'),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Simpan profil'),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      final nextName = name.text.trim();
      final nextAge = int.tryParse(age.text.trim());
      final nextHeight = double.tryParse(height.text.trim());
      if (nextName.length < 2 || nextAge == null || nextHeight == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('Nama, umur, dan tinggi wajib valid.')),
          );
        }
        name.dispose();
        age.dispose();
        height.dispose();
        return;
      }
      final updated = await widget.auth.updateProfile(
        fullName: nextName,
        age: nextAge,
        heightCm: nextHeight,
      );
      if (!updated || !mounted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                widget.auth.errorMessage ?? 'Profil gagal diperbarui.',
              ),
            ),
          );
        }
        name.dispose();
        age.dispose();
        height.dispose();
        return;
      }
      final preferences = await SharedPreferences.getInstance();
      await Future.wait([
        preferences.setString(_profileNameKey, nextName),
        preferences.setString(_profileAgeKey, nextAge.toString()),
        preferences.setString(_profileHeightKey, nextHeight.toString()),
      ]);
      if (!mounted) return;
      setState(() {
        _displayName = nextName;
        _age = nextAge.toString();
        _height = nextHeight.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil disinkronkan.')),
      );
    }
    name.dispose();
    age.dispose();
    height.dispose();
  }

  Future<void> _openBloodPressureInput(BuildContext context) async {
    final result = await showModalBottomSheet<BloodPressureEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const BloodPressureInputSheet(),
    );
    if (result != null) {
      widget.onAddBloodPressure(result);
    }
  }

  Future<void> _openWeightInput(BuildContext context) async {
    final result = await showModalBottomSheet<WeightEntry>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const WeightInputSheet(),
    );
    if (result != null) {
      widget.onAddWeight(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final latestBloodPressure = widget.bloodPressureHistory.firstOrNull;
    final latestWeight = widget.weightHistory.firstOrNull;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      children: [
        const AppHeader(title: 'Profil Ibu'),
        const SizedBox(height: 24),
        Center(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 118,
                height: 118,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F6EF),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 5),
                ),
                child: _photoPath == null
                    ? const Icon(
                        Icons.person,
                        size: 70,
                        color: Color(0xFF075747),
                      )
                    : ClipOval(
                        child: Image.file(
                          File(_photoPath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.person,
                            size: 70,
                            color: Color(0xFF075747),
                          ),
                        ),
                      ),
              ),
              Positioned(
                right: -2,
                bottom: 8,
                child: IconButton.filled(
                  key: const Key('pick-profile-photo'),
                  tooltip: 'Pilih foto profil',
                  onPressed: _pickPhoto,
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF08725D),
                  ),
                  icon: const Icon(Icons.edit, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Text(
            _displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFF20251F),
            ),
          ),
        ),
        Center(
          child: TextButton.icon(
            key: const Key('edit-profile-button'),
            onPressed: _editProfile,
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Edit profil'),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ProfileChip(label: '$_age Tahun'),
            const SizedBox(width: 10),
            ProfileChip(label: '$_height cm'),
          ],
        ),
        const SizedBox(height: 28),
        const SectionTitle('Pemantauan tubuh'),
        const SizedBox(height: 12),
        ProfileHealthActionCard(
          title: 'Tekanan darah terakhir',
          value: latestBloodPressure?.value ?? 'Belum ada',
          unit: latestBloodPressure == null ? '' : 'mmHg',
          note: latestBloodPressure?.label ??
              'Ketuk untuk mencatat tekanan darah',
          icon: Icons.monitor_heart_outlined,
          color: const Color(0xFFD9F4E5),
          iconColor: const Color(0xFF005447),
          onPressed: () => _openBloodPressureInput(context),
        ),
        const SizedBox(height: 10),
        ProfileHealthActionCard(
          title: 'Berat badan terakhir',
          value: latestWeight?.value.toStringAsFixed(1) ?? 'Belum ada',
          unit: latestWeight == null ? '' : 'kg',
          note: latestWeight?.label ?? 'Ketuk untuk mencatat berat badan',
          icon: Icons.scale_outlined,
          color: const Color(0xFFFFE8A3),
          iconColor: const Color(0xFF9A6A00),
          onPressed: () => _openWeightInput(context),
        ),
        const SizedBox(height: 18),
        HealthHistoryPanel(
          bloodPressureHistory: widget.bloodPressureHistory,
          weightHistory: widget.weightHistory,
        ),
        const SizedBox(height: 24),
        const SectionTitle('Target Kesehatan'),
        const SizedBox(height: 16),
        const TargetCard(
          label: 'TARGET TEKANAN DARAH',
          value: '120/80',
          unit: 'mmHg',
          icon: Icons.favorite,
          progress: 0.85,
        ),
        const SizedBox(height: 14),
        const TargetCard(
          label: 'TARGET BERAT BADAN',
          value: '62',
          unit: 'kg',
          icon: Icons.monitor_weight,
          progress: 0.60,
        ),
        const SizedBox(height: 24),
        const SectionTitle('Pengaturan'),
        const SizedBox(height: 16),
        const SettingsPanel(),
        const SizedBox(height: 24),
        TextButton(
          onPressed: widget.auth.isLoading ? null : () => widget.auth.signOut(),
          child: const Text(
            'Keluar Akun',
            style: TextStyle(
              color: Color(0xFFE02020),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class AppHeader extends StatelessWidget {
  const AppHeader({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .82),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x147A6550),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF005447), Color(0xFF11A378)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: SididiLogo(),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SIDIDI',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF7A6550),
                  ),
                ),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF005447),
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            key: const Key('open-notifications'),
            tooltip: 'Notifikasi',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsPage(),
                ),
              );
            },
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
    );
  }
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  static const _readKey = 'sididi_notification_read';
  final List<bool> _read = [false, false, true];

  @override
  void initState() {
    super.initState();
    _loadReadState();
  }

  Future<void> _loadReadState() async {
    final preferences = await SharedPreferences.getInstance();
    final values = preferences.getStringList(_readKey);
    if (values == null || !mounted) return;
    setState(() {
      for (var index = 0;
          index < math.min(values.length, _read.length);
          index++) {
        _read[index] = values[index] == 'true';
      }
    });
  }

  Future<void> _persistReadState() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      _readKey,
      _read.map((value) => '$value').toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    const items = [
      (
        Icons.restaurant_menu,
        'Waktunya mencatat makan siang',
        'Tambahkan menu agar batas harian tetap terpantau.',
        '12:00',
      ),
      (
        Icons.water_drop_outlined,
        'Asupan garam masih aman',
        'Pertahankan pilihan menu rendah garam hari ini.',
        '10:20',
      ),
      (
        Icons.monitor_heart_outlined,
        'Pengukuran tersimpan',
        'Tekanan darah terakhir berhasil diperbarui.',
        'Kemarin',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifikasi'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                for (var index = 0; index < _read.length; index++) {
                  _read[index] = true;
                }
              });
              _persistReadState();
            },
            child: const Text('Tandai dibaca'),
          ),
        ],
      ),
      body: AppBackground(
        child: ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final item = items[index];
            return InkWell(
              onTap: () {
                setState(() => _read[index] = true);
                _persistReadState();
              },
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: _softCardDecoration(radius: 18).copyWith(
                  color: _read[index]
                      ? Colors.white.withValues(alpha: .82)
                      : const Color(0xFFE2F7ED),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleIcon(
                      icon: item.$1,
                      color: const Color(0xFFD9F4E5),
                      iconColor: const Color(0xFF005447),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF20251F),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.$3,
                            style: const TextStyle(
                              color: Color(0xFF66726D),
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      item.$4,
                      style: const TextStyle(
                        color: Color(0xFF66726D),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class NutritionMiniCard extends StatelessWidget {
  const NutritionMiniCard({
    required this.title,
    required this.value,
    required this.target,
    required this.progress,
    required this.icon,
    required this.color,
    super.key,
  });

  final String title;
  final String value;
  final String target;
  final double progress;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _softCardDecoration(radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF3C4740),
                  ),
                ),
              ),
              Icon(icon, size: 18, color: const Color(0xFF3C4740)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF075747),
                ),
              ),
              const Spacer(),
              Text(
                target,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3C4740),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ProgressLine(value: progress, color: color),
        ],
      ),
    );
  }
}

class NutritionWideCard extends StatelessWidget {
  const NutritionWideCard({
    required this.title,
    required this.value,
    required this.target,
    required this.progress,
    required this.icon,
    super.key,
  });

  final String title;
  final String value;
  final String target;
  final double progress;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _softCardDecoration(radius: 22),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3C4740),
                ),
              ),
              const Spacer(),
              Icon(icon, size: 18, color: const Color(0xFF3C4740)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF075747),
                ),
              ),
              const Spacer(),
              Text(
                target,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF3C4740),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ProgressLine(value: progress, color: const Color(0xFF076653)),
        ],
      ),
    );
  }
}

class HomeFoodShortcutPanel extends StatelessWidget {
  const HomeFoodShortcutPanel({
    required this.foodLogs,
    required this.onOpenFoodNotes,
    super.key,
  });

  final List<FoodLogDraft> foodLogs;
  final VoidCallback onOpenFoodNotes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF005447), Color(0xFF08725D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22005447),
            blurRadius: 20,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Makanan hari ini',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Icon(Icons.restaurant_menu, color: Color(0xFFFFD469)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            foodLogs.isEmpty
                ? 'Belum ada makanan tercatat hari ini.'
                : '${foodLogs.length} waktu makan, ${foodLogs.totalCalories} kkal tercatat.',
            style: const TextStyle(
              color: Color(0xDFFFFFFF),
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FoodShortcutTile(
                  title: foodLogs.isEmpty ? 'Mulai input' : 'Tambah makanan',
                  subtitle: 'Pagi - malam',
                  icon: Icons.add_circle_outline,
                  color: const Color(0xFFFFD469),
                  onPressed: onOpenFoodNotes,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FoodShortcutTile(
                  title: 'Lihat catatan',
                  subtitle: '${foodLogs.length} tersimpan',
                  icon: Icons.history,
                  color: const Color(0xFFBDEDD7),
                  onPressed: onOpenFoodNotes,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RecommendationPanel extends StatefulWidget {
  const RecommendationPanel({required this.recommendations, super.key});

  final List<RecommendationData> recommendations;

  @override
  State<RecommendationPanel> createState() => _RecommendationPanelState();
}

class _RecommendationPanelState extends State<RecommendationPanel> {
  final _controller = ScrollController();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  @override
  void didUpdateWidget(covariant RecommendationPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recommendations.length != widget.recommendations.length) {
      _startAutoScroll();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    _timer?.cancel();
    if (widget.recommendations.length <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_controller.hasClients) return;
      final maxScroll = _controller.position.maxScrollExtent;
      if (maxScroll <= 0) return;
      final next = _controller.offset + 270;
      _controller.animateTo(
        next >= maxScroll - 12 ? 0 : next,
        duration: const Duration(milliseconds: 620),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Rekomendasi hari ini'),
        const SizedBox(height: 8),
        SizedBox(
          height: 112,
          child: ScrollConfiguration(
            behavior: const MaterialScrollBehavior().copyWith(
              dragDevices: {
                PointerDeviceKind.touch,
                PointerDeviceKind.mouse,
                PointerDeviceKind.trackpad,
                PointerDeviceKind.stylus,
              },
              scrollbars: false,
            ),
            child: ListView.separated(
              controller: _controller,
              primary: false,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              clipBehavior: Clip.none,
              itemCount: widget.recommendations.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final item = widget.recommendations[index];
                return Material(
                  color: const Color(0xFFD9F4E5),
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _showRecommendationDetail(context, item),
                    child: Container(
                      width: 260,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFF52635D),
                              fontSize: 11,
                              height: 1.35,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.mealCategory.replaceAll('_', ' '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF08725D),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Lihat detail',
                                style: TextStyle(
                                  color: Color(0xFF005447),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(width: 3),
                              const Icon(
                                Icons.open_in_new_rounded,
                                size: 13,
                                color: Color(0xFF005447),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _showRecommendationDetail(
    BuildContext context,
    RecommendationData item,
  ) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: const TextStyle(
                                color: Color(0xFF005447),
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.mealCategory.replaceAll('_', ' '),
                              style: const TextStyle(
                                color: Color(0xFF66726D),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    item.description,
                    style: const TextStyle(
                      color: Color(0xFF52635D),
                      height: 1.45,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (item.items.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            for (final detail in item.items) ...[
                              _RecommendationDetailTile(detail: detail),
                              const SizedBox(height: 8),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Mengerti'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RecommendationDetailTile extends StatelessWidget {
  const _RecommendationDetailTile({required this.detail});

  final RecommendationItemData detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2FBF6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD9EFE6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            detail.label,
            style: const TextStyle(
              color: Color(0xFF005447),
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          if (detail.value.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              detail.value,
              style: const TextStyle(
                color: Color(0xFF52635D),
                fontSize: 12,
                height: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ContentEmptyState extends StatelessWidget {
  const ContentEmptyState({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _softCardDecoration(radius: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF08725D)),
          const SizedBox(height: 7),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF66726D),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class HealthTipsPanel extends StatelessWidget {
  const HealthTipsPanel({required this.educations, super.key});

  final List<EducationData> educations;

  @override
  Widget build(BuildContext context) {
    final featured = educations.firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(child: SectionTitle('Tips untuk Ibu')),
            TextButton(
              key: const Key('open-health-tips'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HealthTipsPage(educations: educations),
                ),
              ),
              child: const Text('Lihat semua'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (featured == null)
          const ContentEmptyState(
            icon: Icons.lightbulb_outline,
            text: 'Belum ada artikel edukasi dari admin.',
          )
        else
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HealthArticlePage(education: featured),
              ),
            ),
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4D7),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const CircleIcon(
                    icon: Icons.lightbulb_outline,
                    color: Color(0xFFFFE8A3),
                    iconColor: Color(0xFF9A6A00),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          featured.title,
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          featured.excerpt,
                          style: const TextStyle(
                            color: Color(0xFF66726D),
                            fontSize: 11,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Color(0xFF9A6A00)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class HealthTipsPage extends StatelessWidget {
  const HealthTipsPage({required this.educations, super.key});

  final List<EducationData> educations;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tips Kesehatan')),
      body: AppBackground(
        child: educations.isEmpty
            ? const Center(
                child: ContentEmptyState(
                  icon: Icons.lightbulb_outline,
                  text: 'Belum ada artikel edukasi dari admin.',
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(18),
                itemCount: educations.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final education = educations[index];
                  return InkWell(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => HealthArticlePage(education: education),
                      ),
                    ),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: _softCardDecoration(radius: 18),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleIcon(
                            icon: education.icon,
                            color: education.color,
                            iconColor: const Color(0xFF005447),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  education.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  education.excerpt,
                                  style: const TextStyle(
                                    color: Color(0xFF66726D),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class HealthArticlePage extends StatelessWidget {
  const HealthArticlePage({required this.education, super.key});

  final EducationData education;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Artikel Kesehatan')),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            if (education.imageUrl.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.network(
                  education.imageUrl,
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 14),
            ],
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: education.color,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleIcon(
                    icon: education.icon,
                    color: Colors.white,
                    iconColor: const Color(0xFF005447),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    education.title,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(education.content, style: const TextStyle(height: 1.5)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              education.category,
              style: const TextStyle(
                color: Color(0xFF08725D),
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodShortcutTile extends StatelessWidget {
  const FoodShortcutTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onPressed,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: Colors.white.withValues(alpha: .13),
        foregroundColor: Colors.white,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      onPressed: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xDFFFFFFF),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NutritionTargets {
  const NutritionTargets({
    required this.ageGroup,
    required this.calories,
    required this.proteinGram,
    required this.fatGram,
    required this.carbohydrateGram,
    required this.fiberGram,
    required this.waterMl,
    required this.potassiumMg,
    required this.sodiumMg,
    this.sugarGram = 50,
  });

  final String ageGroup;
  final int calories;
  final double proteinGram;
  final double fatGram;
  final double carbohydrateGram;
  final double fiberGram;
  final double waterMl;
  final double potassiumMg;
  final double sodiumMg;
  final double sugarGram;

  static NutritionTargets forAge(int? age) {
    final safeAge = age ?? 50;
    if (safeAge >= 65) {
      return const NutritionTargets(
        ageGroup: '65-80 tahun',
        calories: 1550,
        proteinGram: 58,
        fatGram: 45,
        carbohydrateGram: 230,
        fiberGram: 22,
        waterMl: 1550,
        potassiumMg: 4700,
        sodiumMg: 1200,
      );
    }
    if (safeAge >= 50) {
      return const NutritionTargets(
        ageGroup: '50-64 tahun',
        calories: 1800,
        proteinGram: 60,
        fatGram: 50,
        carbohydrateGram: 280,
        fiberGram: 25,
        waterMl: 2350,
        potassiumMg: 4700,
        sodiumMg: 1400,
      );
    }
    return const NutritionTargets(
      ageGroup: '30-49 tahun',
      calories: 2150,
      proteinGram: 60,
      fatGram: 60,
      carbohydrateGram: 340,
      fiberGram: 30,
      waterMl: 2350,
      potassiumMg: 4700,
      sodiumMg: 1500,
    );
  }
}

class HypertensionLimitPanel extends StatelessWidget {
  const HypertensionLimitPanel({
    required this.foodLogs,
    required this.targets,
    super.key,
  });

  final List<FoodLogDraft> foodLogs;
  final NutritionTargets targets;

  @override
  Widget build(BuildContext context) {
    final sodiumUsed = foodLogs.totalSodiumMg;
    final caloriesUsed = foodLogs.totalCalories;
    final sugarUsed = foodLogs.totalSugarGram;
    final sodiumRemaining = math.max(0, targets.sodiumMg - sodiumUsed);
    final calorieRemaining = math.max(0, targets.calories - caloriesUsed);
    final sugarRemaining = math.max(0, targets.sugarGram - sugarUsed);
    final nutritionScore = _nutritionCompleteness(foodLogs, targets);
    final nutritionLabel = foodLogs.isEmpty
        ? 'Belum ada'
        : nutritionScore >= .8
            ? 'Cukup'
            : '${(nutritionScore * 5).round()}/5';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _softCardDecoration(radius: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(child: SectionTitle('Sisa batas hari ini')),
              Icon(Icons.health_and_safety, color: Color(0xFF005447)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: LimitMiniCard(
                  title: 'Garam',
                  value: '${sodiumRemaining.round()}',
                  subtitle: 'mg natrium sisa',
                  progress: (sodiumUsed / targets.sodiumMg).clamp(0, 1),
                  color: const Color(0xFF005447),
                  icon: Icons.water_drop_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LimitMiniCard(
                  title: 'Kalori',
                  value: '$calorieRemaining',
                  subtitle: 'kkal sisa dari ${targets.calories}',
                  progress: (caloriesUsed / targets.calories).clamp(0, 1),
                  color: const Color(0xFFE85D4F),
                  icon: Icons.local_fire_department_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: LimitMiniCard(
                  title: 'Gula',
                  value: '${sugarRemaining.toStringAsFixed(1)}g',
                  subtitle: 'sisa dari ${targets.sugarGram.round()}g',
                  progress: (sugarUsed / targets.sugarGram).clamp(0, 1),
                  color: const Color(0xFFC94B56),
                  icon: Icons.cookie_outlined,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LimitMiniCard(
                  title: 'Nutrisi',
                  value: nutritionLabel,
                  subtitle:
                      foodLogs.isEmpty ? 'mulai catat' : 'protein-serat-kalium',
                  progress: nutritionScore,
                  color: const Color(0xFF2D7DD2),
                  icon: Icons.eco_outlined,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LimitMiniCard extends StatelessWidget {
  const LimitMiniCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.progress,
    required this.color,
    required this.icon,
    super.key,
  });

  final String title;
  final String value;
  final String subtitle;
  final double progress;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withValues(alpha: .12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF20251F),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF66726D),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _ProgressLine(value: progress, color: color),
        ],
      ),
    );
  }
}

class FoodItem {
  const FoodItem({
    required this.name,
    required this.serving,
    required this.calories,
    required this.saltGram,
    required this.sugarGram,
    required this.tag,
    this.proteinGram = 0,
    this.fatGram = 0,
    this.carbohydrateGram = 0,
    this.fiberGram = 0,
    this.potassiumMg = 0,
    this.confidence,
    this.source,
  });

  final String name;
  final String serving;
  final int calories;
  final double saltGram;
  final double sugarGram;
  final double proteinGram;
  final double fatGram;
  final double carbohydrateGram;
  final double fiberGram;
  final double potassiumMg;
  final String tag;
  final double? confidence;
  final String? source;

  factory FoodItem.fromBackend(Map<String, dynamic> json) {
    return FoodItem(
      name: json['name']?.toString() ?? 'Makanan',
      serving: json['servingLabel']?.toString() ?? '1 porsi',
      calories: (json['caloriesKcal'] as num? ?? 0).round(),
      saltGram: (json['sodiumMg'] as num? ?? 0).toDouble() / 400,
      sugarGram: (json['sugarGram'] as num? ?? 0).toDouble(),
      proteinGram: (json['proteinGram'] as num? ?? 0).toDouble(),
      fatGram: (json['fatGram'] as num? ?? 0).toDouble(),
      carbohydrateGram: (json['carbohydrateGram'] as num? ?? 0).toDouble(),
      fiberGram: (json['fiberGram'] as num? ?? 0).toDouble(),
      potassiumMg: (json['potassiumMg'] as num? ?? 0).toDouble(),
      tag: _foodCategoryLabel(json['category']?.toString()),
    );
  }

  factory FoodItem.fromDetection(Map<String, dynamic> json) {
    final source = json['source']?.toString();
    final isAi = source?.startsWith('gemini') == true;
    return FoodItem(
      name: json['foodName']?.toString() ?? 'Makanan terdeteksi',
      serving: json['servingLabel']?.toString() ?? '1 porsi',
      calories: (json['caloriesKcal'] as num? ?? 0).round(),
      saltGram: (json['sodiumMg'] as num? ?? 0).toDouble() / 400,
      sugarGram: (json['sugarGram'] as num? ?? 0).toDouble(),
      proteinGram: (json['proteinGram'] as num? ?? 0).toDouble(),
      fatGram: (json['fatGram'] as num? ?? 0).toDouble(),
      carbohydrateGram: (json['carbohydrateGram'] as num? ?? 0).toDouble(),
      fiberGram: (json['fiberGram'] as num? ?? 0).toDouble(),
      potassiumMg: (json['potassiumMg'] as num? ?? 0).toDouble(),
      tag: isAi ? 'AI' : _foodCategoryLabel(json['category']?.toString()),
      confidence: (json['confidence'] as num? ?? 0).toDouble(),
      source: source,
    );
  }

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      name: json['name']?.toString() ?? 'Makanan tersimpan',
      serving: json['serving']?.toString() ?? '1 porsi',
      calories: (json['calories'] as num? ?? 0).round(),
      saltGram: (json['saltGram'] as num? ?? 0).toDouble(),
      sugarGram: (json['sugarGram'] as num? ?? 0).toDouble(),
      proteinGram: (json['proteinGram'] as num? ?? 0).toDouble(),
      fatGram: (json['fatGram'] as num? ?? 0).toDouble(),
      carbohydrateGram: (json['carbohydrateGram'] as num? ?? 0).toDouble(),
      fiberGram: (json['fiberGram'] as num? ?? 0).toDouble(),
      potassiumMg: (json['potassiumMg'] as num? ?? 0).toDouble(),
      tag: json['tag']?.toString() ?? 'Tersimpan',
      confidence: (json['confidence'] as num?)?.toDouble(),
      source: json['source']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'serving': serving,
        'calories': calories,
        'saltGram': saltGram,
        'sugarGram': sugarGram,
        'proteinGram': proteinGram,
        'fatGram': fatGram,
        'carbohydrateGram': carbohydrateGram,
        'fiberGram': fiberGram,
        'potassiumMg': potassiumMg,
        'tag': tag,
        'confidence': confidence,
        'source': source,
      };
}

class FoodLogDraft {
  const FoodLogDraft({
    this.backendId,
    this.photoScan,
    required this.mealTitle,
    required this.mealSubtitle,
    required this.items,
    required this.note,
    required this.recordedDate,
  });

  final String? backendId;
  final FoodPhotoScan? photoScan;
  final String mealTitle;
  final String mealSubtitle;
  final List<FoodLogItem> items;
  final String note;
  final DateTime recordedDate;

  int get totalCalories =>
      items.fold(0, (total, item) => total + item.calories);
  double get totalSaltGram =>
      items.fold(0, (total, item) => total + item.saltGram);
  double get totalSodiumMg =>
      items.fold(0, (total, item) => total + item.sodiumMg);
  double get totalSugarGram =>
      items.fold(0, (total, item) => total + item.sugarGram);
  double get totalProteinGram =>
      items.fold(0, (total, item) => total + item.proteinGram);
  double get totalFatGram =>
      items.fold(0, (total, item) => total + item.fatGram);
  double get totalCarbohydrateGram =>
      items.fold(0, (total, item) => total + item.carbohydrateGram);
  double get totalFiberGram =>
      items.fold(0, (total, item) => total + item.fiberGram);
  double get totalPotassiumMg =>
      items.fold(0, (total, item) => total + item.potassiumMg);
  bool get hasDetailedNutrition =>
      totalProteinGram > 0 ||
      totalFatGram > 0 ||
      totalCarbohydrateGram > 0 ||
      totalFiberGram > 0 ||
      totalPotassiumMg > 0;

  FoodLogDraft copyWith({
    String? backendId,
    FoodPhotoScan? photoScan,
    String? mealTitle,
    String? mealSubtitle,
    List<FoodLogItem>? items,
    String? note,
    DateTime? recordedDate,
  }) {
    return FoodLogDraft(
      backendId: backendId ?? this.backendId,
      photoScan: photoScan ?? this.photoScan,
      mealTitle: mealTitle ?? this.mealTitle,
      mealSubtitle: mealSubtitle ?? this.mealSubtitle,
      items: items ?? this.items,
      note: note ?? this.note,
      recordedDate: recordedDate ?? this.recordedDate,
    );
  }

  Map<String, dynamic> toJson() => {
        'backendId': backendId,
        'photoScan': photoScan?.toJson(),
        'mealTitle': mealTitle,
        'mealSubtitle': mealSubtitle,
        'note': note,
        'recordedDate': recordedDate.toIso8601String(),
        'items': items
            .map((item) => {
                  'food': item.food.toJson(),
                  'portion': item.portion,
                })
            .toList(),
      };

  Map<String, dynamic> toBackend() {
    final body = {
      'logDate': recordedDate.toIso8601String().substring(0, 10),
      'recordedAt': recordedDate.toIso8601String(),
      'mealCategory': _mealCategory(mealTitle),
      'mealTitle': mealTitle,
      'notes': note,
      'foods': items
          .map((item) => {
                'foodName': item.food.name,
                'servingLabel': item.food.serving,
                'portion': item.portion,
                'caloriesKcal': item.food.calories,
                'sodiumMg': (item.food.saltGram * 400).round(),
                'sugarGram': item.food.sugarGram,
                'proteinGram': item.food.proteinGram,
                'fatGram': item.food.fatGram,
                'carbohydrateGram': item.food.carbohydrateGram,
                'fiberGram': item.food.fiberGram,
                'potassiumMg': item.food.potassiumMg,
              })
          .toList(),
    };
    final photoPayload = photoScan?.toBackend();
    if (photoPayload != null) {
      body['mealPhoto'] = photoPayload;
    }
    return body;
  }

  factory FoodLogDraft.fromJson(Map<String, dynamic> json) {
    return FoodLogDraft(
      backendId: json['backendId'] as String?,
      photoScan: json['photoScan'] is Map<String, dynamic>
          ? FoodPhotoScan.fromJson(json['photoScan'] as Map<String, dynamic>)
          : null,
      mealTitle: json['mealTitle'] as String,
      mealSubtitle: json['mealSubtitle'] as String,
      note: json['note'] as String,
      recordedDate: DateTime.parse(json['recordedDate'] as String),
      items: (json['items'] as List<dynamic>).map((entry) {
        final item = entry as Map<String, dynamic>;
        final storedFood = item['food'];
        return FoodLogItem(
          food: storedFood is Map<String, dynamic>
              ? FoodItem.fromJson(storedFood)
              : FoodItem(
                  name: storedFood?.toString() ?? 'Makanan tersimpan',
                  serving: '1 porsi',
                  calories: 0,
                  saltGram: 0,
                  sugarGram: 0,
                  tag: 'Data lama',
                ),
          portion: (item['portion'] as num).toDouble(),
        );
      }).toList(),
    );
  }

  factory FoodLogDraft.fromBackend(Map<String, dynamic> json) {
    final foods = json['foods'] as List<dynamic>? ?? [];
    return FoodLogDraft(
      backendId: json['id'] as String?,
      photoScan: json['mealPhoto'] is Map<String, dynamic>
          ? FoodPhotoScan.fromBackend(json['mealPhoto'] as Map<String, dynamic>)
          : null,
      mealTitle: json['mealTitle']?.toString() ??
          _mealTitle(json['mealCategory']?.toString()),
      mealSubtitle: _mealSubtitle(json['mealCategory']?.toString()),
      note: json['notes']?.toString() ?? '',
      recordedDate: _parseFoodLogDate(json),
      items: foods.map((entry) {
        final value = entry as Map<String, dynamic>;
        final food = FoodItem(
          name: value['foodName']?.toString() ?? 'Makanan',
          serving: value['servingLabel']?.toString() ?? '1 porsi',
          calories: (value['caloriesKcal'] as num? ?? 0).round(),
          saltGram: (value['sodiumMg'] as num? ?? 0).toDouble() / 400,
          sugarGram: (value['sugarGram'] as num? ?? 0).toDouble(),
          proteinGram: (value['proteinGram'] as num? ?? 0).toDouble(),
          fatGram: (value['fatGram'] as num? ?? 0).toDouble(),
          carbohydrateGram: (value['carbohydrateGram'] as num? ?? 0).toDouble(),
          fiberGram: (value['fiberGram'] as num? ?? 0).toDouble(),
          potassiumMg: (value['potassiumMg'] as num? ?? 0).toDouble(),
          tag: 'Tersimpan',
        );
        return FoodLogItem(
          food: food,
          portion: (value['portion'] as num? ?? 1).toDouble(),
        );
      }).toList(),
    );
  }
}

class FoodPhotoScan {
  const FoodPhotoScan({
    this.localPath,
    this.imageUrl,
    required this.detectedItems,
  });

  final String? localPath;
  final String? imageUrl;
  final List<FoodPhotoDetectedItem> detectedItems;

  Map<String, dynamic> toJson() => {
        'localPath': localPath,
        'imageUrl': imageUrl,
        'detectedItems': detectedItems.map((item) => item.toJson()).toList(),
      };

  Map<String, dynamic>? toBackend() {
    if ((imageUrl == null || imageUrl!.isEmpty) && detectedItems.isEmpty) {
      return null;
    }
    return {
      'imageUrl': imageUrl,
      'detectedItems': detectedItems.map((item) => item.toBackend()).toList(),
    };
  }

  factory FoodPhotoScan.fromJson(Map<String, dynamic> json) {
    return FoodPhotoScan(
      localPath: json['localPath']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
      detectedItems: (json['detectedItems'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(FoodPhotoDetectedItem.fromJson)
          .toList(),
    );
  }

  factory FoodPhotoScan.fromBackend(Map<String, dynamic> json) {
    return FoodPhotoScan(
      imageUrl: json['imageUrl']?.toString(),
      detectedItems: (json['detectedItems'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(FoodPhotoDetectedItem.fromBackend)
          .toList(),
    );
  }
}

class FoodPhotoDetectedItem {
  const FoodPhotoDetectedItem({
    required this.foodName,
    required this.confidence,
    required this.caloriesKcal,
    required this.sodiumMg,
    required this.sugarGram,
  });

  final String foodName;
  final double confidence;
  final int caloriesKcal;
  final int sodiumMg;
  final double sugarGram;

  Map<String, dynamic> toJson() => {
        'foodName': foodName,
        'confidence': confidence,
        'caloriesKcal': caloriesKcal,
        'sodiumMg': sodiumMg,
        'sugarGram': sugarGram,
      };

  Map<String, dynamic> toBackend() => toJson();

  factory FoodPhotoDetectedItem.fromJson(Map<String, dynamic> json) {
    return FoodPhotoDetectedItem(
      foodName: json['foodName']?.toString() ?? 'Makanan terdeteksi',
      confidence: (json['confidence'] as num? ?? 0).toDouble(),
      caloriesKcal: (json['caloriesKcal'] as num? ?? 0).round(),
      sodiumMg: (json['sodiumMg'] as num? ?? 0).round(),
      sugarGram: (json['sugarGram'] as num? ?? 0).toDouble(),
    );
  }

  factory FoodPhotoDetectedItem.fromBackend(Map<String, dynamic> json) {
    return FoodPhotoDetectedItem.fromJson(json);
  }
}

String _mealCategory(String title) {
  return switch (title.toLowerCase()) {
    'pagi' => 'sarapan',
    'siang' => 'makan_siang',
    'malam' => 'makan_malam',
    _ => 'camilan',
  };
}

String _mealTitle(String? category) {
  return switch (category) {
    'sarapan' => 'Pagi',
    'makan_siang' => 'Siang',
    'makan_malam' => 'Malam',
    _ => 'Camilan',
  };
}

String _mealSubtitle(String? category) {
  return switch (category) {
    'sarapan' => 'Sarapan',
    'makan_siang' => 'Makan siang',
    'makan_malam' => 'Makan malam',
    _ => 'Lainnya',
  };
}

String _foodCategoryLabel(String? category) {
  return switch (category) {
    'makanan_pokok' => 'Makanan pokok',
    'lauk' => 'Lauk',
    'sayur' => 'Sayur',
    'buah' => 'Buah',
    'minuman' => 'Minuman',
    'camilan' => 'Camilan',
    _ => 'Makanan',
  };
}

String _dateLabel(String? value) {
  final date = DateTime.tryParse(value ?? '');
  if (date == null) return 'Tersimpan';
  return '${date.day}/${date.month}/${date.year}';
}

extension FoodLogCollectionSummary on Iterable<FoodLogDraft> {
  int get totalCalories => fold(0, (total, log) => total + log.totalCalories);
  double get totalSaltGram =>
      fold(0, (total, log) => total + log.totalSaltGram);
  double get totalSodiumMg =>
      fold(0, (total, log) => total + log.totalSodiumMg);
  double get totalSugarGram =>
      fold(0, (total, log) => total + log.totalSugarGram);
  double get totalProteinGram =>
      fold(0, (total, log) => total + log.totalProteinGram);
  double get totalFatGram => fold(0, (total, log) => total + log.totalFatGram);
  double get totalCarbohydrateGram =>
      fold(0, (total, log) => total + log.totalCarbohydrateGram);
  double get totalFiberGram =>
      fold(0, (total, log) => total + log.totalFiberGram);
  double get totalPotassiumMg =>
      fold(0, (total, log) => total + log.totalPotassiumMg);
}

DateTime _parseFoodLogDate(Map<String, dynamic> json) {
  final recordedAt = DateTime.tryParse(json['recordedAt']?.toString() ?? '');
  if (recordedAt != null) return recordedAt;
  final logDate = DateTime.tryParse(json['logDate']?.toString() ?? '');
  if (logDate != null) return logDate;
  return DateTime.now();
}

List<FoodLogDraft> _logsForToday(List<FoodLogDraft> logs) {
  final today = DateTime.now();
  return logs
      .where((log) => DateUtils.isSameDay(log.recordedDate, today))
      .toList();
}

List<FoodLogDraft> _logsForLastSevenDays(List<FoodLogDraft> logs) {
  final today = DateUtils.dateOnly(DateTime.now());
  final start = today.subtract(const Duration(days: 6));
  return logs.where((log) {
    final date = DateUtils.dateOnly(log.recordedDate);
    return !date.isBefore(start) && !date.isAfter(today);
  }).toList();
}

String _mimeTypeFromPath(String path) {
  final normalized = path.toLowerCase();
  if (normalized.endsWith('.png')) return 'image/png';
  if (normalized.endsWith('.webp')) return 'image/webp';
  return 'image/jpeg';
}

List<FoodItem> _deduplicateFoods(List<FoodItem> foods) {
  final seen = <String>{};
  final result = <FoodItem>[];
  for (final food in foods) {
    final key = food.name.trim().toLowerCase();
    if (key.isEmpty || seen.contains(key)) continue;
    seen.add(key);
    result.add(food);
  }
  return result;
}

double _metricRawValue(
  Iterable<FoodLogDraft> logs,
  IntakeMetric metric,
  NutritionTargets targets,
) {
  return switch (metric) {
    IntakeMetric.calories => logs.totalCalories.toDouble(),
    IntakeMetric.salt => logs.totalSodiumMg,
    IntakeMetric.sugar => logs.totalSugarGram,
    IntakeMetric.nutrition => _nutritionCompleteness(logs, targets) * 4,
  };
}

double _metricDailyTarget(IntakeMetric metric, NutritionTargets targets) {
  return switch (metric) {
    IntakeMetric.calories => targets.calories.toDouble(),
    IntakeMetric.salt => targets.sodiumMg,
    IntakeMetric.sugar => targets.sugarGram,
    IntakeMetric.nutrition => 4,
  };
}

IntakeTrendData _buildIntakeTrend(
  List<FoodLogDraft> logs,
  IntakeMetric metric, {
  required NutritionTargets targets,
  required bool isWeekly,
}) {
  if (!isWeekly) {
    const meals = [
      ('Pagi', 'sarapan'),
      ('Siang', 'makan_siang'),
      ('Malam', 'makan_malam'),
      ('Camilan', 'camilan'),
    ];
    final todayLogs = _logsForToday(logs);
    return IntakeTrendData(
      labels: meals.map((meal) => meal.$1).toList(),
      values: meals.map((meal) {
        final mealLogs =
            todayLogs.where((log) => _mealCategory(log.mealTitle) == meal.$2);
        return (_metricRawValue(mealLogs, metric, targets) /
                _metricDailyTarget(metric, targets))
            .clamp(0.0, 1.0)
            .toDouble();
      }).toList(),
    );
  }

  final today = DateUtils.dateOnly(DateTime.now());
  final start = today.subtract(const Duration(days: 6));
  const labels = ['H-6', 'H-5', 'H-4', 'H-3', 'H-2', 'Kem', 'Ini'];
  return IntakeTrendData(
    labels: labels,
    values: List.generate(7, (index) {
      final date = start.add(Duration(days: index));
      final dayLogs =
          logs.where((log) => DateUtils.isSameDay(log.recordedDate, date));
      return (_metricRawValue(dayLogs, metric, targets) /
              _metricDailyTarget(metric, targets))
          .clamp(0.0, 1.0)
          .toDouble();
    }),
  );
}

double _nutritionCompleteness(
  Iterable<FoodLogDraft> logs,
  NutritionTargets targets, {
  int days = 1,
}) {
  final safeDays = math.max(1, days);
  final protein = (logs.totalProteinGram / (targets.proteinGram * safeDays))
      .clamp(0.0, 1.0);
  final carbohydrate =
      (logs.totalCarbohydrateGram / (targets.carbohydrateGram * safeDays))
          .clamp(0.0, 1.0);
  final fat =
      (logs.totalFatGram / (targets.fatGram * safeDays)).clamp(0.0, 1.0);
  final fiber =
      (logs.totalFiberGram / (targets.fiberGram * safeDays)).clamp(0.0, 1.0);
  final potassium = (logs.totalPotassiumMg / (targets.potassiumMg * safeDays))
      .clamp(0.0, 1.0);
  return ((protein + carbohydrate + fat + fiber + potassium) / 5).toDouble();
}

({String title, String message}) _dailyNutritionStatus(
  Iterable<FoodLogDraft> logs,
  NutritionTargets targets,
) {
  final sodiumOk = logs.totalSodiumMg <= targets.sodiumMg;
  final calorieRatio = logs.totalCalories / targets.calories;
  final potassiumRatio = logs.totalPotassiumMg / targets.potassiumMg;

  if (sodiumOk &&
      calorieRatio >= .9 &&
      calorieRatio <= 1.1 &&
      potassiumRatio >= .8) {
    return (
      title: 'Sangat Baik',
      message: 'Natrium aman, kalori seimbang, dan kalium cukup.',
    );
  }
  if (sodiumOk &&
      calorieRatio >= .7 &&
      calorieRatio < .9 &&
      potassiumRatio >= .6) {
    return (
      title: 'Cukup',
      message:
          'Natrium aman, tetapi kalori atau kalium masih bisa ditingkatkan.',
    );
  }
  return (
    title: 'Perlu Perbaikan',
    message:
        'Prioritaskan natrium aman, cukup kalium, dan kalori tidak terlalu rendah.',
  );
}

List<String> _nutritionNotes(
  Iterable<FoodLogDraft> logs,
  NutritionTargets targets,
) {
  if (logs.isEmpty) {
    return [
      'Catat makanan hari ini agar protein, karbohidrat, lemak, serat, dan kalium bisa dihitung.',
      'Utamakan menu rendah garam dengan sayur dan buah lokal.',
    ];
  }

  final status = _dailyNutritionStatus(logs, targets);
  final notes = <String>[status.message];
  if (logs.totalPotassiumMg < targets.potassiumMg * .6) {
    notes.add(
        'Kalium rendah; tambahkan pisang, bayam, alpukat, atau kentang rebus.');
  }
  if (logs.totalFiberGram < targets.fiberGram * .6) {
    notes.add(
        'Serat rendah; tambahkan sayur dan buah pada makan siang atau malam.');
  }
  if (logs.totalProteinGram < targets.proteinGram * .6) {
    notes.add(
        'Protein rendah; pilih ikan segar, tahu, tempe, atau telur rebus.');
  }
  return notes.take(3).toList();
}

class IntakeTrendData {
  const IntakeTrendData({required this.labels, required this.values});

  final List<String> labels;
  final List<double> values;
}

class FoodLogItem {
  const FoodLogItem({
    required this.food,
    required this.portion,
  });

  final FoodItem food;
  final double portion;

  int get calories => (food.calories * portion).round();
  double get saltGram => food.saltGram * portion;
  double get sodiumMg => food.saltGram * 400 * portion;
  double get sugarGram => food.sugarGram * portion;
  double get proteinGram => food.proteinGram * portion;
  double get fatGram => food.fatGram * portion;
  double get carbohydrateGram => food.carbohydrateGram * portion;
  double get fiberGram => food.fiberGram * portion;
  double get potassiumMg => food.potassiumMg * portion;
}

class FoodPhotoDetectionResult {
  const FoodPhotoDetectionResult({
    required this.foods,
    required this.message,
  });

  final List<FoodItem> foods;
  final String? message;
}

class FoodInputSheet extends StatefulWidget {
  const FoodInputSheet({
    required this.mealTitle,
    required this.mealSubtitle,
    required this.recordedDate,
    required this.foodItems,
    this.initialDraft,
    super.key,
  });

  final String mealTitle;
  final String mealSubtitle;
  final DateTime recordedDate;
  final List<FoodItem> foodItems;
  final FoodLogDraft? initialDraft;

  @override
  State<FoodInputSheet> createState() => _FoodInputSheetState();
}

class _FoodInputSheetState extends State<FoodInputSheet> {
  final SididiDataApi _dataApi = SididiDataApi();
  final _noteController = TextEditingController();
  final _searchController = TextEditingController();
  final Map<FoodItem, double> _selectedFoods = {};
  final List<FoodItem> _photoCandidates = [];
  String _query = '';
  String? _photoPath;
  String? _photoDetectionMessage;
  bool _isScanningPhoto = false;

  @override
  void initState() {
    super.initState();
    final initialDraft = widget.initialDraft;
    if (initialDraft != null) {
      _noteController.text = initialDraft.note;
      _photoPath = initialDraft.photoScan?.localPath;
      for (final item in initialDraft.items) {
        _selectedFoods[item.food] = item.portion;
      }
      _photoCandidates.addAll(
        _matchDetectedItems(initialDraft.photoScan?.detectedItems ?? []),
      );
    }
  }

  List<FoodItem> get _filteredFoods {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.foodItems.take(4).toList();
    }
    return widget.foodItems.where((food) {
      return food.name.toLowerCase().contains(query) ||
          food.tag.toLowerCase().contains(query);
    }).toList();
  }

  List<FoodLogItem> get _items => _selectedFoods.entries
      .map((entry) => FoodLogItem(food: entry.key, portion: entry.value))
      .toList();

  int get _calories => _items.fold(0, (total, item) => total + item.calories);
  double get _salt => _items.fold(0, (total, item) => total + item.saltGram);
  double get _sugar => _items.fold(0, (total, item) => total + item.sugarGram);

  List<FoodItem> _matchDetectedItems(List<FoodPhotoDetectedItem> items) {
    final matched = <FoodItem>[];
    for (final detected in items) {
      final name = detected.foodName.toLowerCase();
      final match = widget.foodItems.where((food) {
        final foodName = food.name.toLowerCase();
        return foodName == name ||
            foodName.contains(name) ||
            name.contains(foodName);
      }).firstOrNull;
      if (match != null && !matched.contains(match)) {
        matched.add(match);
      }
    }
    return matched;
  }

  Future<void> _pickFoodPhoto(ImageSource source) async {
    final image = await ImagePicker().pickImage(
      source: source,
      imageQuality: 76,
      maxWidth: 1100,
    );
    if (image == null || !mounted) return;
    setState(() {
      _photoPath = image.path;
      _photoDetectionMessage = null;
      _isScanningPhoto = true;
      _photoCandidates.clear();
    });
    final result = await _detectFoodsFromBackend(image.path);
    if (!mounted) return;
    setState(() {
      _photoCandidates
        ..clear()
        ..addAll(result.foods);
      _photoDetectionMessage = result.message;
      _isScanningPhoto = false;
    });
  }

  Future<FoodPhotoDetectionResult> _detectFoodsFromBackend(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final response = await _dataApi.detectFoodPhoto(
        imageBase64: base64Encode(bytes),
        mimeType: _mimeTypeFromPath(path),
        mealCategory: _mealCategory(widget.mealTitle),
      );
      final detections = (response['detections'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .map(FoodItem.fromDetection)
          .toList();
      final foods = _deduplicateFoods(detections).take(6).toList();
      return FoodPhotoDetectionResult(
        foods: foods,
        message:
            foods.isEmpty ? response['detectionMessage']?.toString() : null,
      );
    } catch (_) {
      return const FoodPhotoDetectionResult(
        foods: [],
        message: 'Belum berhasil mengambil foto.',
      );
    }
  }

  FoodPhotoScan? _photoScan() {
    final photoPath = _photoPath;
    if (photoPath == null) return null;
    final detectedItems = _photoCandidates.map((food) {
      return FoodPhotoDetectedItem(
        foodName: food.name,
        confidence: .72,
        caloriesKcal: food.calories,
        sodiumMg: (food.saltGram * 400).round(),
        sugarGram: food.sugarGram,
      );
    }).toList();
    return FoodPhotoScan(localPath: photoPath, detectedItems: detectedItems);
  }

  void _addPhotoCandidate(FoodItem food) {
    setState(() {
      _selectedFoods[food] = _selectedFoods[food] ?? 1;
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: const BoxDecoration(
          color: Color(0xFFFFFAF1),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: SingleChildScrollView(
          key: const Key('food-input-scroll'),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3D8C3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF005447), Color(0xFF08725D)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.restaurant, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Input ${widget.mealTitle}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '${widget.mealSubtitle} - susun menu lengkap',
                            style: const TextStyle(
                              color: Color(0xDFFFFFFF),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FoodPhotoCaptureCard(
                photoPath: _photoPath,
                isScanning: _isScanningPhoto,
                candidates: _photoCandidates,
                selectedFoods: _selectedFoods,
                onCamera: () => _pickFoodPhoto(ImageSource.camera),
                onGallery: () => _pickFoodPhoto(ImageSource.gallery),
                onAddCandidate: _addPhotoCandidate,
                onClear: _photoPath == null
                    ? null
                    : () {
                        setState(() {
                          _photoPath = null;
                          _photoDetectionMessage = null;
                          _photoCandidates.clear();
                        });
                      },
                emptyMessage: _photoDetectionMessage,
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('food-search-field'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  labelText: 'Cari makanan',
                  hintText: 'Contoh: nasi, ikan, sayur',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Hapus pencarian',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SectionTitle(
                      _query.trim().isEmpty ? 'Rekomendasi' : 'Hasil pencarian',
                    ),
                  ),
                  Text(
                    '${_selectedFoods.length} dipilih',
                    style: const TextStyle(
                      color: Color(0xFF005447),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (_filteredFoods.isEmpty)
                const FoodSearchEmptyState()
              else
                for (final food in _filteredFoods) ...[
                  FoodChoiceTile(
                    food: food,
                    isSelected: _selectedFoods.containsKey(food),
                    onTap: () {
                      setState(() {
                        if (_selectedFoods.containsKey(food)) {
                          _selectedFoods.remove(food);
                        } else {
                          _selectedFoods[food] = 1;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 6),
                ],
              if (_selectedFoods.isNotEmpty) ...[
                const SizedBox(height: 6),
                const SectionTitle('Menu terpilih'),
                const SizedBox(height: 8),
                for (final entry in _selectedFoods.entries) ...[
                  SelectedFoodPortionTile(
                    food: entry.key,
                    portion: entry.value,
                    onPortionChanged: (value) {
                      setState(() => _selectedFoods[entry.key] = value);
                    },
                    onRemove: () {
                      setState(() => _selectedFoods.remove(entry.key));
                    },
                  ),
                  const SizedBox(height: 6),
                ],
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _noteController,
                minLines: 1,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  hintText: 'Contoh: tanpa penyedap, kuah sedikit',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 10),
              NutritionPreview(
                calories: _calories,
                saltGram: _salt,
                sugarGram: _sugar,
              ),
              if (_selectedFoods.isNotEmpty) ...[
                const SizedBox(height: 8),
                NutritionResultHint(
                  calories: _calories,
                  saltGram: _salt,
                  sugarGram: _sugar,
                ),
              ],
              const SizedBox(height: 10),
              FilledButton.icon(
                key: const Key('save-food-log-button'),
                onPressed: _selectedFoods.isEmpty
                    ? null
                    : () {
                        Navigator.pop(
                          context,
                          FoodLogDraft(
                            mealTitle: widget.mealTitle,
                            mealSubtitle: widget.mealSubtitle,
                            items: _items,
                            note: _noteController.text.trim(),
                            recordedDate: widget.recordedDate,
                            photoScan: _photoScan(),
                          ),
                        );
                      },
                icon: const Icon(Icons.check_circle_outline),
                label: Text(
                  _selectedFoods.isEmpty
                      ? 'Pilih makanan dahulu'
                      : 'Simpan ${_selectedFoods.length} Makanan',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FoodPhotoCaptureCard extends StatelessWidget {
  const FoodPhotoCaptureCard({
    required this.photoPath,
    required this.isScanning,
    required this.candidates,
    required this.emptyMessage,
    required this.selectedFoods,
    required this.onCamera,
    required this.onGallery,
    required this.onAddCandidate,
    required this.onClear,
    super.key,
  });

  final String? photoPath;
  final bool isScanning;
  final List<FoodItem> candidates;
  final String? emptyMessage;
  final Map<FoodItem, double> selectedFoods;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final ValueChanged<FoodItem> onAddCandidate;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFE3B4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F7ED),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Color(0xFF005447),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Foto makanan',
                      style: TextStyle(
                        color: Color(0xFF20251F),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Ambil foto lalu konfirmasi makanan yang terdeteksi.',
                      style: TextStyle(
                        color: Color(0xFF66726D),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  tooltip: 'Hapus foto',
                  onPressed: onClear,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (photoPath == null)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('take-food-photo-button'),
                    onPressed: onCamera,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: const Text('Kamera'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('pick-food-photo-button'),
                    onPressed: onGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeri'),
                  ),
                ),
              ],
            )
          else ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: 2.8,
                child: Image.file(
                  File(photoPath!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: const Color(0xFFFFF2D8),
                    alignment: Alignment.center,
                    child: const Text(
                      'Foto tidak dapat ditampilkan',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            if (isScanning)
              const Row(
                children: [
                  SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Membaca foto makanan...',
                      style: TextStyle(
                        color: Color(0xFF66726D),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              )
            else if (candidates.isEmpty)
              Text(
                emptyMessage ?? 'Belum berhasil mengambil foto.',
                style: const TextStyle(
                  color: Color(0xFF66726D),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              )
            else ...[
              FoodDetectionStatus(candidates: candidates),
              const SizedBox(height: 8),
              for (final food in candidates) ...[
                FoodPhotoCandidateTile(
                  food: food,
                  isSelected: selectedFoods.containsKey(food),
                  onTap: selectedFoods.containsKey(food)
                      ? null
                      : () => onAddCandidate(food),
                ),
                const SizedBox(height: 8),
              ],
              const Text(
                'Konfirmasi kandidat makanan sebelum disimpan.',
                style: TextStyle(
                  color: Color(0xFF66726D),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  height: 1.35,
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class FoodDetectionStatus extends StatelessWidget {
  const FoodDetectionStatus({required this.candidates, super.key});

  final List<FoodItem> candidates;

  @override
  Widget build(BuildContext context) {
    final hasAi =
        candidates.any((food) => food.source?.startsWith('gemini') == true);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: hasAi ? const Color(0xFFE2F7ED) : const Color(0xFFFFF2D8),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(
            hasAi ? Icons.auto_awesome : Icons.info_outline,
            size: 18,
            color: hasAi ? const Color(0xFF005447) : const Color(0xFF9A6A00),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hasAi
                  ? 'Kandidat dari analisis AI. Tetap konfirmasi sebelum disimpan.'
                  : 'Belum berhasil mengambil foto.',
              style: TextStyle(
                color:
                    hasAi ? const Color(0xFF005447) : const Color(0xFF7B5600),
                fontSize: 12,
                fontWeight: FontWeight.w900,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FoodPhotoCandidateTile extends StatelessWidget {
  const FoodPhotoCandidateTile({
    required this.food,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final FoodItem food;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final confidence = food.confidence == null || food.confidence! <= 0
        ? null
        : '${(food.confidence! * 100).round()}%';
    final isAi = food.source?.startsWith('gemini') == true;
    final sourceLabel = isAi
        ? confidence == null
            ? 'AI'
            : 'AI $confidence'
        : 'Perkiraan';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE2F7ED) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isSelected ? const Color(0xFF005447) : const Color(0xFFE9D8BA),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.add_circle_outline,
              color: isSelected
                  ? const Color(0xFF005447)
                  : const Color(0xFF66726D),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          food.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF20251F),
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isAi
                              ? const Color(0xFFE2F7ED)
                              : const Color(0xFFFFE8A3),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          sourceLabel,
                          style: TextStyle(
                            color: isAi
                                ? const Color(0xFF005447)
                                : const Color(0xFF7B5600),
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${food.calories} kkal · ${(food.saltGram * 400).round()}mg natrium · ${food.sugarGram.toStringAsFixed(1)}g gula',
                    style: const TextStyle(
                      color: Color(0xFF66726D),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodChoiceTile extends StatelessWidget {
  const FoodChoiceTile({
    required this.food,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final FoodItem food;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE2F7ED) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isSelected ? const Color(0xFF005447) : const Color(0xFFFFE9C2),
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_box : Icons.check_box_outline_blank,
              size: 20,
              color: isSelected
                  ? const Color(0xFF005447)
                  : const Color(0xFF66726D),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: const TextStyle(
                      color: Color(0xFF20251F),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    food.serving,
                    style: const TextStyle(
                      color: Color(0xFF66726D),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE8A3),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                food.tag,
                style: const TextStyle(
                  color: Color(0xFF7B5600),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FoodSearchEmptyState extends StatelessWidget {
  const FoodSearchEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: _softCardDecoration(radius: 20),
      child: const Column(
        children: [
          Icon(Icons.search_off, color: Color(0xFF66726D)),
          SizedBox(height: 8),
          Text(
            'Makanan tidak ditemukan',
            style: TextStyle(
              color: Color(0xFF20251F),
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'Coba kata pencarian lain.',
            style: TextStyle(
              color: Color(0xFF66726D),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class SelectedFoodPortionTile extends StatelessWidget {
  const SelectedFoodPortionTile({
    required this.food,
    required this.portion,
    required this.onPortionChanged,
    required this.onRemove,
    super.key,
  });

  final FoodItem food;
  final double portion;
  final ValueChanged<double> onPortionChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCDEDE0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  food.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF20251F),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${(food.calories * portion).round()} kkal',
                  style: const TextStyle(
                    color: Color(0xFF66726D),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          CompactIconButton(
            key: Key('decrease-portion-${food.name}'),
            tooltip: 'Kurangi porsi ${food.name}',
            onPressed:
                portion <= .5 ? null : () => onPortionChanged(portion - .5),
            icon: Icons.remove,
          ),
          SizedBox(
            width: 42,
            child: Text(
              '${portion.toStringAsFixed(portion % 1 == 0 ? 0 : 1)}x',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF075747),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          CompactIconButton(
            key: Key('increase-portion-${food.name}'),
            tooltip: 'Tambah porsi ${food.name}',
            onPressed:
                portion >= 3 ? null : () => onPortionChanged(portion + .5),
            icon: Icons.add,
          ),
          const SizedBox(width: 4),
          CompactIconButton(
            tooltip: 'Hapus ${food.name}',
            onPressed: onRemove,
            icon: Icons.delete_outline,
            color: const Color(0xFFC94B56),
          ),
        ],
      ),
    );
  }
}

class CompactIconButton extends StatelessWidget {
  const CompactIconButton({
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    this.color = const Color(0xFF005447),
    super.key,
  });

  final String tooltip;
  final VoidCallback? onPressed;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: const BoxConstraints.tightFor(width: 34, height: 34),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, size: 18, color: color),
    );
  }
}

class PortionStepper extends StatelessWidget {
  const PortionStepper({
    required this.portion,
    required this.onChanged,
    super.key,
  });

  final double portion;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _softCardDecoration(radius: 20),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Porsi',
              style: TextStyle(
                color: Color(0xFF20251F),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Kurangi porsi',
            onPressed: portion <= .5 ? null : () => onChanged(portion - .5),
            icon: const Icon(Icons.remove),
          ),
          SizedBox(
            width: 64,
            child: Text(
              '${portion.toStringAsFixed(portion % 1 == 0 ? 0 : 1)}x',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF075747),
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Tambah porsi',
            onPressed: portion >= 3 ? null : () => onChanged(portion + .5),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

class NutritionPreview extends StatelessWidget {
  const NutritionPreview({
    required this.calories,
    required this.saltGram,
    required this.sugarGram,
    super.key,
  });

  final int calories;
  final double saltGram;
  final double sugarGram;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF8F0), Colors.white],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCDEDE0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: NutritionPreviewItem(
              label: 'Kalori',
              value: '$calories',
              unit: 'kkal',
              color: const Color(0xFFE85D4F),
            ),
          ),
          Expanded(
            child: NutritionPreviewItem(
              label: 'Garam',
              value: saltGram.toStringAsFixed(2),
              unit: 'g',
              color: const Color(0xFF005447),
            ),
          ),
          Expanded(
            child: NutritionPreviewItem(
              label: 'Gula',
              value: sugarGram.toStringAsFixed(1),
              unit: 'g',
              color: const Color(0xFFC94B56),
            ),
          ),
        ],
      ),
    );
  }
}

class NutritionPreviewItem extends StatelessWidget {
  const NutritionPreviewItem({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    super.key,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF66726D),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          unit,
          style: const TextStyle(
            color: Color(0xFF66726D),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class NutritionResultHint extends StatelessWidget {
  const NutritionResultHint({
    required this.calories,
    required this.saltGram,
    required this.sugarGram,
    super.key,
  });

  final int calories;
  final double saltGram;
  final double sugarGram;

  @override
  Widget build(BuildContext context) {
    final status = _nutritionHintStatus(
      calories: calories,
      saltGram: saltGram,
      sugarGram: sugarGram,
    );

    return AnimatedContainer(
      key: const Key('nutrition-result-hint'),
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: status.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: status.color.withValues(alpha: .28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: status.color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(status.icon, color: status.color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status.title,
                  style: TextStyle(
                    color: status.color,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  status.message,
                  style: const TextStyle(
                    color: Color(0xFF46534E),
                    fontSize: 12,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NutritionHintStatus {
  const NutritionHintStatus({
    required this.title,
    required this.message,
    required this.icon,
    required this.color,
    required this.background,
  });

  final String title;
  final String message;
  final IconData icon;
  final Color color;
  final Color background;
}

NutritionHintStatus _nutritionHintStatus({
  required int calories,
  required double saltGram,
  required double sugarGram,
}) {
  if (saltGram > .8) {
    return NutritionHintStatus(
      title: 'Garam menu cukup tinggi',
      message:
          'Kurangi porsi makanan asin atau pilih olahan rebus/kukus. Total menu ini ${saltGram.toStringAsFixed(2)}g garam.',
      icon: Icons.warning_amber_rounded,
      color: const Color(0xFFC94B56),
      background: const Color(0xFFFFF1F2),
    );
  }

  if (saltGram <= .5) {
    final sugarNote = sugarGram > 15
        ? ' Gula cukup tinggi, pertimbangkan mengurangi makanan/minuman manis.'
        : '';
    return NutritionHintStatus(
      title: 'Menu rendah garam',
      message:
          'Pilihan ini baik untuk menjaga tekanan darah. Total $calories kkal dan ${saltGram.toStringAsFixed(2)}g garam.$sugarNote',
      icon: Icons.verified_outlined,
      color: const Color(0xFF005447),
      background: const Color(0xFFEAF8F0),
    );
  }

  return NutritionHintStatus(
    title: 'Garam masih dalam batas aman',
    message:
        'Menu ini masih cukup aman, tetapi hindari menambah penyedap atau saus asin. Total ${saltGram.toStringAsFixed(2)}g garam.',
    icon: Icons.info_outline,
    color: const Color(0xFF9A6A00),
    background: const Color(0xFFFFF7DF),
  );
}

class LastFoodLogCard extends StatelessWidget {
  const LastFoodLogCard({required this.log, super.key});

  final FoodLogDraft log;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _softCardDecoration(radius: 22),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFD9F4E5),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.check_circle, color: Color(0xFF005447)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${log.mealTitle} tersimpan',
                  style: const TextStyle(
                    color: Color(0xFF005447),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${log.items.length} item: ${log.items.map((item) => item.food.name).join(', ')}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF66726D),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${log.totalCalories} kkal | ${log.totalSaltGram.toStringAsFixed(2)}g garam | ${log.totalSugarGram.toStringAsFixed(1)}g gula',
                  style: const TextStyle(
                    color: Color(0xFF20251F),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FoodLogHistoryCard extends StatelessWidget {
  const FoodLogHistoryCard({
    required this.log,
    required this.onEdit,
    required this.onDelete,
    super.key,
  });

  final FoodLogDraft log;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: _softCardDecoration(radius: 18),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFD9F4E5),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(Icons.restaurant, color: Color(0xFF005447)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${log.mealTitle} · ${log.totalCalories} kkal',
                  style: const TextStyle(
                    color: Color(0xFF20251F),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  log.items.map((item) => item.food.name).join(', '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF66726D),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Opsi catatan',
            onSelected: (value) {
              if (value == 'edit') {
                onEdit();
              } else {
                onDelete();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'edit', child: Text('Edit')),
              PopupMenuItem(value: 'delete', child: Text('Hapus')),
            ],
          ),
        ],
      ),
    );
  }
}

class DateNavigationBar extends StatelessWidget {
  const DateNavigationBar({
    required this.selectedDate,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final DateTime selectedDate;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final isToday = DateUtils.isSameDay(selectedDate, DateTime.now());
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final label = isToday
        ? 'Hari ini'
        : '${selectedDate.day} ${months[selectedDate.month - 1]} ${selectedDate.year}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: _softCardDecoration(radius: 18),
      child: Row(
        children: [
          IconButton(
            key: const Key('previous-food-date'),
            tooltip: 'Hari sebelumnya',
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF005447),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  isToday ? 'Catatan aktif' : 'Riwayat harian',
                  style: const TextStyle(
                    color: Color(0xFF66726D),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: const Key('next-food-date'),
            tooltip: 'Hari berikutnya',
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

class MealChecklist extends StatelessWidget {
  const MealChecklist({required this.logs, super.key});

  final List<FoodLogDraft> logs;

  @override
  Widget build(BuildContext context) {
    const meals = ['Pagi', 'Siang', 'Malam', 'Camilan'];
    final completed =
        meals.where((meal) => logs.any((log) => log.mealTitle == meal)).length;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE2F7ED),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Checklist hari ini',
                  style: TextStyle(
                    color: Color(0xFF005447),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                '$completed/4',
                style: const TextStyle(
                  color: Color(0xFF005447),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              for (var index = 0; index < meals.length; index++) ...[
                Expanded(
                  child: Column(
                    children: [
                      Icon(
                        logs.any((log) => log.mealTitle == meals[index])
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: const Color(0xFF005447),
                        size: 20,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        meals[index],
                        style: const TextStyle(
                          color: Color(0xFF46534E),
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (index != meals.length - 1)
                  Container(
                    width: 8,
                    height: 1,
                    color: const Color(0xFF9BD9C1),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class MealInputButton extends StatelessWidget {
  const MealInputButton({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onPressed,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      key: Key('meal-input-$title'),
      style: FilledButton.styleFrom(
        padding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF20251F),
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      onPressed: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F7A6550),
              blurRadius: 18,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF20251F),
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF66726D),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.add_circle, color: Color(0xFF005447)),
          ],
        ),
      ),
    );
  }
}

class RecommendationData {
  const RecommendationData({
    required this.title,
    required this.description,
    required this.mealCategory,
    required this.items,
  });

  final String title;
  final String description;
  final String mealCategory;
  final List<RecommendationItemData> items;

  factory RecommendationData.fromBackend(Map<String, dynamic> json) {
    final rawItems = json['items'];
    return RecommendationData(
      title: json['title']?.toString() ?? 'Rekomendasi',
      description: json['description']?.toString() ?? '',
      mealCategory: json['mealCategory']?.toString() ?? 'semua waktu makan',
      items: rawItems is List
          ? rawItems
              .whereType<Map<String, dynamic>>()
              .map(RecommendationItemData.fromBackend)
              .toList()
          : const [],
    );
  }
}

class RecommendationItemData {
  const RecommendationItemData({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  factory RecommendationItemData.fromBackend(Map<String, dynamic> json) {
    final label = json['label']?.toString() ?? 'Detail';
    final value = json['value']?.toString();
    return RecommendationItemData(
      label: label,
      value: value ?? '',
    );
  }
}

class EducationData {
  const EducationData({
    required this.title,
    required this.excerpt,
    required this.content,
    required this.category,
    required this.imageUrl,
  });

  final String title;
  final String excerpt;
  final String content;
  final String category;
  final String imageUrl;

  IconData get icon => switch (category.toLowerCase()) {
        'aktivitas' => Icons.directions_walk,
        'kebiasaan' => Icons.bedtime_outlined,
        'asupan gula' => Icons.local_drink_outlined,
        _ => Icons.water_drop_outlined,
      };

  Color get color => switch (category.toLowerCase()) {
        'aktivitas' => const Color(0xFFDDE6FF),
        'kebiasaan' => const Color(0xFFFFD9D7),
        'asupan gula' => const Color(0xFFFFE8A3),
        _ => const Color(0xFFD9F4E5),
      };

  factory EducationData.fromBackend(Map<String, dynamic> json) {
    return EducationData(
      title: json['title']?.toString() ?? 'Edukasi',
      excerpt: json['excerpt']?.toString() ?? '',
      content: json['content']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Kesehatan',
      imageUrl: json['imageUrl']?.toString() ?? '',
    );
  }
}

class RecipeData {
  const RecipeData({
    required this.title,
    required this.day,
    required this.note,
    required this.tag,
    required this.imageUrl,
    required this.calories,
    required this.saltGram,
    required this.sugarGram,
    required this.ingredients,
    required this.steps,
    required this.mealCategories,
    this.cycleDay,
    this.cycleMeal,
    this.servingTime,
  });

  final String title;
  final String day;
  final String note;
  final String tag;
  final String imageUrl;
  final int calories;
  final double saltGram;
  final double sugarGram;
  final List<String> ingredients;
  final List<String> steps;
  final List<String> mealCategories;
  final int? cycleDay;
  final String? cycleMeal;
  final String? servingTime;

  factory RecipeData.fromBackend(Map<String, dynamic> json) {
    final tags = (json['tags'] as List<dynamic>? ?? [])
        .map((item) => item.toString())
        .toList();
    final categories = (json['mealCategories'] as List<dynamic>? ?? [])
        .map((item) => item.toString())
        .toList();
    return RecipeData(
      title: json['title']?.toString() ?? 'Resep',
      day: categories.firstOrNull?.replaceAll('_', ' ') ?? 'Menu sehat',
      note: json['description']?.toString() ?? '',
      tag: tags.firstOrNull ?? 'Rendah garam',
      imageUrl: json['imageUrl']?.toString() ?? '',
      calories: (json['caloriesKcal'] as num? ?? 0).round(),
      saltGram: (json['sodiumMg'] as num? ?? 0).toDouble() / 400,
      sugarGram: (json['sugarGram'] as num? ?? 0).toDouble(),
      ingredients: (json['ingredients'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      steps: (json['instructions'] as List<dynamic>? ?? [])
          .map((item) => item.toString())
          .toList(),
      mealCategories: categories,
      cycleDay: (json['cycleDay'] as num?)?.round(),
      cycleMeal: json['cycleMeal']?.toString(),
      servingTime: json['servingTime']?.toString(),
    );
  }
}

class RecipeSuggestionCard extends StatelessWidget {
  const RecipeSuggestionCard({
    required this.recipe,
    required this.onTap,
    super.key,
  });

  final RecipeData recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x267A6550),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                recipe.imageUrl,
                fit: BoxFit.cover,
                cacheWidth: 600,
                errorBuilder: (context, error, stackTrace) {
                  return const RecipeImageFallback();
                },
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Color(0x1A001A14),
                      Color(0xE6001F18),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, .45, 1],
                  ),
                ),
              ),
              Positioned(
                left: 9,
                top: 9,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .92),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    recipe.day,
                    style: const TextStyle(
                      color: Color(0xFF005447),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 9,
                top: 9,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE8A3),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    recipe.tag,
                    style: const TextStyle(
                      color: Color(0xFF7B5600),
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 9,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            recipe.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              height: 1.15,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            recipe.note,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xDFFFFFFF),
                              fontSize: 9,
                              height: 1.3,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 27,
                      height: 27,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_forward,
                        color: Color(0xFF005447),
                        size: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RecipeDetailPage extends StatelessWidget {
  const RecipeDetailPage({required this.recipe, super.key});

  final RecipeData recipe;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFAF1),
      body: AppBackground(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 270,
              pinned: true,
              backgroundColor: const Color(0xFF005447),
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      recipe.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const RecipeImageFallback(),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.transparent, Color(0xD9001F18)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 18,
                      right: 18,
                      bottom: 20,
                      child: Text(
                        recipe.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: RecipeMetric(
                          icon: Icons.local_fire_department_outlined,
                          value: '${recipe.calories}',
                          label: 'kkal',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RecipeMetric(
                          icon: Icons.water_drop_outlined,
                          value: '${recipe.saltGram}g',
                          label: 'garam',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: RecipeMetric(
                          icon: Icons.cookie_outlined,
                          value: '${recipe.sugarGram}g',
                          label: 'gula',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const SectionTitle('Bahan'),
                  const SizedBox(height: 8),
                  DetailList(items: recipe.ingredients),
                  const SizedBox(height: 20),
                  const SectionTitle('Cara memasak'),
                  const SizedBox(height: 8),
                  DetailList(items: recipe.steps, numbered: true),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9F4E5),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_outlined, color: Color(0xFF005447)),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Gunakan rempah untuk memperkuat rasa tanpa menambah garam.',
                            style: TextStyle(
                              color: Color(0xFF005447),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RecipeLibraryPage extends StatefulWidget {
  const RecipeLibraryPage({required this.recipes, super.key});

  final List<RecipeData> recipes;

  @override
  State<RecipeLibraryPage> createState() => _RecipeLibraryPageState();
}

class _RecipeLibraryPageState extends State<RecipeLibraryPage> {
  static const _favoritesKey = 'sididi_recipe_favorites';
  String _query = '';
  final Set<String> _favorites = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _favorites.addAll(preferences.getStringList(_favoritesKey) ?? const []);
    });
  }

  Future<void> _toggleFavorite(String title) async {
    setState(() {
      if (!_favorites.add(title)) {
        _favorites.remove(title);
      }
    });
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_favoritesKey, _favorites.toList());
  }

  @override
  Widget build(BuildContext context) {
    final cycleDays = _cycleDays(widget.recipes);
    final tabs = ['Semua', for (final day in cycleDays) 'Hari $day'];

    return Scaffold(
      appBar: AppBar(title: const Text('Rekomendasi harian')),
      body: DefaultTabController(
        length: tabs.length,
        child: AppBackground(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
                child: TextField(
                  key: const Key('recipe-search-field'),
                  onChanged: (value) => setState(() => _query = value),
                  decoration: const InputDecoration(
                    labelText: 'Cari menu',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: const Color(0xFF005447),
                  unselectedLabelColor: const Color(0xFF66726D),
                  indicatorColor: const Color(0xFF00A884),
                  indicatorWeight: 3,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                  ),
                  tabs: [for (final label in tabs) Tab(text: label)],
                ),
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _RecipeTabList(
                      recipes: _filteredRecipes(widget.recipes),
                      favorites: _favorites,
                      onToggleFavorite: _toggleFavorite,
                    ),
                    for (final day in cycleDays)
                      _RecipeTabList(
                        recipes: _filteredRecipes(
                          widget.recipes
                              .where((recipe) => recipe.cycleDay == day)
                              .toList(),
                        ),
                        favorites: _favorites,
                        onToggleFavorite: _toggleFavorite,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<int> _cycleDays(List<RecipeData> recipes) {
    final days = recipes
        .map((recipe) => recipe.cycleDay)
        .whereType<int>()
        .toSet()
        .toList()
      ..sort();
    return days;
  }

  List<RecipeData> _filteredRecipes(List<RecipeData> source) {
    final query = _query.trim().toLowerCase();
    final recipes = source.where((recipe) {
      if (query.isEmpty) return true;
      final searchable = [
        recipe.title,
        recipe.note,
        recipe.tag,
        recipe.cycleMeal ?? '',
        recipe.servingTime ?? '',
        ...recipe.ingredients,
      ].join(' ').toLowerCase();
      return searchable.contains(query);
    }).toList()
      ..sort(_compareRecipe);
    return recipes;
  }

  int _compareRecipe(RecipeData left, RecipeData right) {
    final dayCompare = (left.cycleDay ?? 99).compareTo(right.cycleDay ?? 99);
    if (dayCompare != 0) return dayCompare;

    final mealCompare = _mealOrder(left.mealCategories)
        .compareTo(_mealOrder(right.mealCategories));
    if (mealCompare != 0) return mealCompare;

    final timeCompare =
        (left.servingTime ?? '').compareTo(right.servingTime ?? '');
    if (timeCompare != 0) return timeCompare;

    return left.title.compareTo(right.title);
  }

  int _mealOrder(List<String> categories) {
    final category = categories.firstOrNull ?? '';
    return switch (category) {
      'sarapan' => 0,
      'makan_siang' => 2,
      'makan_malam' => 3,
      'camilan' => 1,
      _ => 4,
    };
  }
}

class _RecipeTabList extends StatelessWidget {
  const _RecipeTabList({
    required this.recipes,
    required this.favorites,
    required this.onToggleFavorite,
  });

  final List<RecipeData> recipes;
  final Set<String> favorites;
  final ValueChanged<String> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    if (recipes.isEmpty) {
      return const Center(child: Text('Resep tidak ditemukan'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 26),
      physics: const BouncingScrollPhysics(),
      itemCount: recipes.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return Container(
          padding: const EdgeInsets.all(10),
          decoration: _softCardDecoration(radius: 18),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  recipe.imageUrl,
                  width: 82,
                  height: 78,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const RecipeImageFallback(),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecipeDetailPage(recipe: recipe),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _recipeScheduleLabel(recipe),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF00846F),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recipe.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _recipeNutritionLabel(recipe),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF66726D),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Favorit',
                onPressed: () => onToggleFavorite(recipe.title),
                icon: Icon(
                  favorites.contains(recipe.title)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: const Color(0xFFC94B56),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _recipeScheduleLabel(RecipeData recipe) {
    final parts = [
      if (recipe.cycleDay != null) 'Hari ${recipe.cycleDay}',
      recipe.cycleMeal ?? recipe.day,
      if ((recipe.servingTime ?? '').isNotEmpty) recipe.servingTime!,
    ];
    return parts.where((part) => part.trim().isNotEmpty).join(' · ');
  }

  String _recipeNutritionLabel(RecipeData recipe) {
    if (recipe.calories == 0 && recipe.saltGram == 0 && recipe.sugarGram == 0) {
      final count = recipe.ingredients.length;
      return '$count komponen menu';
    }
    return '${recipe.calories} kkal · ${recipe.saltGram}g garam';
  }
}

class RecipeMetric extends StatelessWidget {
  const RecipeMetric({
    required this.icon,
    required this.value,
    required this.label,
    super.key,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: _softCardDecoration(radius: 16),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF005447), size: 20),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900),
          ),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF66726D),
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class DetailList extends StatelessWidget {
  const DetailList({required this.items, this.numbered = false, super.key});

  final List<String> items;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _softCardDecoration(radius: 18),
      child: Column(
        children: [
          for (var index = 0; index < items.length; index++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: const Color(0xFFD9F4E5),
                  child: Text(
                    numbered ? '${index + 1}' : '•',
                    style: const TextStyle(
                      color: Color(0xFF005447),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    items[index],
                    style: const TextStyle(
                      color: Color(0xFF46534E),
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            if (index != items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class RecipeImageFallback extends StatelessWidget {
  const RecipeImageFallback({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFD9F4E5),
      alignment: Alignment.center,
      child: const Icon(
        Icons.restaurant_menu,
        color: Color(0xFF005447),
        size: 48,
      ),
    );
  }
}

class NoteMetricTile extends StatelessWidget {
  const NoteMetricTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.iconColor,
    super.key,
  });

  final String title;
  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      padding: const EdgeInsets.all(18),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          colors: [
            Colors.white,
            color.withValues(alpha: 0.78),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x147A6550),
            blurRadius: 24,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            top: -18,
            child: Icon(
              icon,
              size: 82,
              color: iconColor.withValues(alpha: 0.10),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: iconColor.withValues(alpha: 0.18),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: iconColor, size: 32),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF20251F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ActivityLogTile extends StatelessWidget {
  const ActivityLogTile({
    required this.title,
    required this.time,
    required this.trailingTitle,
    required this.trailingSubtitle,
    required this.icon,
    required this.color,
    required this.iconColor,
    this.isPill = false,
    super.key,
  });

  final String title;
  final String time;
  final String trailingTitle;
  final String trailingSubtitle;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final bool isPill;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _softCardDecoration(radius: 24),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF20251F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(color: Color(0xFF5B625A)),
                ),
              ],
            ),
          ),
          if (isPill)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFFFD9D7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                trailingTitle,
                style: const TextStyle(
                  color: Color(0xFFC94B56),
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  trailingTitle,
                  style: const TextStyle(
                    color: Color(0xFF075747),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  trailingSubtitle,
                  style: const TextStyle(color: Color(0xFF5B625A)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class WeeklySummaryPanel extends StatelessWidget {
  const WeeklySummaryPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFD9F4E5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleIcon(
            icon: Icons.favorite,
            color: Color(0xFFC0E9D2),
            iconColor: Color(0xFF075747),
          ),
          SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ringkasan Mingguan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF075747),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Tekanan darah Ibu stabil minggu ini. Terus pertahankan pola makan sehat dan istirahat yang cukup ya, Bu.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: Color(0xFF54715F),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressCategoryGrid extends StatelessWidget {
  const ProgressCategoryGrid({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<IntakeProgressData> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            for (var index = 0; index < 2; index++) ...[
              Expanded(
                child: ProgressCategoryTile(
                  item: items[index],
                  isSelected: selectedIndex == index,
                  onTap: () => onSelected(index),
                ),
              ),
              if (index == 0) const SizedBox(width: 10),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var index = 2; index < 4; index++) ...[
              Expanded(
                child: ProgressCategoryTile(
                  item: items[index],
                  isSelected: selectedIndex == index,
                  onTap: () => onSelected(index),
                ),
              ),
              if (index == 2) const SizedBox(width: 10),
            ],
          ],
        ),
      ],
    );
  }
}

class ProgressCategoryTile extends StatelessWidget {
  const ProgressCategoryTile({
    required this.item,
    required this.isSelected,
    required this.onTap,
    super.key,
  });

  final IntakeProgressData item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color:
                isSelected ? item.color : Colors.white.withValues(alpha: .82),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color:
                  isSelected ? item.color : item.color.withValues(alpha: .18),
              width: isSelected ? 1.6 : 1,
            ),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: item.color.withValues(alpha: .22),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: .18)
                      : item.color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  item.icon,
                  color: isSelected ? Colors.white : item.color,
                  size: 19,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color:
                            isSelected ? Colors.white : const Color(0xFF20251F),
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white.withValues(alpha: .82)
                            : const Color(0xFF66726D),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IntakeProgressPanel extends StatelessWidget {
  const IntakeProgressPanel({
    required this.title,
    required this.value,
    required this.unit,
    required this.target,
    required this.progress,
    required this.icon,
    required this.color,
    required this.notes,
    super.key,
  });

  final String title;
  final String value;
  final String unit;
  final String target;
  final double progress;
  final IconData icon;
  final Color color;
  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _softCardDecoration(radius: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF20251F),
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      target,
                      style: const TextStyle(
                        color: Color(0xFF66726D),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  height: .95,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      color: Color(0xFF66726D),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          _ProgressLine(value: progress, color: color),
          const SizedBox(height: 18),
          for (final note in notes) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle, color: color, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note,
                    style: const TextStyle(
                      color: Color(0xFF46534E),
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class WeeklyIntakeTrend extends StatelessWidget {
  const WeeklyIntakeTrend({
    required this.item,
    required this.isWeekly,
    required this.values,
    required this.labels,
    super.key,
  });

  final IntakeProgressData item;
  final bool isWeekly;
  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _softCardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isWeekly ? 'Tren 7 hari' : 'Rincian hari ini',
            style: const TextStyle(
              color: Color(0xFF20251F),
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isWeekly
                ? 'Akumulasi konsumsi per hari dalam 7 hari terakhir.'
                : 'Konsumsi hari ini dipisah per waktu makan.',
            style: const TextStyle(
              color: Color(0xFF66726D),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            child: CustomPaint(
              key: const Key('intake-line-chart'),
              painter: IntakeLineChartPainter(
                values: values,
                labels: labels,
                color: item.color,
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class IntakeLineChartPainter extends CustomPainter {
  const IntakeLineChartPainter({
    required this.values,
    required this.labels,
    required this.color,
  });

  final List<double> values;
  final List<String> labels;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 8.0;
    const right = 8.0;
    const top = 10.0;
    const labelHeight = 24.0;
    final chartBottom = size.height - labelHeight;
    final chartWidth = size.width - left - right;
    final chartHeight = chartBottom - top;

    final gridPaint = Paint()
      ..color = const Color(0xFFE6E4DC)
      ..strokeWidth = 1;
    for (var index = 0; index < 4; index++) {
      final y = top + chartHeight * index / 3;
      canvas.drawLine(
          Offset(left, y), Offset(size.width - right, y), gridPaint);
    }

    final points = <Offset>[
      for (var index = 0; index < values.length; index++)
        Offset(
          left + chartWidth * index / math.max(1, values.length - 1),
          chartBottom - chartHeight * values[index].clamp(0, 1),
        ),
    ];

    final areaPath = Path()
      ..moveTo(points.first.dx, chartBottom)
      ..lineTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      areaPath.lineTo(point.dx, point.dy);
    }
    areaPath
      ..lineTo(points.last.dx, chartBottom)
      ..close();
    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          colors: [
            color.withValues(alpha: .28),
            color.withValues(alpha: .02),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(left, top, chartWidth, chartHeight)),
    );

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      linePath.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    for (var index = 0; index < points.length; index++) {
      final point = points[index];
      canvas.drawCircle(point, index == points.length - 1 ? 6 : 4,
          Paint()..color = Colors.white);
      canvas.drawCircle(
        point,
        index == points.length - 1 ? 4 : 2.5,
        Paint()..color = color,
      );

      final labelPainter = TextPainter(
        text: TextSpan(
          text: labels[index],
          style: const TextStyle(
            color: Color(0xFF66726D),
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      labelPainter.paint(
        canvas,
        Offset(
          (point.dx - labelPainter.width / 2)
              .clamp(0, size.width - labelPainter.width),
          chartBottom + 7,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant IntakeLineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.labels != labels ||
        oldDelegate.color != color;
  }
}

class BloodPressureChartCard extends StatelessWidget {
  const BloodPressureChartCard({required this.history, super.key});

  final List<BloodPressureEntry> history;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _softCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle('Tekanan Darah'),
                    SizedBox(height: 6),
                    Text(
                      '7 HARI TERAKHIR',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0,
                        color: Color(0xFF3C4740),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text.rich(
                    TextSpan(
                      text: '${history.first.systolic}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF075747),
                      ),
                      children: [
                        TextSpan(
                          text: '/${history.first.diastolic}',
                          style: const TextStyle(fontSize: 17),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'mmHg (Terbaru)',
                    style: TextStyle(
                      color: Color(0xFF075747),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 26),
          SizedBox(
            height: 150,
            child: CustomPaint(
              painter: IntakeLineChartPainter(
                values: history.reversed
                    .map((entry) =>
                        (entry.systolic / 180).clamp(0, 1).toDouble())
                    .toList(),
                labels: List.generate(
                  history.length,
                  (index) => '${index + 1}',
                ),
                color: const Color(0xFF005447),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class WeightChartCard extends StatelessWidget {
  const WeightChartCard({required this.history, super.key});

  final List<WeightEntry> history;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _softCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(child: SectionTitle('Berat Badan')),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFE2F7ED),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${history.first.value.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                    color: Color(0xFF075747),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            '4 MINGGU TERAKHIR',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
              color: Color(0xFF3C4740),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 150,
            child: CustomPaint(
              painter: IntakeLineChartPainter(
                values: history.reversed
                    .map((entry) => (entry.value / 100).clamp(0, 1).toDouble())
                    .toList(),
                labels: List.generate(
                  history.length,
                  (index) => '${index + 1}',
                ),
                color: const Color(0xFF2D7DD2),
              ),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileChip extends StatelessWidget {
  const ProfileChip({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFBDEDD7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF4D7466),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class ProfileHealthActionCard extends StatelessWidget {
  const ProfileHealthActionCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.note,
    required this.icon,
    required this.color,
    required this.iconColor,
    required this.onPressed,
    super.key,
  });

  final String title;
  final String value;
  final String unit;
  final String note;
  final IconData icon;
  final Color color;
  final Color iconColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _softCardDecoration(radius: 24),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: iconColor, size: 30),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF66726D),
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF20251F),
                          fontSize: 24,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        unit,
                        style: const TextStyle(
                          color: Color(0xFF66726D),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  note,
                  style: const TextStyle(
                    color: Color(0xFF66726D),
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            key: Key('update-$title'),
            tooltip: 'Update',
            onPressed: onPressed,
            icon: const Icon(Icons.edit),
          ),
        ],
      ),
    );
  }
}

class HealthHistoryPanel extends StatelessWidget {
  const HealthHistoryPanel({
    required this.bloodPressureHistory,
    required this.weightHistory,
    super.key,
  });

  final List<BloodPressureEntry> bloodPressureHistory;
  final List<WeightEntry> weightHistory;

  @override
  Widget build(BuildContext context) {
    final latestBloodPressure = bloodPressureHistory.firstOrNull;
    final latestWeight = weightHistory.firstOrNull;

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => HealthHistoryPage(
            bloodPressureHistory: bloodPressureHistory,
            weightHistory: weightHistory,
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: _softCardDecoration(radius: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Expanded(
                  child: Text(
                    'Riwayat terbaru',
                    style: TextStyle(
                      color: Color(0xFF20251F),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Color(0xFF005447)),
              ],
            ),
            const SizedBox(height: 10),
            if (latestBloodPressure != null)
              HealthHistoryRow(
                icon: Icons.monitor_heart_outlined,
                label: latestBloodPressure.label,
                value: '${latestBloodPressure.value} mmHg',
              ),
            if (latestBloodPressure != null && latestWeight != null)
              const Divider(height: 18),
            if (latestWeight != null)
              HealthHistoryRow(
                icon: Icons.scale_outlined,
                label: latestWeight.label,
                value: '${latestWeight.value.toStringAsFixed(1)} kg',
              ),
            if (latestBloodPressure == null && latestWeight == null)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Belum ada riwayat kesehatan. Mulai catat dari menu pemantauan tubuh.',
                  style: TextStyle(
                    color: Color(0xFF66726D),
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class HealthHistoryPage extends StatelessWidget {
  const HealthHistoryPage({
    required this.bloodPressureHistory,
    required this.weightHistory,
    super.key,
  });

  final List<BloodPressureEntry> bloodPressureHistory;
  final List<WeightEntry> weightHistory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Kesehatan')),
      body: AppBackground(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            if (bloodPressureHistory.isNotEmpty)
              BloodPressureChartCard(history: bloodPressureHistory)
            else
              const EmptyHealthHistoryCard(
                icon: Icons.monitor_heart_outlined,
                title: 'Tekanan Darah',
              ),
            const SizedBox(height: 14),
            if (weightHistory.isNotEmpty)
              WeightChartCard(history: weightHistory)
            else
              const EmptyHealthHistoryCard(
                icon: Icons.scale_outlined,
                title: 'Berat Badan',
              ),
            const SizedBox(height: 22),
            const SectionTitle('Tekanan darah'),
            const SizedBox(height: 10),
            for (final entry in bloodPressureHistory) ...[
              HealthHistoryRow(
                icon: Icons.monitor_heart_outlined,
                label: entry.label,
                value: '${entry.value} mmHg',
              ),
              const Divider(height: 18),
            ],
            const SizedBox(height: 16),
            const SectionTitle('Berat badan'),
            const SizedBox(height: 10),
            for (final entry in weightHistory) ...[
              HealthHistoryRow(
                icon: Icons.scale_outlined,
                label: entry.label,
                value: '${entry.value.toStringAsFixed(1)} kg',
              ),
              const Divider(height: 18),
            ],
          ],
        ),
      ),
    );
  }
}

class EmptyHealthHistoryCard extends StatelessWidget {
  const EmptyHealthHistoryCard({
    required this.icon,
    required this.title,
    super.key,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _softCardDecoration(),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF08725D)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF20251F),
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Belum ada data yang dicatat.',
                  style: TextStyle(
                    color: Color(0xFF66726D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HealthHistoryRow extends StatelessWidget {
  const HealthHistoryRow({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF005447), size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF66726D),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF20251F),
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class BloodPressureInputSheet extends StatefulWidget {
  const BloodPressureInputSheet({super.key});

  @override
  State<BloodPressureInputSheet> createState() =>
      _BloodPressureInputSheetState();
}

class _BloodPressureInputSheetState extends State<BloodPressureInputSheet> {
  final _systolic = TextEditingController(text: '120');
  final _diastolic = TextEditingController(text: '80');
  String? _error;

  @override
  void dispose() {
    _systolic.dispose();
    _diastolic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MetricInputSheet(
      title: 'Update tekanan darah',
      icon: Icons.monitor_heart_outlined,
      error: _error,
      fields: [
        Expanded(
          child: TextField(
            key: const Key('systolic-field'),
            controller: _systolic,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Sistolik'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            key: const Key('diastolic-field'),
            controller: _diastolic,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Diastolik'),
          ),
        ),
      ],
      onSave: () {
        final systolic = int.tryParse(_systolic.text);
        final diastolic = int.tryParse(_diastolic.text);
        if (systolic == null ||
            diastolic == null ||
            systolic < 70 ||
            systolic > 250 ||
            diastolic < 40 ||
            diastolic > 150 ||
            systolic <= diastolic) {
          setState(() => _error = 'Masukkan tekanan darah yang valid.');
        } else {
          Navigator.pop(
            context,
            BloodPressureEntry(
              systolic: systolic,
              diastolic: diastolic,
              label: 'Baru saja',
            ),
          );
        }
      },
    );
  }
}

class WeightInputSheet extends StatefulWidget {
  const WeightInputSheet({super.key});

  @override
  State<WeightInputSheet> createState() => _WeightInputSheetState();
}

class _WeightInputSheetState extends State<WeightInputSheet> {
  final _weight = TextEditingController(text: '62.0');
  String? _error;

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MetricInputSheet(
      title: 'Update berat badan',
      icon: Icons.scale_outlined,
      error: _error,
      fields: [
        Expanded(
          child: TextField(
            key: const Key('weight-field'),
            controller: _weight,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Berat badan',
              suffixText: 'kg',
            ),
          ),
        ),
      ],
      onSave: () {
        final value = double.tryParse(_weight.text);
        if (value == null || value < 25 || value > 250) {
          setState(() => _error = 'Berat badan harus antara 25-250 kg.');
        } else {
          Navigator.pop(
            context,
            WeightEntry(value: value, label: 'Baru saja'),
          );
        }
      },
    );
  }
}

class MetricInputSheet extends StatelessWidget {
  const MetricInputSheet({
    required this.title,
    required this.icon,
    required this.fields,
    required this.onSave,
    this.error,
    super.key,
  });

  final String title;
  final IconData icon;
  final List<Widget> fields;
  final VoidCallback onSave;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF005447)),
              const SizedBox(width: 8),
              Expanded(child: SectionTitle(title)),
            ],
          ),
          const SizedBox(height: 16),
          Row(children: fields),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: const TextStyle(
                color: Color(0xFFC94B56),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const Key('save-health-metric'),
            onPressed: onSave,
            icon: const Icon(Icons.check),
            label: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class TargetCard extends StatelessWidget {
  const TargetCard({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.progress,
    super.key,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _softCardDecoration(),
      child: Row(
        children: [
          CircleIcon(
            icon: icon,
            color: const Color(0xFFF0EDE5),
            iconColor: const Color(0xFF075747),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0,
                    color: Color(0xFF3C4740),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF20251F),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        unit,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF5B625A),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _ProgressLine(
                  value: progress,
                  color: const Color(0xFF67C7A4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsPanel extends StatefulWidget {
  const SettingsPanel({super.key});

  @override
  State<SettingsPanel> createState() => _SettingsPanelState();
}

class _SettingsPanelState extends State<SettingsPanel> {
  static const _reminderEnabledKey = 'sididi_reminder_enabled';
  static const _reminderHourKey = 'sididi_reminder_hour';
  static const _reminderMinuteKey = 'sididi_reminder_minute';
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 8, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadReminder();
  }

  Future<void> _loadReminder() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _reminderEnabled = preferences.getBool(_reminderEnabledKey) ?? false;
      _reminderTime = TimeOfDay(
        hour: preferences.getInt(_reminderHourKey) ?? 8,
        minute: preferences.getInt(_reminderMinuteKey) ?? 0,
      );
    });
  }

  Future<void> _setReminder() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (time == null || !mounted) {
      return;
    }

    try {
      final scheduled =
          await NotificationService.instance.scheduleDailyReminder(
        hour: time.hour,
        minute: time.minute,
      );
      if (!mounted) return;

      if (!scheduled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Izin notifikasi diperlukan untuk mengaktifkan pengingat.',
            ),
          ),
        );
        return;
      }

      final preferences = await SharedPreferences.getInstance();
      await Future.wait([
        preferences.setBool(_reminderEnabledKey, true),
        preferences.setInt(_reminderHourKey, time.hour),
        preferences.setInt(_reminderMinuteKey, time.minute),
      ]);
      if (!mounted) return;
      setState(() {
        _reminderEnabled = true;
        _reminderTime = time;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengingat belum berhasil diaktifkan. Coba lagi.'),
        ),
      );
    }
  }

  Future<void> _disableReminder() async {
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.setBool(_reminderEnabledKey, false),
      NotificationService.instance.cancelDailyReminder(),
    ]);
    setState(() => _reminderEnabled = false);
  }

  void _showInfo(String title, String message, IconData icon) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleIcon(
              icon: icon,
              color: const Color(0xFFD9F4E5),
              iconColor: const Color(0xFF005447),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF66726D), height: 1.4),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Mengerti'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: _softCardDecoration(),
      child: Column(
        children: [
          SettingsRow(
            icon: Icons.alarm,
            title: 'Pengingat Harian',
            subtitle: _reminderEnabled
                ? 'Aktif pukul ${_reminderTime.format(context)}'
                : 'Belum diaktifkan',
            onTap: _setReminder,
            trailing: Switch(
              value: _reminderEnabled,
              onChanged: (enabled) {
                if (enabled) {
                  _setReminder();
                } else {
                  _disableReminder();
                }
              },
            ),
          ),
          SettingsRow(
            icon: Icons.help_outline,
            title: 'Bantuan',
            subtitle: 'Panduan penggunaan SIDIDI',
            onTap: () => _showInfo(
              'Bantuan SIDIDI',
              'Gunakan Catatan untuk mencatat makanan, Perkembangan untuk melihat tren, dan Profil untuk memperbarui kondisi tubuh.',
              Icons.help_outline,
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            CircleIcon(
              icon: icon,
              color: const Color(0xFFF0EDE5),
              iconColor: const Color(0xFF3C4740),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF20251F),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF66726D),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right, color: Color(0xFF3C4740)),
          ],
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w900,
        color: Color(0xFF075747),
      ),
    );
  }
}

class CircleIcon extends StatelessWidget {
  const CircleIcon({
    required this.icon,
    required this.color,
    required this.iconColor,
    super.key,
  });

  final IconData icon;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(icon, color: iconColor),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({
    required this.value,
    required this.color,
  });

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value.clamp(0.0, 1.0),
        minHeight: 8,
        backgroundColor: const Color(0xFFE7E2D8),
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}

class _SididiNavigationBar extends StatelessWidget {
  const _SididiNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: const Color(0xFFFFE9C2)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1F7A6550),
              blurRadius: 28,
              offset: Offset(0, 14),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onDestinationSelected,
          height: 70,
          elevation: 0,
          backgroundColor: Colors.transparent,
          indicatorColor: const Color(0xFF005447),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Color(0xFF596660)),
              selectedIcon: Icon(Icons.home, color: Colors.white),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline, color: Color(0xFF596660)),
              selectedIcon: Icon(Icons.add_circle, color: Colors.white),
              label: 'Catatan',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined, color: Color(0xFF596660)),
              selectedIcon: Icon(Icons.insights, color: Colors.white),
              label: 'Perkembangan',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline, color: Color(0xFF596660)),
              selectedIcon: Icon(Icons.person, color: Colors.white),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

class AppBackgroundPainter extends CustomPainter {
  const AppBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final mintBand = Paint()
      ..color = const Color(0x1F67C7A4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final peachBand = Paint()
      ..color = const Color(0x18E85D4F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final topPath = Path()
      ..moveTo(-40, size.height * .12)
      ..cubicTo(
        size.width * .22,
        size.height * .04,
        size.width * .55,
        size.height * .18,
        size.width + 40,
        size.height * .08,
      );
    canvas.drawPath(topPath, mintBand);

    final middlePath = Path()
      ..moveTo(-30, size.height * .52)
      ..cubicTo(
        size.width * .24,
        size.height * .44,
        size.width * .62,
        size.height * .62,
        size.width + 30,
        size.height * .50,
      );
    canvas.drawPath(middlePath, peachBand);

    final bottomPath = Path()
      ..moveTo(size.width * .08, size.height + 20)
      ..cubicTo(
        size.width * .32,
        size.height * .86,
        size.width * .62,
        size.height * .96,
        size.width * .96,
        size.height * .82,
      );
    canvas.drawPath(bottomPath, mintBand..strokeWidth = 12);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BloodPressureChartPainter extends CustomPainter {
  const BloodPressureChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE3E0D6)
      ..strokeWidth = 1;
    final fillPaint = Paint()
      ..color = const Color(0xFFD7E5DA)
      ..style = PaintingStyle.fill;
    final systolicPaint = Paint()
      ..color = const Color(0xFF075747)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final diastolicPaint = Paint()
      ..color = const Color(0xFF86D9BC)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final chartHeight = size.height - 42;
    for (final y in [20.0, chartHeight / 2, chartHeight - 18]) {
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final systolic = [
      Offset(0, chartHeight * .35),
      Offset(size.width * .22, chartHeight * .47),
      Offset(size.width * .44, chartHeight * .31),
      Offset(size.width * .66, chartHeight * .52),
      Offset(size.width, chartHeight * .22),
    ];
    final diastolic = [
      Offset(0, chartHeight * .76),
      Offset(size.width * .22, chartHeight * .83),
      Offset(size.width * .44, chartHeight * .70),
      Offset(size.width * .66, chartHeight * .88),
      Offset(size.width, chartHeight * .66),
    ];
    final systolicPath = _smoothPath(systolic);
    final fillPath = Path.from(systolicPath)
      ..lineTo(size.width, chartHeight)
      ..lineTo(0, chartHeight)
      ..close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(systolicPath, systolicPaint);
    _drawDashedPath(canvas, _smoothPath(diastolic), diastolicPaint);

    final markerPaint = Paint()
      ..color = const Color(0xFFF8F6EF)
      ..style = PaintingStyle.fill;
    for (final point in systolic.skip(1)) {
      canvas.drawCircle(point, 6, markerPaint);
      canvas.drawCircle(point, 6, systolicPaint);
    }

    const labels = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (var index = 0; index < labels.length; index++) {
      textPainter.text = TextSpan(
        text: labels[index],
        style: TextStyle(
          color: index == labels.length - 1
              ? const Color(0xFF075747)
              : const Color(0xFF3C4740),
          fontSize: 12,
          fontWeight:
              index == labels.length - 1 ? FontWeight.w900 : FontWeight.w700,
        ),
      );
      textPainter.layout();
      final x = index * (size.width / (labels.length - 1));
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height - 25),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class WeightChartPainter extends CustomPainter {
  const WeightChartPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE3E0D6)
      ..strokeWidth = 1;
    for (final y in [20.0, size.height * .42, size.height * .72]) {
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    const labels = ['Mg 1', 'Mg 2', 'Mg 3', 'Mg 4'];
    for (var index = 0; index < labels.length; index++) {
      final isLast = index == labels.length - 1;
      textPainter.text = TextSpan(
        text: labels[index],
        style: TextStyle(
          color: isLast ? const Color(0xFF075747) : const Color(0xFF3C4740),
          fontSize: 13,
          fontWeight: isLast ? FontWeight.w900 : FontWeight.w700,
        ),
      );
      textPainter.layout();
      final x = size.width * (.15 + index * .25);
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height - 24),
      );
    }

    textPainter.text = const TextSpan(
      text: '64.7',
      style: TextStyle(
        color: Color(0xFF075747),
        fontSize: 13,
        fontWeight: FontWeight.w900,
      ),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width * .79, size.height * .55));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

BoxDecoration _softCardDecoration({double radius = 28}) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: const Color(0xFFFFF1D6)),
    boxShadow: const [
      BoxShadow(
        color: Color(0x147A6550),
        blurRadius: 28,
        offset: Offset(0, 16),
      ),
    ],
  );
}

Path _smoothPath(List<Offset> points) {
  final path = Path()..moveTo(points.first.dx, points.first.dy);

  for (var index = 0; index < points.length - 1; index++) {
    final current = points[index];
    final next = points[index + 1];
    final midX = (current.dx + next.dx) / 2;
    path.cubicTo(midX, current.dy, midX, next.dy, next.dx, next.dy);
  }

  return path;
}

void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
  const dashWidth = 6.0;
  const dashSpace = 7.0;
  final distance = (end - start).distance;
  final direction = (end - start) / distance;
  var progress = 0.0;

  while (progress < distance) {
    final dashStart = start + direction * progress;
    final dashEnd =
        start + direction * math.min(progress + dashWidth, distance);
    canvas.drawLine(dashStart, dashEnd, paint);
    progress += dashWidth + dashSpace;
  }
}

void _drawDashedPath(Canvas canvas, Path path, Paint paint) {
  for (final metric in path.computeMetrics()) {
    var distance = 0.0;
    while (distance < metric.length) {
      final nextDistance = math.min(distance + 9, metric.length);
      canvas.drawPath(metric.extractPath(distance, nextDistance), paint);
      distance += 18;
    }
  }
}

String _firstName(String? fullName) {
  final cleaned = (fullName ?? '').trim();
  if (cleaned.isEmpty) {
    return 'Ibu';
  }
  return cleaned.split(RegExp(r'\s+')).first;
}
