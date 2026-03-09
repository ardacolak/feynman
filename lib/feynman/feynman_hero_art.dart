import 'package:flutter/material.dart';

class FeynmanRaccoonHeroBadge extends StatelessWidget {
  const FeynmanRaccoonHeroBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 172,
      height: 172,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFAA89F8), Color(0xFF8C6CEB)],
          radius: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8F73E8).withOpacity(0.4),
            blurRadius: 0,
            spreadRadius: 13,
          ),
          BoxShadow(
            color: const Color(0xFF8F73E8).withOpacity(0.24),
            blurRadius: 0,
            spreadRadius: 23,
          ),
        ],
      ),
      child: const Center(child: _CuteRaccoon()),
    );
  }
}

class _CuteRaccoon extends StatelessWidget {
  const _CuteRaccoon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      height: 128,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: 8, top: 10, child: _ear()),
          Positioned(right: 8, top: 10, child: _ear()),
          Positioned(
            left: 10,
            right: 10,
            top: 22,
            child: Container(
              height: 84,
              decoration: BoxDecoration(
                color: const Color(0xFFBFAFA2),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(color: const Color(0xFF5B4C44), width: 3),
              ),
            ),
          ),
          Positioned(
            left: 21,
            right: 21,
            top: 47,
            child: Container(
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFF5D4F47),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(left: 38, top: 55, child: _eye()),
          Positioned(right: 38, top: 55, child: _eye()),
          const Positioned(
            left: 54,
            top: 69,
            child: Icon(
              Icons.favorite_rounded,
              color: Color(0xFFF28E69),
              size: 20,
            ),
          ),
          Positioned(left: 20, top: 72, child: _cheek()),
          Positioned(right: 20, top: 72, child: _cheek()),
        ],
      ),
    );
  }

  Widget _ear() {
    return Container(
      width: 26,
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFFBBAA9C),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF5B4C44), width: 2.6),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          width: 12,
          height: 11,
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF2B296),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );
  }

  Widget _eye() {
    return Container(
      width: 15,
      height: 15,
      decoration: const BoxDecoration(
        color: Color(0xFF2B2623),
        shape: BoxShape.circle,
      ),
      child: const Align(
        alignment: Alignment(-0.15, -0.2),
        child: SizedBox(
          width: 5.8,
          height: 5.8,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFFEF7EC),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cheek() {
    return Container(
      width: 11,
      height: 8,
      decoration: BoxDecoration(
        color: const Color(0xFFF3A286),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
