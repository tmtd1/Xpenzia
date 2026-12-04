import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create user in Firebase Auth and store username & email in Firestore
  static Future<bool> storeUserDetails(String username, String email,
      String password, String confirmPassword, BuildContext context) async {
    // Check if the password and confirm password are the same
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password and Confirm Password do not match"),
        ),
      );
      return false;
    }

    try {
      // 1. Create account in Firebase Authentication
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = userCredential.user;

      if (user != null) {
        // Update display name in Firebase Auth
        await user.updateDisplayName(username.trim());

        // 2. Store user profile in Cloud Firestore under 'users/{uid}'
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'username': username.trim(),
          'email': email.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Account created successfully"),
            ),
          );
        }
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      String errorMessage = "Registration failed";
      if (e.code == 'weak-password') {
        errorMessage = "The password provided is too weak (min 6 characters).";
      } else if (e.code == 'email-already-in-use') {
        errorMessage = "An account already exists for that email.";
      } else if (e.code == 'invalid-email') {
        errorMessage = "The email address is not valid.";
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
      return false;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
      return false;
    }
  }

  // Sign in existing user with Email and Password
  static Future<bool> loginUser(
      String email, String password, BuildContext context) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      String errorMessage = "Login failed";
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        errorMessage = "Invalid email or password.";
      } else if (e.code == 'wrong-password') {
        errorMessage = "Wrong password provided.";
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
      return false;
    }
  }

  // Get the username and email from Cloud Firestore (with Auth fallback)
  static Future> getUserDetails() async {
    User? user = _auth.currentUser;
    if (user == null) {
      return {'username': '', 'email': ''};
    }

    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(user.uid).get();

      if (doc.exists && doc.data() != null) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return {
          'username': data['username'] ?? user.displayName ?? 'User',
          'email': data['email'] ?? user.email ?? '',
        };
      }
    } catch (e) {
      debugPrint("Error fetching user details: $e");
    }

    return {
      'username': user.displayName ?? 'User',
      'email': user.email ?? '',
    };
  }

  // Check if a user is currently logged in
  static Future<bool> checkUsername() async {
    return _auth.currentUser != null;
  }

  // Sign out the current user from Firebase
  static Future<void> clearUserDetails() async {
    await _auth.signOut();
  }
}
