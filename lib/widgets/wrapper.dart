import 'package:expenz/screens/main_screen.dart';
import 'package:expenz/screens/onboarding_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Wrapper extends StatefulWidget {
  const Wrapper({super.key});

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  late final Stream<User?> _authStateStream;

  @override
  void initState() {
    super.initState();

    _authStateStream = FirebaseAuth.instance.authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStateStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint(
            'Authentication stream error: ${snapshot.error}',
          );

          return const Scaffold(
            body: Center(
              child: Text(
                'Something went wrong. Please try again.',
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final User? user = snapshot.data;

        if (user != null) {
          return MainScreen(
            key: ValueKey(user.uid),
          );
        }

        return const OnBoardingScreen();
      },
    );
  }
}
