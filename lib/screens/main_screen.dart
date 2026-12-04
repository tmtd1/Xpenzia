import 'dart:async';
import 'package:expenz/models/expence_model.dart';
import 'package:expenz/models/income_model.dart';
import 'package:expenz/screens/add_new.dart';
import 'package:expenz/screens/budget_screen.dart';
import 'package:expenz/screens/home_screen.dart';
import 'package:expenz/screens/profile_screen.dart';
import 'package:expenz/screens/transactions_screen.dart';
import 'package:expenz/services/expence_services.dart';
import 'package:expenz/services/income_services.dart';
import 'package:expenz/utils/colors.dart';
import 'package:flutter/material.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  final ExpenceService _expenseService = ExpenceService();
  final IncomeServices _incomeService = IncomeServices();
  List<Expense> expensesList = [];
  List<Income> incomesList = [];
  StreamSubscription<List<Expense>>? _expenseSubscription;
  StreamSubscription<List<Income>>? _incomeSubscription;
  bool _expensesLoading = true;
  bool _incomesLoading = true;
  String? _expenseError;
  String? _incomeError;

  @override
  void initState() {
    super.initState();
    _listenToExpenses();
    _listenToIncomes();
  }

  void _listenToExpenses() {
    _expenseSubscription = _expenseService.streamExpenses().listen((expenses) {
      if (!mounted) return;
      setState(() {
        expensesList = expenses;
        _expensesLoading = false;
        _expenseError = null;
      });
    }, onError: (Object error) {
      debugPrint('Error loading expenses: $error');
      if (!mounted) return;
      setState(() {
        _expensesLoading = false;
        _expenseError = 'Unable to load expenses.';
      });
    });
  }

  void _listenToIncomes() {
    _incomeSubscription = _incomeService.streamIncomes().listen((incomes) {
      if (!mounted) return;
      setState(() {
        incomesList = incomes;
        _incomesLoading = false;
        _incomeError = null;
      });
    }, onError: (Object error) {
      debugPrint('Error loading incomes: $error');
      if (!mounted) return;
      setState(() {
        _incomesLoading = false;
        _incomeError = 'Unable to load incomes.';
      });
    });
  }

  Future<void> _retryLoading() async {
    if (!mounted) return;
    setState(() {
      _expensesLoading = true;
      _incomesLoading = true;
      _expenseError = null;
      _incomeError = null;
    });
    try {
      await _expenseSubscription?.cancel();
      await _incomeSubscription?.cancel();
      if (!mounted) return;
      _listenToExpenses();
      _listenToIncomes();
    } catch (e, stackTrace) {
      debugPrint('Error retrying financial records: $e');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _expensesLoading = false;
        _incomesLoading = false;
        _expenseError = 'Unable to reload financial records.';
      });
    }
  }

  Map<ExpenseCategory, double> calculateExpensesCategories() {
    final categoryTotals = <ExpenseCategory, double>{
      for (final category in ExpenseCategory.values) category: 0.0
    };
    for (final expense in expensesList) {
      categoryTotals[expense.category] =
          categoryTotals[expense.category]! + expense.amount;
    }
    return categoryTotals;
  }

  Map<IncomeCategory, double> calculateIncomeCategories() {
    final categoryTotals = <IncomeCategory, double>{
      for (final category in IncomeCategory.values) category: 0.0
    };
    for (final income in incomesList) {
      categoryTotals[income.category] =
          categoryTotals[income.category]! + income.amount;
    }
    return categoryTotals;
  }

  Future<bool> addNewExpense(Expense newExpense) async =>
      await _expenseService.saveExpense(newExpense, context);
  Future<bool> deleteExpense(Expense expense) async =>
      await _expenseService.deleteExpense(expense.id, context);
  Future<bool> addNewIncome(Income newIncome) async =>
      await _incomeService.saveIncome(newIncome, context);
  Future<bool> deleteIncome(Income income) async =>
      await _incomeService.deleteIncome(income.id, context);

  @override
  void dispose() {
    _expenseSubscription?.cancel();
    _incomeSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeScreen(expensesList: expensesList, incomesList: incomesList),
      TransactionsScreen(
          expensesList: expensesList,
          onDismissedExpenses: deleteExpense,
          incomeList: incomesList,
          onDismissedIncome: deleteIncome),
      AddNewScreen(addExpense: addNewExpense, addIcome: addNewIncome),
      BudgetScreen(
          expenseCategoryTotals: calculateExpensesCategories(),
          incomeCategoryTotals: calculateIncomeCategories()),
      const ProfileScreen(),
    ];
    final bool isLoading = _expensesLoading || _incomesLoading;
    final String? error = _expenseError ?? _incomeError;
    final bool requiresFinancialData =
        _selectedIndex == 0 || _selectedIndex == 1 || _selectedIndex == 3;
    Widget currentPage = pages[_selectedIndex];
    if (requiresFinancialData && error != null) {
      currentPage = Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(error),
        const SizedBox(height: 12),
        ElevatedButton(onPressed: _retryLoading, child: const Text('Retry')),
      ]));
    } else if (requiresFinancialData && isLoading) {
      currentPage =
          const Center(child: CircularProgressIndicator(color: kMainColor));
    }
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).cardColor,
        selectedItemColor: kMainColor,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.list_rounded), label: 'Transactions'),
          BottomNavigationBarItem(
              icon: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: const BoxDecoration(
                      color: kMainColor, shape: BoxShape.circle),
                  child: const Icon(Icons.add, color: kWhite, size: 30)),
              label: ''),
          const BottomNavigationBarItem(
              icon: Icon(Icons.donut_large_outlined), label: 'Budget'),
          const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
      body: currentPage,
    );
  }
}
