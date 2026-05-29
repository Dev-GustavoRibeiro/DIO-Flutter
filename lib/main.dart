import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app/app_widget.dart';
import 'core/env/env_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize DotEnv Config
  try {
    await EnvConfig.init();
  } catch (e) {
    debugPrint('DotEnv load failed: $e. Using fallbacks.');
  }

  // Resilient Firebase Initialization
  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBEjXEvoKPs4xv81FM0oje5UfwxD6A72QA",
        authDomain: "dio-flutter-labs-guto.firebaseapp.com",
        projectId: "dio-flutter-labs-guto",
        storageBucket: "dio-flutter-labs-guto.firebasestorage.app",
        messagingSenderId: "153630239457",
        appId: "1:153630239457:web:06bf375001e4205e4465a0",
      ),
    );
    debugPrint('Firebase initialized successfully.');
  } catch (e) {
    debugPrint('Firebase initialization skipped or failed: $e. Chat features will require setup.');
  }

  runApp(const AppWidget());
}
