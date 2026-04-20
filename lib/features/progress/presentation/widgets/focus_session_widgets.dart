import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/localization/l10n.dart';
import 'package:ogrenme_ui_clone/features/progress/application/focus_session_controller.dart';

Future<void> showFocusSessionSheet(
  BuildContext context, {
  required int initialMinutes,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => FocusSessionSheet(initialMinutes: initialMinutes),
  );
}

class FocusSessionHost extends StatefulWidget {
  const FocusSessionHost({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<FocusSessionHost> createState() => _FocusSessionHostState();
}

class _FocusSessionHostState extends State<FocusSessionHost> {
  final FocusSessionController _controller = FocusSessionController.instance;

  @override
  void initState() {
    super.initState();
    unawaited(_controller.ensureInitialized());
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final mq = MediaQuery.of(context);
        return Stack(
          children: [
            widget.child,
            if (_controller.hasSession)
              Positioned(
                key: const Key('globalFocusSessionOverlay'),
                top: mq.padding.top + 10,
                right: 14,
                child: _FocusSessionOverlay(controller: _controller),
              ),
          ],
        );
      },
    );
  }
}

class _FocusSessionOverlay extends StatelessWidget {
  const _FocusSessionOverlay({required this.controller});

  final FocusSessionController controller;

  @override
  Widget build(BuildContext context) {
    final overlayColor = controller.isRunning
        ? const Color(0xFF1E2332)
        : const Color(0xFF4A5166);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showFocusSessionSheet(context, initialMinutes: 1),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: overlayColor,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x26000000),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                controller.isRunning
                    ? Icons.timer_outlined
                    : Icons.pause_circle_outline_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                controller.timerLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FocusSessionSheet extends StatefulWidget {
  const FocusSessionSheet({
    super.key,
    required this.initialMinutes,
  });

  final int initialMinutes;

  @override
  State<FocusSessionSheet> createState() => _FocusSessionSheetState();
}

class _FocusSessionSheetState extends State<FocusSessionSheet> {
  final FocusSessionController _controller = FocusSessionController.instance;
  bool _ready = false;
  bool _sawSession = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_handleControllerChanged);
    unawaited(_initialize());
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  Future<void> _initialize() async {
    await _controller.ensureInitialized();
    if (!mounted) return;
    setState(() {
      _ready = true;
      _sawSession = _controller.hasSession;
    });
  }

  void _handleControllerChanged() {
    if (_controller.hasSession) {
      _sawSession = true;
    }

    if (_ready && _sawSession && !_controller.hasSession && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      });
    }
  }

  Future<void> _toggleRunning() async {
    if (_controller.isSaving) return;
    if (_controller.hasSession) {
      if (_controller.isRunning) {
        await _controller.pauseSession();
      } else {
        await _controller.resumeSession();
      }
      return;
    }

    final durationMinutes =
        widget.initialMinutes <= 0 ? 1 : widget.initialMinutes;
    await _controller.startNewSession(durationMinutes: durationMinutes);
    _sawSession = true;
  }

  Future<void> _stopAndSave() async {
    await _controller.stopAndSave();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final initialLabel = formatFocusSessionDuration(
        (widget.initialMinutes <= 0 ? 1 : widget.initialMinutes) * 60);

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(18, 10, 18, bottomPadding + 16),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final timerLabel =
                _controller.hasSession ? _controller.timerLabel : initialLabel;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4D8DF),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  context.l10n.focusSession,
                  style: const TextStyle(
                      fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                if (!_ready)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(),
                  )
                else ...[
                  Text(
                    timerLabel,
                    key: const Key('focusTimerLabel'),
                    style: const TextStyle(
                      fontSize: 46,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1E2332),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          key: const Key('focusTimerToggleButton'),
                          onPressed: _toggleRunning,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2E3550),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            _controller.isRunning
                                ? context.l10n.pause
                                : context.l10n.start,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          key: const Key('focusTimerStopButton'),
                          onPressed: _controller.completedSeconds > 0 &&
                                  !_controller.isSaving
                              ? _stopAndSave
                              : null,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF2D3347),
                            side: const BorderSide(color: Color(0xFFD8DCE8)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: _controller.isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(context.l10n.stopAndSave),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
