import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/sididi_logo.dart';
import '../../auth/domain/baseline_payload.dart';
import '../../auth/presentation/auth_controller.dart';

class BaselinePage extends StatefulWidget {
  const BaselinePage({super.key});

  @override
  State<BaselinePage> createState() => _BaselinePageState();
}

class _BaselinePageState extends State<BaselinePage> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController(text: '45');
  final _heightController = TextEditingController(text: '155');
  final _weightController = TextEditingController(text: '62');
  final _systolicController = TextEditingController(text: '130');
  final _diastolicController = TextEditingController(text: '85');

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _systolicController.dispose();
    _diastolicController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
          children: [
            _BaselineHeader(
              name: auth.user?.fullName ?? 'Ibu',
              onLogout: auth.isLoading ? null : () => auth.signOut(),
            ),
            const SizedBox(height: 18),
            const _BaselineProgressCard(),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: _baselineCardDecoration(),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Profil awal responden',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF10231E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Angka ini menjadi titik awal pemantauan penelitian.',
                      style: TextStyle(
                        color: Color(0xFF66726D),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _NumberField(
                      controller: _ageController,
                      label: 'Umur',
                      suffix: 'tahun',
                      min: 35,
                      max: 60,
                      icon: Icons.cake_outlined,
                    ),
                    const SizedBox(height: 14),
                    _NumberField(
                      controller: _heightController,
                      label: 'Tinggi badan',
                      suffix: 'cm',
                      min: 120,
                      max: 200,
                      icon: Icons.height,
                    ),
                    const SizedBox(height: 14),
                    _NumberField(
                      controller: _weightController,
                      label: 'Berat badan awal',
                      suffix: 'kg',
                      min: 30,
                      max: 200,
                      icon: Icons.monitor_weight_outlined,
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Tekanan darah awal',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF005447),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _NumberField(
                            controller: _systolicController,
                            label: 'Sistolik',
                            suffix: 'mmHg',
                            min: 70,
                            max: 250,
                            icon: Icons.arrow_upward,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _NumberField(
                            controller: _diastolicController,
                            label: 'Diastolik',
                            suffix: 'mmHg',
                            min: 40,
                            max: 160,
                            icon: Icons.arrow_downward,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (auth.errorMessage != null) ...[
              const SizedBox(height: 14),
              _BaselineError(message: auth.errorMessage!),
            ],
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: auth.isLoading ? null : _submit,
              icon: auth.isLoading
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle),
              label: const Text('Simpan Data Awal'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final systolic = int.parse(_systolicController.text);
    final diastolic = int.parse(_diastolicController.text);

    if (systolic <= diastolic) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sistolik harus lebih besar dari diastolik'),
        ),
      );
      return;
    }

    await context.read<AuthController>().completeBaseline(
          BaselinePayload(
            age: int.parse(_ageController.text),
            heightCm: double.parse(_heightController.text),
            baselineWeightKg: double.parse(_weightController.text),
            baselineSystolic: systolic,
            baselineDiastolic: diastolic,
          ),
        );
  }
}

class _BaselineHeader extends StatelessWidget {
  const _BaselineHeader({
    required this.name,
    required this.onLogout,
  });

  final String name;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFD9C9),
            Color(0xFFFFF4E1),
            Color(0xFFD9F4E5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: SididiLogo(),
                ),
              ),
              const Spacer(),
              IconButton.filledTonal(
                tooltip: 'Keluar',
                onPressed: onLogout,
                icon: const Icon(Icons.logout),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Lengkapi data awal,\n$name',
            style: const TextStyle(
              color: Color(0xFF10231E),
              fontSize: 24,
              height: 1.12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Satu langkah lagi sebelum masuk ke dashboard kesehatan harian.',
            style: TextStyle(
              color: Color(0xFF56645D),
              fontSize: 14,
              height: 1.45,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BaselineProgressCard extends StatelessWidget {
  const _BaselineProgressCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _baselineCardDecoration(),
      child: const Row(
        children: [
          SizedBox(
            width: 78,
            height: 78,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: .72,
                  strokeWidth: 9,
                  backgroundColor: Color(0xFFFFE9C2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color(0xFF005447),
                  ),
                ),
                Text(
                  '72%',
                  style: TextStyle(
                    color: Color(0xFF005447),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Baseline penelitian',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF10231E),
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Lengkapi umur, tubuh, dan tekanan darah awal untuk membuka Beranda.',
                  style: TextStyle(
                    color: Color(0xFF66726D),
                    height: 1.35,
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

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.suffix,
    required this.min,
    required this.max,
    required this.icon,
  });

  final TextEditingController controller;
  final String label;
  final String suffix;
  final num min;
  final num max;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        prefixIcon: Icon(icon),
      ),
      validator: (value) {
        final number = num.tryParse(value ?? '');

        if (number == null) {
          return '$label wajib angka';
        }

        if (number < min || number > max) {
          return '$label harus $min-$max';
        }

        return null;
      },
    );
  }
}

class _BaselineError extends StatelessWidget {
  const _BaselineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1ED),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFFD6CC)),
      ),
      child: Text(
        message,
        style: const TextStyle(
          color: Color(0xFF9A3412),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

BoxDecoration _baselineCardDecoration() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(28),
    boxShadow: const [
      BoxShadow(
        color: Color(0x12000000),
        blurRadius: 28,
        offset: Offset(0, 16),
      ),
    ],
  );
}
