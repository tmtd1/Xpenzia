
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
  State<TransactionsScreen> createState() =>
      _TransactionsScreenState();
}

class _TransactionsScreenState
    extends State<TransactionsScreen> {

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

  // Empty state for each transaction section
  Widget _buildEmptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            color: kGrey,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kDefalutPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fixed screen title
              const Text(
                "Transactions",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: kMainColor,
                ),
              ),

              const SizedBox(height: 20),

              // One scrollable area for both sections
              Expanded(
                child: CustomScrollView(
                  key: const PageStorageKey<String>(
                    'transactions_scroll',
                  ),
                  physics: const ClampingScrollPhysics(),
                  slivers: [
                    // Expenses heading
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 20),
                        child: Text(
                          "Expenses",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    // Expenses list
                    if (widget.expensesList.isEmpty)
                      SliverToBoxAdapter(
                        child: _buildEmptyState(
                          "No expenses added yet, "
                          "add some expenses to see here",
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final expense =
                                widget.expensesList[index];

                            return Dismissible(
                              key: ValueKey(
                                'expense_${expense.id}',
                              ),
                              direction:
                                  DismissDirection.startToEnd,
                              background:
                                  _buildDeleteBackground(),
                              confirmDismiss: (direction) {
                                return _deleteExpense(expense);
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
                          childCount:
                              widget.expensesList.length,
                        ),
                      ),

                    // Space between sections
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 24),
                    ),

                    // Income heading
                    const SliverToBoxAdapter(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 20),
                        child: Text(
                          "Income",
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    // Income list
                    if (widget.incomeList.isEmpty)
                      SliverToBoxAdapter(
                        child: _buildEmptyState(
                          "No incomes added yet, "
                          "add some incomes to see here",
                        ),
                      )
                    else
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final income =
                                widget.incomeList[index];

                            return Dismissible(
                              key: ValueKey(
                                'income_${income.id}',
                              ),
                              direction:
                                  DismissDirection.startToEnd,
                              background:
                                  _buildDeleteBackground(),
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
                          childCount:
                              widget.incomeList.length,
                        ),
                      ),

                    // Bottom spacing
                    const SliverToBoxAdapter(
                      child: SizedBox(height: 24),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
