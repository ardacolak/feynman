import 'package:flutter/material.dart';

class MindMapControls extends StatelessWidget {
  const MindMapControls({
    super.key,
    required this.onFitToScreen,
    required this.onZoomIn,
    required this.onZoomOut,
  });

  final VoidCallback onFitToScreen;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ControlButton(
                key: const Key('mindMapFitToScreenButton'),
                icon: Icons.fit_screen_rounded,
                onTap: onFitToScreen,
              ),
              const SizedBox(width: 10),
              _ControlButton(
                key: const Key('mindMapZoomInButton'),
                icon: Icons.zoom_in_rounded,
                onTap: onZoomIn,
              ),
              const SizedBox(width: 10),
              _ControlButton(
                key: const Key('mindMapZoomOutButton'),
                icon: Icons.zoom_out_rounded,
                onTap: onZoomOut,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2F3138),
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Ink(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2A000000),
                blurRadius: 20,
                offset: Offset(0, 10),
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
