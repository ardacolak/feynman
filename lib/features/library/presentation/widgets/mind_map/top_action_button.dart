import 'package:flutter/material.dart';

class TopActionButton extends StatelessWidget {
  const TopActionButton({
    super.key,
    required this.onTap,
    this.icon = Icons.warning_amber_rounded,
    this.buttonKey,
  });

  final VoidCallback onTap;
  final IconData icon;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF373741),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        key: buttonKey,
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Ink(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 22,
                offset: Offset(0, 12),
                spreadRadius: -14,
              ),
            ],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 28,
          ),
        ),
      ),
    );
  }
}
