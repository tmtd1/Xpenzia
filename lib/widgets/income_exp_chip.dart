
import 'package:expenz/utils/colors.dart';
import 'package:expenz/utils/constants.dart';
import 'package:flutter/material.dart';

class IncomeExpenceChip extends StatelessWidget {
  final String title;
  final double amount;
  final Color bgColor;
  final String imageUrl;

  const IncomeExpenceChip({
    super.key,
    required this.title,
    required this.amount,
    required this.bgColor,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(kDefalutPadding),
      child: Row(
        children: [
          // Icon container
          Container(
            height: 50,
            width: 50,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: kWhite,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Image.asset(
              imageUrl,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(width: 10),

          // Flexible text section
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    color: kWhite,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 4),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "\$${amount.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 20,
                      color: kWhite,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
