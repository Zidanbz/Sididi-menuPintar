import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/sididi_logo.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({
    required this.onEnter,
    this.isPreparing = false,
    super.key,
  });

  final VoidCallback onEnter;
  final bool isPreparing;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _brandScale;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..forward();
    _brandScale = Tween<double>(begin: .86, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, .65, curve: Curves.easeOutBack),
      ),
    );
    _contentFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(.18, 1, curve: Curves.easeOutCubic),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, .08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(.18, 1, curve: Curves.easeOutCubic),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3FAF6),
      body: Stack(
        children: [
          const Positioned.fill(child: _SplashBackground()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight - 42,
                    ),
                    child: Column(
                      children: [
                        FadeTransition(
                          opacity: _contentFade,
                          child: const _InstitutionLogos(),
                        ),
                        const SizedBox(height: 28),
                        ScaleTransition(
                          scale: _brandScale,
                          child: const _BrandIdentity(),
                        ),
                        const SizedBox(height: 22),
                        FadeTransition(
                          opacity: _contentFade,
                          child: SlideTransition(
                            position: _contentSlide,
                            child: const Column(
                              children: [
                                _AppDescription(),
                                SizedBox(height: 22),
                                _DeveloperCard(),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        FadeTransition(
                          opacity: _contentFade,
                          child: _EnterButton(
                            onPressed: widget.onEnter,
                            isPreparing: widget.isPreparing,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Catat pola makan, pantau kesehatan, hidup lebih sehat.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF71807A),
                            fontSize: 11,
                            height: 1.35,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _InstitutionLogos extends StatelessWidget {
  const _InstitutionLogos();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Logo Universitas Muslim Indonesia, Tut Wuri Handayani, Diktisaintek Berdampak, dan BiMA',
      image: true,
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 390),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .92),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFDCECE4)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10005447),
              blurRadius: 22,
              offset: Offset(0, 9),
            ),
          ],
        ),
        child: Image.asset(
          'assets/logo/LOGO-LOGO.png',
          height: 62,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}

class _BrandIdentity extends StatelessWidget {
  const _BrandIdentity();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 126,
          height: 126,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(color: const Color(0xFFE1EFE8)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x24005447),
                blurRadius: 30,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: const SididiLogo(),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFE2F3EA),
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: const Color(0xFFBBDACA)),
          ),
          child: const Text(
            'MENU PINTAR HIPERTENSI',
            style: TextStyle(
              color: Color(0xFF006B58),
              fontSize: 10,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          AppConstants.appName,
          style: TextStyle(
            color: Color(0xFF005447),
            fontSize: 40,
            height: 1,
            letterSpacing: 1.4,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          AppConstants.appFullName,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFF294B42),
            fontSize: 14,
            height: 1.35,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _AppDescription extends StatelessWidget {
  const _AppDescription();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 12),
      child: Text(
        '“Pendamping diet sehat dan pemantauan hipertensi untuk kualitas hidup yang lebih baik.”',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Color(0xFF566B64),
          fontSize: 13,
          height: 1.55,
          fontStyle: FontStyle.italic,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  const _DeveloperCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 360),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 17),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5EEE9)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12005447),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: const Column(
        children: [
          Text(
            'DIKEMBANGKAN OLEH',
            style: TextStyle(
              color: Color(0xFF77847F),
              fontSize: 10,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 7),
          Text(
            'TIM PENELITI SIDIDI',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF006B58),
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Universitas Muslim Indonesia',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF56645F),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _EnterButton extends StatelessWidget {
  const _EnterButton({
    required this.onPressed,
    required this.isPreparing,
  });

  final VoidCallback onPressed;
  final bool isPreparing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 360),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x35005447),
            blurRadius: 22,
            offset: Offset(0, 11),
          ),
        ],
      ),
      child: FilledButton.icon(
        key: const Key('enter-sididi-button'),
        onPressed: isPreparing ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(58),
          backgroundColor: const Color(0xFF006B58),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
        ),
        iconAlignment: IconAlignment.end,
        icon: isPreparing
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.2,
                ),
              )
            : const Icon(Icons.arrow_forward_rounded, size: 20),
        label: Text(
          isPreparing ? 'Menyiapkan Aplikasi...' : 'Masuk Aplikasi',
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
        ),
      ),
    );
  }
}

class _SplashBackground extends StatelessWidget {
  const _SplashBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE0F3E8),
            Color(0xFFF7FBF8),
            Color(0xFFFFF5DE),
          ],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          stops: [0, .55, 1],
        ),
      ),
      child: CustomPaint(painter: _SplashDecorationPainter()),
    );
  }
}

class _SplashDecorationPainter extends CustomPainter {
  const _SplashDecorationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * .92, size.height * .12),
      78,
      Paint()..color = const Color(0xFFF4B740).withValues(alpha: .11),
    );
    canvas.drawCircle(
      Offset(size.width * .06, size.height * .58),
      54,
      Paint()..color = const Color(0xFFE85D4F).withValues(alpha: .055),
    );

    final wave = Path()
      ..moveTo(0, size.height * .88)
      ..cubicTo(
        size.width * .28,
        size.height * .82,
        size.width * .64,
        size.height * .98,
        size.width,
        size.height * .87,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      wave,
      Paint()..color = const Color(0xFFBFE4D2).withValues(alpha: .28),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
