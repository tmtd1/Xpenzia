import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

class UserService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  static bool _googleInitialized = false;

  // Initialize Google Sign-In
  static Future<void> initializeGoogleSignIn() async {
    if (_googleInitialized) return;

    await _googleSignIn.initialize();

    _googleInitialized = true;
  }

  // Register using email and password
  static Future<bool> storeUserDetails(
    String username,
    String email,
    String password,
    String confirmPassword,
    BuildContext context,
  ) async {
    if (password != confirmPassword) {
      _showMessage(context, "Passwords do not match");
      return false;
    }

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final user = credential.user;

      if (user == null) {
        throw Exception("Unable to create user account");
      }

      await user.updateDisplayName(username.trim());

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'username': username.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!context.mounted) return false;

      _showMessage(context, "Account created successfully");

      return true;
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return false;

      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;
        case 'weak-password':
          message = 'Your password is too weak.';
          break;
        case 'operation-not-allowed':
          message = 'Email/password authentication is not enabled.';
          break;
        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Registration failed.';
      }

      _showMessage(context, message);

      return false;
    } catch (e) {
      if (!context.mounted) return false;

      _showMessage(context, 'Something went wrong: $e');

      return false;
    }
  }

// Sign in using email and password
  static Future<bool> signInWithEmail(
    String email,
    String password,
    BuildContext context,
  ) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user == null) {
        throw Exception('Unable to sign in.');
      }

      if (!context.mounted) return false;

      _showMessage(context, 'Login successful!');

      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Email login error: ${e.code}');

      if (!context.mounted) return false;

      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
        case 'invalid-login-credentials':
          message = 'Incorrect email or password.';
          break;

        case 'user-disabled':
          message = 'This account has been disabled.';
          break;

        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;

        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;

        case 'operation-not-allowed':
          message = 'Email login is not enabled.';
          break;

        default:
          message = 'Unable to log in. Please try again.';
      }

      _showMessage(context, message);

      return false;
    } catch (e, stackTrace) {
      debugPrint('Login error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!context.mounted) return false;

      _showMessage(
        context,
        'Something went wrong. Please try again.',
      );

      return false;
    }
  }

// Send password reset email
  static Future<bool> resetPassword(
    String email,
    BuildContext context,
  ) async {
    final String trimmedEmail = email.trim();

    if (trimmedEmail.isEmpty) {
      if (context.mounted) {
        _showMessage(
          context,
          'Please enter your email address.',
        );
      }

      return false;
    }

    const String successMessage = 'If an account exists for this email, '
        'a password reset link will be sent.';

    try {
      await _auth.sendPasswordResetEmail(
        email: trimmedEmail,
      );

      if (!context.mounted) return false;

      _showMessage(context, successMessage);

      return true;
    } on FirebaseAuthException catch (e) {
      debugPrint('Password reset error: ${e.code}');

      if (!context.mounted) return false;

      String message;

      switch (e.code) {
        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'user-not-found':
          _showMessage(context, successMessage);
          return true;

        case 'too-many-requests':
          message = 'Too many requests. Please try again later.';
          break;

        case 'network-request-failed':
          message = 'Please check your internet connection.';
          break;

        default:
          message = 'Unable to reset password. Please try again.';
      }

      _showMessage(context, message);

      return false;
    } catch (e, stackTrace) {
      debugPrint('Password reset error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!context.mounted) return false;

      _showMessage(
        context,
        'Something went wrong. Please try again.',
      );

      return false;
    }
  }

  // Sign in using Google
  static Future<bool> signInWithGoogle(
    BuildContext context,
  ) async {
    try {
      await initializeGoogleSignIn();

      // Open Google account selection
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // Get Google authentication token
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception('Google ID token is missing.');
      }

      // Authenticate with Firebase
      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      final User? user = userCredential.user;

      if (user == null) {
        throw Exception('Google sign-in failed.');
      }

      // Get existing Firestore profile
      final userRef = _firestore.collection('users').doc(user.uid);

      final existingDocument = await userRef.get();

      final existingData = existingDocument.data();

      // Preserve existing profile information
      final String username =
          existingData?['username']?.toString().isNotEmpty == true
              ? existingData!['username'].toString()
              : user.displayName ?? '';

      final Map<String, dynamic> profileData = {
        'uid': user.uid,
        'username': username,
        'email': user.email ?? '',
        'photoURL': user.photoURL ?? '',
        'lastLoginAt': FieldValue.serverTimestamp(),
      };

      // Only create createdAt for a new profile
      if (!existingDocument.exists) {
        profileData['createdAt'] = FieldValue.serverTimestamp();
      }

      await userRef.set(
        profileData,
        SetOptions(merge: true),
      );

      if (!context.mounted) return false;

      _showMessage(context, 'Google sign-in successful!');

      return true;
    } on GoogleSignInException catch (e) {
      if (!context.mounted) return false;

      // User cancelled account selection
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return false;
      }

      _showMessage(
        context,
        'Google sign-in failed: ${e.description ?? e.code}',
      );

      return false;
    } on FirebaseAuthException catch (e) {
      if (!context.mounted) return false;

      _showMessage(
        context,
        e.message ?? 'Google authentication failed.',
      );

      return false;
    } catch (e) {
      if (!context.mounted) return false;

      _showMessage(
        context,
        'Something went wrong: $e',
      );

      return false;
    }
  }

  // Get current user's Firestore profile
  static Future<Map<String, String>> getUserDetails() async {
    final User? user = _auth.currentUser;

    if (user == null) {
      return {
        'username': '',
        'email': '',
      };
    }

    final document = await _firestore.collection('users').doc(user.uid).get();

    final data = document.data();

    return {
      'username': data?['username']?.toString() ?? user.displayName ?? '',
      'email': data?['email']?.toString() ?? user.email ?? '',
    };
  }

  // Check current authentication status
  static Future<bool> checkUsername() async {
    return _auth.currentUser != null;
  }

// Sign out without deleting Firestore data
  static Future<void> clearUserDetails() async {
    // Sign out from Firebase Authentication
    await _auth.signOut();

    // Sign out from Google if initialized
    if (_googleInitialized) {
      try {
        await _googleSignIn.signOut();
      } catch (e) {
        debugPrint('Google sign-out warning: $e');
      }
    }
  }

  // Display SnackBar messages
  static void _showMessage(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}
