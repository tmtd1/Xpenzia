import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'income_services.dart';
import 'expence_services.dart';

class TransactionExport {
  static String _cell(Object value) {
    var text = value.toString();
    if (value is String && RegExp(r'^\s*[=+@\-]|^[\t\r\n]').hasMatch(text)) text = "'$text";
    return '"${text.replaceAll('"', '""')}"';
  }
  static Future<bool> saveCsv() async {
    final incomesFuture = IncomeServices().loadIncomes();
    final expensesFuture = ExpenceService().loadExpenses();
    await Future.wait([incomesFuture, expensesFuture]);
    final incomes = await incomesFuture;
    final expenses = await expensesFuture;
    final rows = <List<Object>>[
      for (final item in incomes) ['Income', item.title, item.category.name, item.amount, item.date.toIso8601String(), item.time.toIso8601String(), item.description],
      for (final item in expenses) ['Expense', item.title, item.category.name, item.amount, item.date.toIso8601String(), item.time.toIso8601String(), item.description],
    ];
    rows.sort((a,b) => b[5].toString().compareTo(a[5].toString()));
    final csv = <List<Object>>[['Type','Title','Category','Amount (LKR)','Date','Time','Description'], ...rows].map((row) => row.map(_cell).join(',')).join('\r\n');
    final path = await FilePicker.saveFile(dialogTitle: 'Export transactions', fileName: 'expenz_transactions.csv', type: FileType.custom, allowedExtensions: ['csv'], bytes: Uint8List.fromList(utf8.encode('\uFEFF$csv')));
    return path != null;
  }
}
