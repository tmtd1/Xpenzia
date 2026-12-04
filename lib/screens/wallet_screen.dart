import 'package:flutter/material.dart';
import '../models/income_model.dart';
import '../models/expence_model.dart';
import '../services/income_services.dart';
import '../services/expence_services.dart';
import '../utils/currency_formatter.dart';
import '../utils/colors.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});
  @override
  State<WalletScreen> createState() => _WalletScreenState();
}
class _WalletScreenState extends State<WalletScreen> {
  late final Stream<List<Income>> _incomes = IncomeServices().streamIncomes();
  late final Stream<List<Expense>> _expenses = ExpenceService().streamExpenses();
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('My Wallet')),
    body: StreamBuilder<List<Income>>(stream: _incomes, builder: (context, income) =>
      StreamBuilder<List<Expense>>(stream: _expenses, builder: (context, expense) {
        if (income.hasError || expense.hasError) return const Center(child: Text('Unable to load wallet. Reopen to retry.'));
        if (!income.hasData || !expense.hasData) return const Center(child: CircularProgressIndicator());
        final totalIncome = income.data!.fold<double>(0, (sum, item) => sum + item.amount);
        final totalExpense = expense.data!.fold<double>(0, (sum, item) => sum + item.amount);
        return ListView(padding: const EdgeInsets.all(20), children: [
          Card(color: kMainColor, child: Padding(padding: const EdgeInsets.all(24), child: Column(children: [
            const Text('Available balance', style: TextStyle(color: Colors.white)),
            const SizedBox(height: 12), Text(CurrencyFormatter.format(totalIncome - totalExpense), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
            const Text('All-time income − expenses', style: TextStyle(color: Colors.white)),
          ]))),
          Card(child: ListTile(leading: const Icon(Icons.arrow_downward, color: kGreen), title: const Text('Total income'), subtitle: Text(CurrencyFormatter.format(totalIncome)))),
          Card(child: ListTile(leading: const Icon(Icons.arrow_upward, color: kRed), title: const Text('Total expenses'), subtitle: Text(CurrencyFormatter.format(totalExpense)))),
        ]);
      })),
  );
}
