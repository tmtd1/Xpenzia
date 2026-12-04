import 'package:expenz/services/profile_preferences.dart';
import 'package:expenz/firebase_options.dart';
import 'package:expenz/widgets/wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  ProfilePreferences.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ProfilePreferences.theme,
      builder: (context, mode, child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: "Inter"),
      darkTheme: ThemeData.dark().copyWith(textTheme: ThemeData.dark().textTheme.apply(fontFamily: "Inter")),
      themeMode: mode,
      home: const Wrapper(),
      ),
    );
  }
}
