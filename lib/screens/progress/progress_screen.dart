import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/screens/progress/legacy_progress_screen.dart';
import 'package:ogrenme_ui_clone/screens/progress/living_study_room_progress_screen.dart';

// Temporary reversible switch while the Living Study Room replaces the
// chart-led Progress experience.
const bool kUseLivingStudyRoomProgressV1 = true;

class ProgressScreen extends StatelessWidget {
  final AnalyticsController? controller;

  const ProgressScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    if (kUseLivingStudyRoomProgressV1) {
      return LivingStudyRoomProgressScreen(controller: controller);
    }
    return LegacyProgressScreen(controller: controller);
  }
}
