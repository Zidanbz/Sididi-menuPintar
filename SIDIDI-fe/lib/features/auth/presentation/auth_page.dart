import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/sididi_logo.dart';
import 'auth_controller.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController(text: 's@gmail.com');
  final _passwordController = TextEditingController(text: 'zxczxc');
  bool _isRegisterMode = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5FBF7),
      body: _AuthBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
            children: [
              const _BrandHeader(),
              const SizedBox(height: 22),
              _AuthFormCard(
                formKey: _formKey,
                isRegisterMode: _isRegisterMode,
                obscurePassword: _obscurePassword,
                auth: auth,
                fullNameController: _fullNameController,
                phoneController: _phoneController,
                emailController: _emailController,
                passwordController: _passwordController,
                onTogglePassword: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                onModeChanged: (value) {
                  setState(() => _isRegisterMode = value);
                },
                onSubmit: _submit,
              ),
              const SizedBox(height: 18),
              const _PrivacyNote(),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final auth = context.read<AuthController>();

    if (_isRegisterMode) {
      await auth.register(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        phoneNumber: _phoneController.text.trim().isEmpty
            ? null
            : _phoneController.text.trim(),
      );
    } else {
      await auth.login(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    }
  }
}

class _AuthBackground extends StatelessWidget {
  const _AuthBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE5F6ED),
            Color(0xFFF8FCF9),
            Color(0xFFFFF7ED),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: CustomPaint(
        painter: const _AuthBackgroundPainter(),
        child: child,
      ),
    );
  }
}

class _AuthBackgroundPainter extends CustomPainter {
  const _AuthBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final topArea = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, 250)
      ..cubicTo(
        size.width * .78,
        292,
        size.width * .45,
        258,
        size.width * .22,
        292,
      )
      ..cubicTo(size.width * .12, 307, 45, 304, 0, 286)
      ..close();
    canvas.drawPath(
      topArea,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF004C40), Color(0xFF08725D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(0, 0, size.width, 310)),
    );

    final contourPaint = Paint()
      ..color = Colors.white.withValues(alpha: .08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    for (var offset = 0.0; offset < 90; offset += 22) {
      canvas.drawPath(
        Path()
          ..moveTo(size.width * .58 + offset, -20)
          ..cubicTo(
            size.width * .48 + offset,
            70,
            size.width * .76 + offset,
            120,
            size.width * .66 + offset,
            215,
          ),
        contourPaint,
      );
    }

    final lowerAccent = Path()
      ..moveTo(0, size.height * .78)
      ..cubicTo(
        size.width * .18,
        size.height * .72,
        size.width * .28,
        size.height * .88,
        size.width * .46,
        size.height * .82,
      )
      ..cubicTo(
        size.width * .68,
        size.height * .75,
        size.width * .78,
        size.height * .91,
        size.width,
        size.height * .84,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      lowerAccent,
      Paint()..color = const Color(0xFFFFE9C2).withValues(alpha: .28),
    );
    canvas.drawArc(
      Rect.fromLTWH(-95, size.height - 170, 230, 230),
      3.4,
      3.4,
      false,
      Paint()
        ..color = const Color(0xFFE85D4F).withValues(alpha: .08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 160,
                height: 70,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .96),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const SididiLogo(variant: SididiLogoVariant.full),
              ),
              const Spacer(),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite, color: Color(0xFFFFD469), size: 15),
                  SizedBox(width: 5),
                  Text(
                    'Untuk Ibu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Pendamping sehat\nsetiap hari',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              height: 1.12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Catat asupan dan pantau kesehatan dengan lebih mudah.',
            style: TextStyle(
              color: Color(0xDFFFFFFF),
              fontSize: 13,
              height: 1.35,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              _FeatureLabel(icon: Icons.restaurant_menu, label: 'Asupan'),
              _FeatureDivider(),
              _FeatureLabel(
                  icon: Icons.monitor_heart_outlined, label: 'Tekanan'),
              _FeatureDivider(),
              _FeatureLabel(icon: Icons.trending_up, label: 'Progres'),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureDivider extends StatelessWidget {
  const _FeatureDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 18,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: Colors.white.withValues(alpha: .24),
    );
  }
}

