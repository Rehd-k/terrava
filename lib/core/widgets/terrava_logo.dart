import 'package:flutter/material.dart';

enum TerravaLogoVariant { black, white, colored }

class TerravaLogo extends StatelessWidget {
  const TerravaLogo({
    super.key,
    this.variant = TerravaLogoVariant.black,
    this.height = 22,
  });

  final TerravaLogoVariant variant;
  final double height;

  String get _assetPath => switch (variant) {
    TerravaLogoVariant.black => 'assets/logo_black.png',
    TerravaLogoVariant.white => 'assets/logo_white.png',
    TerravaLogoVariant.colored => 'assets/logo_colored.png',
  };

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _assetPath,
      height: height,
      fit: BoxFit.contain,
      semanticLabel: 'Terra',
    );
  }
}
