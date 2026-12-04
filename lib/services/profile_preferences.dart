import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfilePreferences {
  static final theme = ValueNotifier<ThemeMode>(ThemeMode.light);
  static const avatars = [Icons.person, Icons.face, Icons.pets, Icons.star, Icons.favorite];
  static DocumentReference<Map<String, dynamic>> get _ref {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Not signed in');
    return FirebaseFirestore.instance.collection('users').doc(user.uid);
  }
  static Future<Map<String, dynamic>> load() async => (await _ref.get()).data() ?? {};
  static ThemeMode parseTheme(dynamic value) => ThemeMode.values.firstWhere(
    (mode) => mode.name == value, orElse: () => ThemeMode.light);
  static int parseAvatar(dynamic value) => value is int && value >= 0 && value < avatars.length ? value : -1;
  static void initialize() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      theme.value = ThemeMode.light;
      if (user == null) return;
      try {
        final data = await load();
        if (FirebaseAuth.instance.currentUser?.uid == user.uid) theme.value = parseTheme(data['themeMode']);
      } catch (e) { debugPrint('Unable to load theme: $e'); }
    });
  }
  static Future<void> save(String name, int avatar, ThemeMode mode) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    await _ref.set({'username': name, 'avatarIndex': avatar, 'themeMode': mode.name}, SetOptions(merge: true));
    if (FirebaseAuth.instance.currentUser?.uid == uid) theme.value = mode;
  }
}
