
import 'package:expenz/models/expence_model.dart';
import 'package:expenz/models/income_model.dart';
import 'package:expenz/services/expence_services.dart';
import 'package:expenz/services/income_services.dart';
import 'package:expenz/utils/colors.dart';
import 'package:expenz/utils/constants.dart';
import 'package:expenz/widgets/custum_button.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddNewScreen extends StatefulWidget {
  final Function(Expense) addExpense;
  final Function(Income) addIcome;

  const AddNewScreen({
    super.key,
    required this.addExpense,
    required this.addIcome,
  });

  @override
  State<AddNewScreen> createState() => _AddNewScreenState();
}

class _AddNewScreenState extends State<AddNewScreen> {
  int _selected = 0;

  ExpenseCategory _expenceCategory = ExpenseCategory.health;
  IncomeCategory _incomeCategory = IncomeCategory.salary;

  DateTime _selectedDate = DateTime.now();
  DateTime _selectedTime = DateTime.now();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController =
      TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _clearFields() {
    _titleController.clear();
    _amountController.clear();
    _descriptionController.clear();
  }

  Widget _buildSelectorButton(String title, int index, Color activeColor) {
    final isSelected = _selected == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selected = index;
            _clearFields();
          });
        },
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : kWhite,
            borderRadius: BorderRadius.circular(100),
          ),
          child: Text(
            title,
            style: TextStyle(
              color: isSelected ? kWhite : kBlack,
              fontWeight: FontWeight.w500,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDateTimeRow({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                color: color,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: kWhite, size: 20),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: kWhite,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 4,
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: kGrey,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _addTransaction() async {
    final amount = double.tryParse(_amountController.text.trim());

    if (_titleController.text.trim().isEmpty ||
        amount == null ||
        amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid title and amount'),
        ),
      );
      return;
    }

    if (_selected == 0) {
      final loadedExpenses =
          await ExpenceService().loadExpenses();

      if (!mounted) return;

      final expense = Expense(
        id: loadedExpenses.length + 1,
        title: _titleController.text.trim(),
        amount: amount,
        category: _expenceCategory,
        date: _selectedDate,
        time: _selectedTime,
        description: _descriptionController.text.trim(),
      );

      widget.addExpense(expense);
    } else {
      final loadedIncome =
          await IncomeServices().loadIncomes();

      if (!mounted) return;

      final income = Income(
        id: loadedIncome.length + 1,
        title: _titleController.text.trim(),
        amount: amount,
        category: _incomeCategory,
        date: _selectedDate,
        time: _selectedTime,
        description: _descriptionController.text.trim(),
      );

      widget.addIcome(income);
    }

    _clearFields();
  }

  @override
  Widget build(BuildContext context) {
    final screenColor = _selected == 0 ? kRed : kGreen;

    return Scaffold(
      backgroundColor: screenColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Expense / Income selector
              Padding(
                padding: const EdgeInsets.all(kDefalutPadding),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: kWhite,
                  ),
                  child: Row(
                    children: [
                      _buildSelectorButton('Expense', 0, kRed),
                      _buildSelectorButton('Income', 1, kGreen),
                    ],
                  ),
                ),
              ),

              // Amount section
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: kDefalutPadding,
                  vertical: 20,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How Much?',
                      style: TextStyle(
                        color: kLightGrey.withOpacity(0.8),
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _amountController,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 48,
                        color: kWhite,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: const InputDecoration(
                        hintText: '0',
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                          color: kWhite,
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Form section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(kDefalutPadding),
                decoration: const BoxDecoration(
                  color: kWhite,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(25),
                    topRight: Radius.circular(25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    // Category dropdown
                    DropdownButtonFormField(
                      isExpanded: true,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 20,
                        ),
                      ),
                      value: _selected == 0
                          ? _expenceCategory
                          : _incomeCategory,
                      icon: const Icon(
                        Icons.arrow_drop_down_circle_outlined,
                      ),
                      items: _selected == 0
                          ? ExpenseCategory.values.map((category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(category.name),
                              );
                            }).toList()
                          : IncomeCategory.values.map((category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(category.name),
                              );
                            }).toList(),
                      onChanged: (value) {
                        setState(() {
                          if (_selected == 0) {
                            _expenceCategory =
                                value as ExpenseCategory;
                          } else {
                            _incomeCategory =
                                value as IncomeCategory;
                          }
                        });
                      },
                    ),

                    const SizedBox(height: 12),

                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        hintText: 'Title',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(100),
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 20,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Description',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(
                          vertical: 15,
                          horizontal: 20,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Date picker
                    _buildDateTimeRow(
                      label: 'Select Date',
                      value: DateFormat.yMMMd().format(_selectedDate),
                      icon: Icons.calendar_month_outlined,
                      color: kMainColor,
                      onTap: () async {
                        final value = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );

                        if (value != null) {
                          setState(() {
                            _selectedDate = value;
                            _selectedTime = DateTime(
                              value.year,
                              value.month,
                              value.day,
                              _selectedTime.hour,
                              _selectedTime.minute,
                            );
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 15),

                    // Time picker
                    _buildDateTimeRow(
                      label: 'Select Time',
                      value: DateFormat.jm().format(_selectedTime),
                      icon: Icons.access_time,
                      color: kYellow,
                      onTap: () async {
                        final value = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay.fromDateTime(
                            _selectedTime,
                          ),
                        );

                        if (value != null) {
                          setState(() {
                            _selectedTime = DateTime(
                              _selectedDate.year,
                              _selectedDate.month,
                              _selectedDate.day,
                              value.hour,
                              value.minute,
                            );
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 25),

                    const Divider(
                      color: kLightGrey,
                      thickness: 2,
                    ),

                    const SizedBox(height: 20),

                    // Add button
                    SizedBox(
                      width: double.infinity,
                      child: GestureDetector(
                        onTap: _addTransaction,
                        child: CustumButton(
                          buttonName: 'Add',
                          buttonColor: screenColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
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
