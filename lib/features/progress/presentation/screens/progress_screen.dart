import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/analytics/analytics_controller.dart';
import 'package:ogrenme_ui_clone/features/progress/presentation/screens/progress_screen_v3.dart';

class ProgressScreen extends StatelessWidget {
  final AnalyticsController? controller;

  const ProgressScreen({super.key, this.controller});

  @override
  Widget build(BuildContext context) {
    return ProgressScreenV3(controller: controller);
  }
}
