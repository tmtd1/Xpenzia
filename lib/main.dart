import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:expenz/widgets/wrapper.dart'; // Replace 'expenz' with your actual package name if different

void main() async {
  // Ensure that Flutter widget binding is initialized before calling native platform channels
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with platform-specific configuration options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Launch the root application widget
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Xpenzia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Inter', // Default application font family
      ),
      // Wrapper widget checks authentication state and routes to the appropriate screen
      home: const Wrapper(),
    );
  }
}
