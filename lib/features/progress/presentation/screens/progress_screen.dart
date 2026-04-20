import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/journey_progress_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/legacy_progress_screen.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/living_study_room_progress_screen.dart';

// V2: Duolingo-style day journey path — active by default.
const bool kUseJourneyProgressV2 = true;

// V1: Living Study Room gamification screen — kept for reference, currently off.
const bool kUseLivingStudyRoomProgressV1 = false;

class ProgressScreen extends StatelessWidget {
  final AnalyticsController? controller;

  const ProgressScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    if (kUseJourneyProgressV2) {
      return JourneyProgressScreen(controller: controller);
    }
    if (kUseLivingStudyRoomProgressV1) {
      return LivingStudyRoomProgressScreen(controller: controller);
    }
    return LegacyProgressScreen(controller: controller);
  }
}
