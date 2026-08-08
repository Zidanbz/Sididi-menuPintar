import 'package:flutter/material.dart';

class SididiLogo extends StatelessWidget {
  const SididiLogo({
    this.variant = SididiLogoVariant.icon,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    super.key,
  });

  final SididiLogoVariant variant;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      variant == SididiLogoVariant.full
          ? 'assets/logo/logo2.png'
          : 'assets/logo/logo1.png',
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
    );
  }
}

enum SididiLogoVariant { icon, full }
