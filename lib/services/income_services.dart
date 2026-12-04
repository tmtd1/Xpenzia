import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:expenz/models/income_model.dart';
import 'package:flutter/material.dart';

class IncomeServices {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get the current user's UID
  String get _userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated.');
    }

    return user.uid;
  }

  // Reference to the current user's incomes collection
  CollectionReference<Map<String, dynamic>> get _incomesCollection {
    return _firestore.collection('users').doc(_userId).collection('incomes');
  }

  // Generate a unique Firestore document ID
  String generateIncomeId() {
    return _incomesCollection.doc().id;
  }

  // Save income to Firestore
  Future<bool> saveIncome(
    Income income,
    BuildContext context,
  ) async {
    try {
      await _incomesCollection.doc(income.id).set(income.toFirestore());

      if (context.mounted) {
        _showMessage(
          context,
          'Income added successfully',
        );
      }

      return true;
    } catch (e) {
      debugPrint('Error saving income: $e');

      if (context.mounted) {
        _showMessage(
          context,
          'Unable to add income. Please try again.',
        );
      }

      return false;
    }
  }

  // Load all incomes from Firestore
  Future<List<Income>> loadIncomes() async {
    final snapshot =
        await _incomesCollection.orderBy('time', descending: true).get();

    return snapshot.docs
        .map((document) => Income.fromFirestore(document))
        .toList();
  }

  // Listen to real-time income updates
  Stream<List<Income>> streamIncomes() {
    return _incomesCollection.orderBy('time', descending: true).snapshots().map(
          (snapshot) => snapshot.docs
              .map(
                (document) => Income.fromFirestore(document),
              )
              .toList(),
        );
  }

  // Delete a specific income
  Future<bool> deleteIncome(
    String id,
    BuildContext context,
  ) async {
    try {
      await _incomesCollection.doc(id).delete();

      if (context.mounted) {
        _showMessage(
          context,
          'Income deleted successfully',
        );
      }

      return true;
    } catch (e) {
      debugPrint('Error deleting income: $e');

      if (context.mounted) {
        _showMessage(
          context,
          'Unable to delete income. Please try again.',
        );
      }

      return false;
    }
  }

  // Delete all incomes belonging to the current user
  // Never call this method during logout
  Future<bool> deleteAllIncomes(
    BuildContext context,
  ) async {
    try {
      final collection = _incomesCollection;

      while (true) {
        final snapshot = await collection.limit(400).get();

        if (snapshot.docs.isEmpty) {
          break;
        }

        final batch = _firestore.batch();

        for (final document in snapshot.docs) {
          batch.delete(document.reference);
        }

        await batch.commit();
      }

      if (context.mounted) {
        _showMessage(
          context,
          'All incomes deleted successfully',
        );
      }

      return true;
    } catch (e) {
      debugPrint('Error deleting all incomes: $e');

      if (context.mounted) {
        _showMessage(
          context,
          'Unable to delete all incomes.',
        );
      }

      return false;
    }
  }

  // Display SnackBar messages
  void _showMessage(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
