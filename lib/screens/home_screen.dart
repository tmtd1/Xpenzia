import 'dart:io';
import '../utils/currency_formatter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/profile_image_service.dart';
import '../services/profile_preferences.dart';
import 'package:expenz/models/income_model.dart';
import 'package:expenz/models/expence_model.dart';
import 'package:expenz/services/user_details_service.dart';
import 'package:expenz/utils/colors.dart';
import 'package:expenz/utils/constants.dart';
import 'package:expenz/widgets/expence_card.dart';
import 'package:expenz/widgets/income_card.dart';
import 'package:expenz/widgets/income_exp_chip.dart';
import 'package:expenz/widgets/line_chart.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  final List<Expense> expensesList;
  final List<Income> incomesList;
  const HomeScreen(
      {super.key, required this.expensesList, required this.incomesList});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String username = '';
  String email = '';
  File? _photo;
  int _avatar = -1;
  int _loadVersion = 0;
  double get totalIncome => widget.incomesList
      .fold<double>(0.0, (total, income) => total + income.amount);
  double get totalExpense => widget.expensesList
      .fold<double>(0.0, (total, expense) => total + expense.amount);
  double get totalBalance => totalIncome - totalExpense;

  @override
  void initState() {
    super.initState();
    ProfileImageService.changes.addListener(_loadProfile);
    _loadProfile();
  }

  @override
  void dispose() {
    ProfileImageService.changes.removeListener(_loadProfile);
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final version = ++_loadVersion;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    bool isCurrent() => mounted && version == _loadVersion &&
        FirebaseAuth.instance.currentUser?.uid == uid;
    try {
      final photo = await ProfileImageService.load(uid);
      if (photo != null) await FileImage(photo).evict();
      if (!isCurrent()) return;
      setState(() => _photo = photo);
      final details = await UserService.getUserDetails();
      final preferences = await ProfilePreferences.load();
      if (!isCurrent()) return;
      setState(() {
        username = details['username'] ?? '';
        email = details['email'] ?? '';
        _avatar = ProfilePreferences.parseAvatar(preferences['avatarIndex']);
      });
    } catch (e) {
      debugPrint('Unable to refresh home profile: $e');
    }
  }

  Widget _profileAvatar() {
    if (_photo != null) {
      return Image.file(_photo!, key: ValueKey(_loadVersion),
          width: 50, height: 50, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _defaultAvatar());
    }
    return _defaultAvatar();
  }

  Widget _defaultAvatar() => _avatar >= 0
      ? CircleAvatar(radius: 25, child: Icon(ProfilePreferences.avatars[_avatar]))
      : Image.asset('assets/images/user.jpg', width: 50, height: 50,
          fit: BoxFit.cover);

  DateTime _transactionTime(Object transaction) {
    if (transaction is Income) return transaction.time;
    return (transaction as Expense).time;
  }

  @override
  Widget build(BuildContext context) {
    final transactions = <Object>[...widget.expensesList, ...widget.incomesList]
      ..sort((a, b) => _transactionTime(b).compareTo(_transactionTime(a)));
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(kDefalutPadding),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(children: [
                      Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(100),
                            color: kMainColor,
                            border: Border.all(color: kMainColor, width: 3)),
                        child: ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: _profileAvatar()),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text('Welcome $username',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w600))),
                      IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {},
                          icon: const Icon(Icons.notifications,
                              color: kMainColor, size: 30)),
                    ]),
                    const SizedBox(height: 25),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF047857), Color(0xFF064E3B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Row(children: [Icon(Icons.account_balance_wallet_outlined, color: Colors.white), SizedBox(width: 8), Text('Available balance', style: TextStyle(color: Colors.white))]),
                        const SizedBox(height: 16),
                        FittedBox(fit: BoxFit.scaleDown, child: Text(CurrencyFormatter.format(totalBalance), style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700))),
                        const SizedBox(height: 8),
                        const Text('All-time income minus expenses', style: TextStyle(color: Color(0xFFD1FAE5), fontSize: 12)),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    Row(children: [
                      Expanded(
                          child: IncomeExpenceChip(
                              title: 'Income',
                              amount: totalIncome,
                              bgColor: kGreen,
                              imageUrl: 'assets/images/income.png')),
                      const SizedBox(width: 10),
                      Expanded(
                          child: IncomeExpenceChip(
                              title: 'Expense',
                              amount: totalExpense,
                              bgColor: kRed,
                              imageUrl: 'assets/images/expense.png')),
                    ]),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(kDefalutPadding),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Spend Frequency',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600)),
                      Text('Monthly expenses - ${DateTime.now().year}',
                          style: const TextStyle(fontSize: 13, color: kGrey)),
                      const SizedBox(height: 20),
                      LineChartSample(expensesList: widget.expensesList),
                    ]),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: kDefalutPadding),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Recent Transactions',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 20),
                      if (transactions.isEmpty)
                        const Text(
                            'No transactions added yet, add some transactions to see here',
                            style: TextStyle(fontSize: 16, color: kGrey))
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: transactions.length,
                          itemBuilder: (context, index) {
                            final transaction = transactions[index];
                            if (transaction is Income) {
                              return IncomeCard(
                                  key: ValueKey('income_${transaction.id}'),
                                  title: transaction.title,
                                  date: transaction.date,
                                  amount: transaction.amount,
                                  category: transaction.category,
                                  description: transaction.description,
                                  createdAt: transaction.time);
                            }
                            final expense = transaction as Expense;
                            return ExpenceCard(
                                key: ValueKey('expense_${expense.id}'),
                                title: expense.title,
                                date: expense.date,
                                amount: expense.amount,
                                category: expense.category,
                                description: expense.description,
                                createdAt: expense.time);
                          },
                        ),
                    ]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
