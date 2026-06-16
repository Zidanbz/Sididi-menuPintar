import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/sididi_logo.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    )..forward();
    _logoScale = Tween<double>(begin: .76, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, .68, curve: Curves.easeOutBack),
      ),
    );
    _contentFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(.25, 1, curve: Curves.easeOutCubic),
    );
    _contentSlide = Tween<Offset>(
      begin: const Offset(0, .18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(.25, 1, curve: Curves.easeOutCubic),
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
      backgroundColor: const Color(0xFFF2FAF6),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _SplashBackground())),
          SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _logoScale,
                      child: Container(
                        width: 180,
                        height: 180,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(38),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x24005447),
                              blurRadius: 32,
                              offset: Offset(0, 16),
                            ),
                          ],
                        ),
                        child: const SididiLogo(),
                      ),
                    ),
                    const SizedBox(height: 28),
                    FadeTransition(
                      opacity: _contentFade,
                      child: SlideTransition(
                        position: _contentSlide,
                        child: const Column(
                          children: [
                            Text(
                              'SIDIDI',
                              style: TextStyle(
                                color: Color(0xFF006B58),
                                fontSize: 34,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 9),
                            Text(
                              AppConstants.appFullName,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF314D44),
                                fontSize: 16,
                                height: 1.4,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Pendamping diet dan pemantauan hipertensi',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFF70817B),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashBackground extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final upper = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * .25)
      ..cubicTo(
        size.width * .68,
        size.height * .34,
        size.width * .32,
        size.height * .18,
        0,
        size.height * .29,
      )
      ..close();
    canvas.drawPath(upper, Paint()..color = const Color(0xFFD9F4E5));

    final lower = Path()
      ..moveTo(0, size.height * .78)
      ..cubicTo(
        size.width * .3,
        size.height * .7,
        size.width * .62,
        size.height * .88,
        size.width,
        size.height * .76,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(lower, Paint()..color = const Color(0xFFFFF0D4));

    canvas.drawCircle(
      Offset(size.width * .88, size.height * .15),
      54,
      Paint()..color = const Color(0xFFFFD65A).withValues(alpha: .24),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
