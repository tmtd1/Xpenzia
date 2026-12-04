import 'dart:math' as math;
import 'package:expenz/models/expence_model.dart';
import 'package:expenz/models/income_model.dart';
import 'package:expenz/utils/colors.dart';
import 'package:expenz/utils/currency_formatter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class Chart extends StatefulWidget {
  final Map<ExpenseCategory, double> expenseCategoryTotals;
  final Map<IncomeCategory, double> incomeCategoryTotals;
  final bool isExpense;
  const Chart(
      {super.key,
      required this.expenseCategoryTotals,
      required this.incomeCategoryTotals,
      required this.isExpense});
  @override
  State<Chart> createState() => _ChartState();
}

class _ChartState extends State<Chart> {
  String? selected;
  @override
  void didUpdateWidget(covariant Chart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isExpense != widget.isExpense) selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final Map<Enum, double> data = widget.isExpense
        ? {...widget.expenseCategoryTotals}
        : {...widget.incomeCategoryTotals};
    final entries =
        data.entries.where((e) => e.value.isFinite && e.value > 0).toList();
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);
    Color colorFor(Enum category) => category is ExpenseCategory
        ? expenseCategoryColors[category] ?? kMainColor
        : incomeCategoryColors[category as IncomeCategory] ?? kMainColor;
    final index = entries.indexWhere((e) => e.key.name == selected);
    final active = index < 0 ? null : entries[index];
    return Container(
      height: 250,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)),
      child: LayoutBuilder(builder: (context, constraints) {
        final outer = math.min(constraints.maxWidth, constraints.maxHeight) / 2;
        final center = outer * 0.62;
        final thickness = math.max(0.0, outer - center - 8);
        return Stack(alignment: Alignment.center, children: [
          PieChart(PieChartData(
            sectionsSpace: 0,
            centerSpaceRadius: center,
            startDegreeOffset: -90,
            borderData: FlBorderData(show: false),
            sections: entries.isEmpty
                ? [
                    PieChartSectionData(
                        color: Colors.grey.shade200,
                        value: 1,
                        showTitle: false,
                        radius: thickness)
                  ]
                : entries
                    .map((e) => PieChartSectionData(
                        color: colorFor(e.key),
                        value: e.value,
                        showTitle: false,
                        radius: thickness + (e.key.name == selected ? 8 : 0)))
                    .toList(),
            pieTouchData: PieTouchData(
                enabled: entries.isNotEmpty,
                touchCallback: (event, response) {
                  final i = response?.touchedSection?.touchedSectionIndex;
                  final next = event.isInterestedForInteractions &&
                          i != null &&
                          i >= 0 &&
                          i < entries.length
                      ? entries[i].key.name
                      : null;
                  if (next != selected) setState(() => selected = next);
                }),
          )),
          IgnorePointer(
              child: SizedBox(
                  width: center * 1.7,
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(
                        active?.key.name ??
                            (widget.isExpense
                                ? 'Total Expense'
                                : 'Total Income'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: kGrey, fontSize: 12)),
                    const SizedBox(height: 6),
                    FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                            CurrencyFormatter.format(active?.value ?? total),
                            style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: active != null
                                    ? colorFor(active.key)
                                    : widget.isExpense
                                        ? kRed
                                        : kGreen))),
                    const SizedBox(height: 6),
                    Text(
                        entries.isEmpty
                            ? 'No transactions'
                            : active != null
                                ? '${(active.value / total * 100).toStringAsFixed(1)}% of total'
                                : '${entries.length} categories',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: kGrey, fontSize: 11)),
                  ]))),
        ]);
      }),
    );
  }
}
