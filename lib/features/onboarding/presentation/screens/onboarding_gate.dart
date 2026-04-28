import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/features/home/presentation/screens/home_screen.dart';

class OnboardingGate extends StatefulWidget {
  const OnboardingGate({super.key});

  @override
  State<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends State<OnboardingGate> {
  @override
  Widget build(BuildContext context) {
    return const HomeScreen();
  }
}
