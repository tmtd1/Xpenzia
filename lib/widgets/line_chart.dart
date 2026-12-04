import 'package:expenz/utils/currency_formatter.dart';
import 'dart:math' as math;
import 'package:expenz/models/expence_model.dart';
import 'package:expenz/utils/colors.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class LineChartSample extends StatelessWidget {
  final List<Expense> expensesList;
  const LineChartSample({super.key, required this.expensesList});
  @override
  Widget build(BuildContext context) {
    final year = DateTime.now().year;
    final totals = List<double>.filled(12, 0);
    for (final expense in expensesList) {
      if (expense.date.year == year &&
          expense.amount.isFinite &&
          expense.amount > 0) {
        totals[expense.date.month - 1] += expense.amount;
      }
    }
    final peak = totals.reduce((a, b) => math.max(a, b));
    final raw = peak > 0 ? peak / 4 : 100.0;
    final magnitude =
        math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final normalized = raw / magnitude;
    final interval = magnitude *
        (normalized <= 1
            ? 1
            : normalized <= 2
                ? 2
                : normalized <= 5
                    ? 5
                    : 10);
    final maxY = peak > 0 ? (peak / interval).ceil() * interval : interval * 4;
    final colors = [kMainColor, kMainColor.withOpacity(0.5)];
    const style =
        TextStyle(fontSize: 10, color: kGrey, fontWeight: FontWeight.w500);
    return AspectRatio(
        aspectRatio: 1.70,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 18, 12),
          child: LineChart(LineChartData(
            minX: 0,
            maxX: 11,
            minY: 0,
            maxY: maxY,
            gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: interval),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles:
                  const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 55,
                      interval: interval,
                      getTitlesWidget: (value, meta) => Text(
                          NumberFormat.compact().format(value),
                          style: style))),
              bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (![0, 2, 5, 8, 11].contains(i))
                          return const SizedBox.shrink();
                        return SideTitleWidget(
                            meta: meta,
                            child: Text(
                                DateFormat.MMM()
                                    .format(DateTime(year, i + 1))
                                    .toUpperCase(),
                                style: style));
                      })),
            ),
            lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipItems: (spots) => spots
                  .map((spot) => LineTooltipItem(
                      '${DateFormat.MMMM().format(DateTime(year, spot.x.toInt() + 1))}\n${CurrencyFormatter.format(spot.y)}',
                      const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)))
                  .toList(),
            )),
            lineBarsData: [
              LineChartBarData(
                spots:
                    List.generate(12, (i) => FlSpot(i.toDouble(), totals[i])),
                isCurved: true,
                preventCurveOverShooting: true,
                gradient: LinearGradient(colors: colors),
                barWidth: 5,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                        colors:
                            colors.map((c) => c.withOpacity(0.3)).toList())),
              )
            ],
          )),
        ));
  }
}
