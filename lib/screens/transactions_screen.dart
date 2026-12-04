import 'package:expenz/models/expence_model.dart';
import 'package:expenz/models/income_model.dart';
import 'package:expenz/utils/colors.dart';
import 'package:expenz/utils/constants.dart';
import 'package:expenz/widgets/expence_card.dart';
import 'package:expenz/widgets/income_card.dart';
import 'package:flutter/material.dart';

class TransactionsScreen extends StatefulWidget {
  final List<Expense> expensesList;

  final Future<bool> Function(Expense) onDismissedExpenses;

  final List<Income> incomeList;

  final Future<bool> Function(Income) onDismissedIncome;

  const TransactionsScreen({
    super.key,
    required this.expensesList,
    required this.onDismissedExpenses,
    required this.incomeList,
    required this.onDismissedIncome,
  });

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  // Delete an expense through Firestore
  Future<bool> _deleteExpense(Expense expense) async {
    await widget.onDismissedExpenses(expense);

    // Firestore stream handles removing the item.
    return false;
  }

  // Delete an income through Firestore
  Future<bool> _deleteIncome(Income income) async {
    await widget.onDismissedIncome(income);

    // Firestore stream handles removing the item.
    return false;
  }

  // Swipe-to-delete background
  Widget _buildDeleteBackground() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: kRed,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.delete_outline,
        color: kWhite,
        size: 28,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kWhite,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(
            kDefalutPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "See your financial report",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: kMainColor,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Expenses",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: kBlack,
                ),
              ),

              const SizedBox(height: 20),

              // Expenses list
              Expanded(
                flex: 7,
                child: widget.expensesList.isEmpty
                    ? const Center(
                        child: Text(
                          "No expenses added yet, add some expenses to see here",
                          style: TextStyle(
                            fontSize: 16,
                            color: kGrey,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: widget.expensesList.length,
                        itemBuilder: (context, index) {
                          final expense = widget.expensesList[index];

                          return Dismissible(
                            key: ValueKey(
                              'expense_${expense.id}',
                            ),
                            direction: DismissDirection.startToEnd,
                            background: _buildDeleteBackground(),
                            confirmDismiss: (direction) {
                              return _deleteExpense(
                                expense,
                              );
                            },
                            child: ExpenceCard(
                              title: expense.title,
                              date: expense.date,
                              amount: expense.amount,
                              category: expense.category,
                              description: expense.description,
                              createdAt: expense.time,
                            ),
                          );
                        },
                      ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Income",
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: kBlack,
                ),
              ),

              const SizedBox(height: 20),

              // Income list
              Expanded(
                flex: 4,
                child: widget.incomeList.isEmpty
                    ? const Center(
                        child: Text(
                          "No incomes added yet, add some incomes to see here",
                          style: TextStyle(
                            fontSize: 16,
                            color: kGrey,
                          ),
                        ),
                      )
                    : ListView.builder(
                        itemCount: widget.incomeList.length,
                        itemBuilder: (context, index) {
                          final income = widget.incomeList[index];

                          return Dismissible(
                            key: ValueKey(
                              'income_${income.id}',
                            ),
                            direction: DismissDirection.startToEnd,
                            background: _buildDeleteBackground(),
                            confirmDismiss: (direction) {
                              return _deleteIncome(income);
                            },
                            child: IncomeCard(
                              title: income.title,
                              date: income.date,
                              amount: income.amount,
                              category: income.category,
                              description: income.description,
                              createdAt: income.time,
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
