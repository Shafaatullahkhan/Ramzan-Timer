import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.isDaytime});

  final bool isDaytime;

  @override
  Widget build(BuildContext context) {
    final colors = isDaytime
        ? const [
            Color(0xFF5C6BC0),
            Color(0xFF8E6AD1),
            Color(0xFFEF8E5D),
            Color(0xFFE8B057),
          ]
        : const [
            Color(0xFF1B163A),
            Color(0xFF2A1E55),
            Color(0xFF3B1C57),
            Color(0xFF4F1F4F),
          ];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
    );
  }
}