class _FeatureLabel extends StatelessWidget {
  const _FeatureLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: const Color(0xFFFFD469), size: 15),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _AuthFormCard extends StatelessWidget {
  const _AuthFormCard({
    required this.formKey,
    required this.isRegisterMode,
    required this.obscurePassword,
    required this.auth,
    required this.fullNameController,
    required this.phoneController,
    required this.emailController,
    required this.passwordController,
    required this.onTogglePassword,
    required this.onModeChanged,
    required this.onSubmit,
  });

  final GlobalKey<FormState> formKey;
  final bool isRegisterMode;
  final bool obscurePassword;
  final AuthController auth;
  final TextEditingController fullNameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final VoidCallback onTogglePassword;
  final ValueChanged<bool> onModeChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14005447),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isRegisterMode ? 'Buat akun SIDIDI' : 'Selamat datang',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Color(0xFF10231E),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isRegisterMode
                ? 'Isi data berikut untuk membuat akun.'
                : 'Masukkan email dan password Anda.',
            style: const TextStyle(
              color: Color(0xFF66726D),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Form(
            key: formKey,
            child: Column(
              children: [
                if (isRegisterMode) ...[
                  TextFormField(
                    controller: fullNameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nama lengkap',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().length < 2) {
                        return 'Nama lengkap wajib diisi';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Nomor telepon',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  key: const Key('auth-email-field'),
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline),
                  ),
                  validator: (value) {
                    if (!(value ?? '').contains('@')) {
                      return 'Email belum valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('auth-password-field'),
                  controller: passwordController,
                  obscureText: obscurePassword,
                  onFieldSubmitted: (_) {
                    if (!auth.isLoading) {
                      onSubmit();
                    }
                  },
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      key: const Key('toggle-password-visibility'),
                      tooltip: obscurePassword
                          ? 'Tampilkan password'
                          : 'Sembunyikan password',
                      onPressed: onTogglePassword,
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if ((value ?? '').length < 6) {
                      return 'Password minimal 6 karakter';
                    }
                    return null;
                  },
                ),
                if (!isRegisterMode)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      key: const Key('forgot-password-button'),
                      onPressed: () => _showForgotPassword(
                        context,
                        emailController.text.trim(),
                        auth,
                      ),
                      child: const Text('Lupa password?'),
                    ),
                  ),
              ],
            ),
          ),
          if (auth.errorMessage != null) ...[
            const SizedBox(height: 12),
            _ErrorMessage(message: auth.errorMessage!),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            key: const Key('auth-submit-button'),
            onPressed: auth.isLoading ? null : onSubmit,
            icon: auth.isLoading
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : Icon(isRegisterMode ? Icons.arrow_forward : Icons.login),
            label: Text(isRegisterMode ? 'Daftar Sekarang' : 'Masuk'),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isRegisterMode
                    ? 'Sudah memiliki akun?'
                    : 'Belum memiliki akun?',
                style: const TextStyle(
                  color: Color(0xFF66726D),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                key: const Key('toggle-auth-mode'),
                onPressed: auth.isLoading
                    ? null
                    : () => onModeChanged(!isRegisterMode),
                child: Text(isRegisterMode ? 'Masuk' : 'Daftar'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showForgotPassword(
    BuildContext context,
    String initialEmail,
    AuthController auth,
  ) async {
    final controller = TextEditingController(text: initialEmail);
    final messenger = ScaffoldMessenger.of(context);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        var isSending = false;
        String? localError;
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                18,
                18,
                MediaQuery.viewInsetsOf(context).bottom + 18,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Reset password',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tautan pemulihan akan dikirim ke email Anda.',
                    style: TextStyle(color: Color(0xFF66726D)),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('reset-email-field'),
                    controller: controller,
                    keyboardType: TextInputType.emailAddress,
                    enabled: !isSending,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  if (localError != null) ...[
                    const SizedBox(height: 10),
                    _ErrorMessage(message: localError!),
                  ],
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const Key('send-reset-link'),
                    onPressed: isSending
                        ? null
                        : () async {
                            final email = controller.text.trim();
                            if (!email.contains('@')) {
                              setModalState(() {
                                localError = 'Masukkan email yang valid';
                              });
                              return;
                            }

                            final navigator = Navigator.of(context);
                            setModalState(() {
                              isSending = true;
                              localError = null;
                            });

                            try {
                              await auth.sendPasswordResetEmail(email);
                              if (!navigator.mounted || !messenger.mounted) {
                                return;
                              }
                              navigator.pop();
                              messenger.showSnackBar(
                                SnackBar(
                                  content:
                                      Text('Tautan reset dikirim ke $email'),
                                ),
                              );
                            } catch (error) {
                              if (!navigator.mounted) return;
                              setModalState(() {
                                isSending = false;
                                localError = error.toString();
                              });
                            }
                          },
                    icon: isSending
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_outlined),
                    label: Text(
                      isSending ? 'Mengirim...' : 'Kirim tautan reset',
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    controller.dispose();
  }
}

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.lock_outline, size: 14, color: Color(0xFF66726D)),
        SizedBox(width: 5),
        Text(
          'Data kesehatan Anda tersimpan dengan aman',
          style: TextStyle(
            color: Color(0xFF66726D),
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
