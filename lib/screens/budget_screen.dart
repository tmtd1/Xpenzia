import 'package:expenz/models/expence_model.dart';
import 'package:expenz/models/income_model.dart';
import 'package:expenz/utils/colors.dart';
import 'package:expenz/utils/constants.dart';
import 'package:expenz/widgets/category_card.dart';
import 'package:expenz/widgets/pie_chart.dart';
import 'package:flutter/material.dart';

class BudgetScreen extends StatefulWidget {
  final Map<ExpenseCategory, double> expenseCategoryTotals;
  final Map<IncomeCategory, double> incomeCategoryTotals;
  const BudgetScreen(
      {super.key,
      required this.expenseCategoryTotals,
      required this.incomeCategoryTotals});
  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  int _selected = 0;
  Color getCategoryColor(Enum category) => category is ExpenseCategory
      ? expenseCategoryColors[category] ?? kMainColor
      : incomeCategoryColors[category as IncomeCategory] ?? kMainColor;
  Widget selector(String title, int index, Color color) => Expanded(
          child: GestureDetector(
        onTap: () => setState(() => _selected = index),
        child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: _selected == index ? color : Theme.of(context).cardColor),
            child: Text(title,
                style: TextStyle(
                    color: _selected == index ? kWhite : Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                    fontSize: 16))),
      ));
  @override
  Widget build(BuildContext context) {
    final Map<Enum, double> data = _selected == 0
        ? {...widget.expenseCategoryTotals}
        : {...widget.incomeCategoryTotals};
    final totalAmount = data.values.fold<double>(
        0, (sum, value) => sum + (value.isFinite && value > 0 ? value : 0));
    return Scaffold(
      appBar: AppBar(
          centerTitle: true,
          title: const Text('Financial Report',
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.w600))),
      body: SafeArea(
          child: SingleChildScrollView(
              child: Column(children: [
        Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: kDefalutPadding, vertical: kDefalutPadding / 2),
            child: Container(
                height: 50,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Theme.of(context).cardColor,
                    boxShadow: [
                      BoxShadow(color: kBlack.withOpacity(0.1), blurRadius: 8)
                    ]),
                child: Row(children: [
                  selector('Expense', 0, kRed),
                  selector('Income', 1, kGreen)
                ]))),
        const SizedBox(height: 20),
        Chart(
            expenseCategoryTotals: widget.expenseCategoryTotals,
            incomeCategoryTotals: widget.incomeCategoryTotals,
            isExpense: _selected == 0),
        const SizedBox(height: 30),
        for (final entry in data.entries)
          CategoryCard(
              title: entry.key.name,
              amount:
                  entry.value.isFinite && entry.value > 0 ? entry.value : 0.0,
              totalAmount: totalAmount,
              progressColor: getCategoryColor(entry.key),
              isExpense: _selected == 0),
      ]))),
    );
  }
}
