import 'package:expenz/utils/currency_formatter.dart';
import 'package:expenz/utils/colors.dart';
import 'package:expenz/utils/constants.dart';
import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  final String title;
  final double amount, totalAmount;
  final Color progressColor;
  final bool isExpense;
  const CategoryCard(
      {super.key,
      required this.title,
      required this.amount,
      required this.totalAmount,
      required this.progressColor,
      required this.isExpense});
  @override
  Widget build(BuildContext context) {
    final progress = totalAmount.isFinite && totalAmount > 0 && amount.isFinite
        ? (amount / totalAmount).clamp(0.0, 1.0).toDouble()
        : 0.0;
    return Container(
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(kDefalutPadding),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          color: kWhite,
          boxShadow: [
            BoxShadow(color: kBlack.withOpacity(0.1), blurRadius: 20)
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
              child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                    decoration: BoxDecoration(
                        color: progressColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(100)),
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(children: [
                          Text(title,
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: kBlack)),
                          const SizedBox(width: 10),
                          Text('${(progress * 100).toStringAsFixed(2)} %',
                              style:
                                  const TextStyle(fontSize: 14, color: kBlack)),
                        ])),
                  ))),
          const SizedBox(width: 8),
          Flexible(
              child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(CurrencyFormatter.format(amount),
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isExpense ? kRed : kGreen)))),
        ]),
        const SizedBox(height: 15),
        ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: progressColor,
                backgroundColor: progressColor.withOpacity(0.12))),
      ]),
    );
  }
}
