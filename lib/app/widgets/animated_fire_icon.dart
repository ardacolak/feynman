import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AnimatedFireIcon extends StatelessWidget {
  static const String assetPath = 'assets/branding/Fire.json';

  final double size;
  final int? streakCount;
  final bool showCount;
  final Widget? fallback;

  const AnimatedFireIcon({
    super.key,
    required this.size,
    this.streakCount,
    this.showCount = false,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Lottie.asset(
            assetPath,
            width: size,
            height: size,
            fit: BoxFit.contain,
            repeat: true,
            animate: true,
            errorBuilder: (context, error, stackTrace) => _buildFallback(),
          ),
          if (showCount && streakCount != null)
            IgnorePointer(
              child: SizedBox(
                width: size * 0.58,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '$streakCount',
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: size * 0.34,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: const [
                        Shadow(
                          color: Color(0x992D1300),
                          blurRadius: 12,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFallback() {
    return Center(
      child: SizedBox.square(
        dimension: size,
        child: FittedBox(
          fit: BoxFit.contain,
          child: fallback ??
              Icon(
                Icons.local_fire_department_rounded,
                size: size,
                color: const Color(0xFFFF9F0A),
              ),
        ),
      ),
    );
  }
}
