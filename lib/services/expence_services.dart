import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:expenz/models/expence_model.dart';
import 'package:flutter/material.dart';

class ExpenceService {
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

  // Reference to the current user's expenses collection
  CollectionReference<Map<String, dynamic>> get _expensesCollection {
    return _firestore.collection('users').doc(_userId).collection('expenses');
  }

  // Generate a unique Firestore document ID
  String generateExpenseId() {
    return _expensesCollection.doc().id;
  }

  // Save an expense to Firestore
  Future<bool> saveExpense(
    Expense expense,
    BuildContext context,
  ) async {
    try {
      await _expensesCollection.doc(expense.id).set(expense.toFirestore());

      if (context.mounted) {
        _showMessage(
          context,
          'Expense added successfully',
        );
      }

      return true;
    } catch (e) {
      debugPrint('Error saving expense: $e');

      if (context.mounted) {
        _showMessage(
          context,
          'Unable to add expense. Please try again.',
        );
      }

      return false;
    }
  }

  // Load all expenses from Firestore
  Future<List<Expense>> loadExpenses() async {
    final snapshot =
        await _expensesCollection.orderBy('time', descending: true).get();

    return snapshot.docs
        .map((document) => Expense.fromFirestore(document))
        .toList();
  }

  // Listen to real-time expense updates
  Stream<List<Expense>> streamExpenses() {
    return _expensesCollection
        .orderBy('time', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => Expense.fromFirestore(document),
              )
              .toList(),
        );
  }

  // Delete a specific expense from Firestore
  Future<bool> deleteExpense(
    String id,
    BuildContext context,
  ) async {
    try {
      await _expensesCollection.doc(id).delete();

      if (context.mounted) {
        _showMessage(
          context,
          'Expense deleted successfully',
        );
      }

      return true;
    } catch (e) {
      debugPrint('Error deleting expense: $e');

      if (context.mounted) {
        _showMessage(
          context,
          'Unable to delete expense. Please try again.',
        );
      }

      return false;
    }
  }

  // Delete all expenses belonging to the current user
  // Never call this method during logout
  Future<bool> deleteAllExpenses(
    BuildContext context,
  ) async {
    try {
      final collection = _expensesCollection;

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
          'All expenses deleted successfully',
        );
      }

      return true;
    } catch (e) {
      debugPrint('Error deleting all expenses: $e');

      if (context.mounted) {
        _showMessage(
          context,
          'Unable to delete all expenses.',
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
