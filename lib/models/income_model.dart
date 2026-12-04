import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// Category enum
enum IncomeCategory {
  freelance,
  salary,
  passive,
  sales,
  other,
}

// Category images
final Map<IncomeCategory, String> incomeCategoryImages = {
  IncomeCategory.freelance: "assets/images/freelance.png",
  IncomeCategory.passive: "assets/images/car.png",
  IncomeCategory.sales: "assets/images/health.png",
  IncomeCategory.salary: "assets/images/salary.png",
  IncomeCategory.other: "assets/images/income.png",
};

// Category colors
final Map<IncomeCategory, Color> incomeCategoryColors = {
  IncomeCategory.freelance: const Color(0xFFE57373),
  IncomeCategory.passive: const Color(0xFF81C784),
  IncomeCategory.sales: const Color(0xFF64B5F6),
  IncomeCategory.salary: const Color(0xFFFFD54F),
  IncomeCategory.other: const Color(0xFF90A4AE),
};

final class Income {
  final String id;
  final String title;
  final double amount;
  final IncomeCategory category;
  final DateTime date;
  final DateTime time;
  final String description;

  Income({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.time,
    required this.description,
  });

  // Convert Income object to Firestore data
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': Timestamp.fromDate(date),
      'time': Timestamp.fromDate(time),
      'description': description,
    };
  }

  // Create Income object from Firestore document
  factory Income.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;

    return Income(
      id: document.id,
      title: data['title'] as String,
      amount: (data['amount'] as num).toDouble(),
      category: IncomeCategory.values.byName(
        data['category'] as String,
      ),
      date: (data['date'] as Timestamp).toDate(),
      time: (data['time'] as Timestamp).toDate(),
      description: data['description'] as String? ?? '',
    );
  }
}
