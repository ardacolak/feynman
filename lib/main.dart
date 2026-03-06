import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:ogrenme_ui_clone/app/app.dart';
import 'package:ogrenme_ui_clone/auth/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
    FirebaseBootstrap.initialized = true;
  } catch (_) {
    FirebaseBootstrap.initialized = false;
  }
  runApp(const CloneApp());
}
