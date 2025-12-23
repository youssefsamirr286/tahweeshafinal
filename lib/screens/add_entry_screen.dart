// lib/screens/add_entry_screen.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../utils/app_colors.dart';
import '../utils/theme.dart';
import '../utils/app_localizations.dart';
import '../widgets/swipe_button.dart';
import '../models/transaction.dart';
import '../cubits/budget_cubit.dart';

class AddEntryScreen extends StatefulWidget {
  const AddEntryScreen({super.key});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  String _amount = '0';
  String? _selectedCategory; // Nullable to handle switching lists
  final TextEditingController _noteController = TextEditingController();
  bool _isIncome = false;
  DateTime _selectedDate = DateTime.now(); // Track selected date

  String _budgetType = 'essential'; // 'essential', 'lifestyle', 'income'

  // Categories grouped by type
  final List<Map<String, dynamic>> _essentialCategories = [
    {'label': 'food', 'icon': Icons.restaurant},
    {'label': 'transport', 'icon': Icons.directions_car},
    {'label': 'bills', 'icon': Icons.receipt},
  ];

  final List<Map<String, dynamic>> _lifestyleCategories = [
    {'label': 'entertainment', 'icon': Icons.sports_esports},
    {'label': 'gift', 'icon': Icons.card_giftcard},
    {'label': 'shopping', 'icon': Icons.shopping_bag},
  ];

  final List<Map<String, dynamic>> _incomeCategories = [
    {'label': 'salary', 'icon': Icons.payments},
    {'label': 'bonus', 'icon': Icons.wallet},
    {'label': 'investment', 'icon': Icons.trending_up},
    {'label': 'gift', 'icon': Icons.card_giftcard},
  ];



  @override
  void initState() {
    super.initState();
    // Set initial category to the first essential category
    _selectedCategory = _essentialCategories.first['label'];
  }


  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _onKeyPress(String value) {
    setState(() {
      String newAmount = _amount;

      if (value == 'backspace') {
        if (newAmount.length > 1) {
          newAmount = newAmount.substring(0, newAmount.length - 1);
        } else {
          newAmount = '0';
        }
      } else if (value == '.') {
        if (!newAmount.contains('.') && newAmount.isNotEmpty) {
          newAmount += value;
        }
      } else {
        if (newAmount == '0' && value != '0') {
          newAmount = value;
        } else if (newAmount.contains('.')) {
          final decimalIndex = newAmount.indexOf('.');
          if (newAmount.length - 1 - decimalIndex < 2) {
            newAmount += value;
          }
        } else {
          if (newAmount.length < 10) {
            newAmount += value;
          }
        }
      }

      if (newAmount.isEmpty) newAmount = '0';
      if (newAmount.startsWith('.')) newAmount = '0$newAmount';
      if (newAmount.length > 1 &&
          newAmount.startsWith('0') &&
          !newAmount.contains('.')) {
        newAmount = newAmount.substring(1);
      }

      _amount = newAmount;
    });
  }

  void _onTypeToggle(bool isIncome) {
    setState(() {
      _isIncome = isIncome;
      _budgetType = isIncome ? 'income' : 'essential';
      // Reset selected category to the first one in the new list
      _selectedCategory = isIncome
          ? _incomeCategories.first['label']
          : _essentialCategories.first['label'];
    });
  }


  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: AppTheme.darkTheme.copyWith(
            dialogTheme: const DialogThemeData(backgroundColor: AppColors.background),
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primary,
              onPrimary: Colors.black,
              surface: AppColors.cardDark,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final categories = _isIncome
        ? _incomeCategories
        : (_budgetType == 'essential'
            ? _essentialCategories
            : _lifestyleCategories);


    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('add_transaction')),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Text(loc.translate('how_much'),
                      style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(_isIncome ? '+' : '-',
                          style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.bold,
                              color: _isIncome
                                  ? AppColors.primary
                                  : AppColors.error)),
                      Text(_amount,
                          style: const TextStyle(
                              fontSize: 60, fontWeight: FontWeight.bold)),
                      // Cursor indicator
                      Container(
                        height: 50,
                        width: 3,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildTransactionTypeToggle(loc),
                  const SizedBox(height: 15),
                  if (!_isIncome) _buildBucketToggle(loc),
                  const SizedBox(height: 20),


                  // Category and Date Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        // Category Dropdown
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.cardDark,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.category,
                                    color: AppColors.textSecondary, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: _selectedCategory,
                                      icon: const Icon(Icons.arrow_drop_down,
                                          color: AppColors.primary),
                                      dropdownColor: AppColors.cardDark,
                                      isExpanded: true,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 14),
                                      onChanged: (String? newValue) {
                                        if (newValue != null) {
                                          setState(() {
                                            _selectedCategory = newValue;
                                          });
                                        }
                                      },
                                      items: categories
                                          .map<DropdownMenuItem<String>>(
                                              (Map<String, dynamic> category) {
                                        return DropdownMenuItem<String>(
                                          value: category['label'],
                                          child: Row(
                                            children: [
                                              Icon(category['icon'],
                                                  size: 16,
                                                  color: Colors.white70),
                                              const SizedBox(width: 8),
                                              Text(loc.translate(category['label']),
                                                  overflow:
                                                      TextOverflow.ellipsis),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Date Picker
                        Expanded(
                          child: GestureDetector(
                            onTap: _pickDate,
                            child: Container(
                              height: 56, // Match standard input height roughly
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                color: AppColors.cardDark,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today,
                                      size: 20, color: AppColors.primary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                         Text(loc.translate('date_label'),
                                            style: TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 10)),
                                        Text(
                                            DateFormat('MMM dd')
                                                .format(_selectedDate),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Note Input (Full Width)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardDark,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.edit,
                              size: 20, color: AppColors.textSecondary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _noteController,
                              decoration: InputDecoration(
                                hintText: loc.translate('add_description'),
                                border: InputBorder.none,

                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bottom Section (Keypad + Button)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildKeypad(),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: SwipeButton(
                  label: loc.translate('swipe_to_save'),
                  onSwipe: () {
                    final amount = double.tryParse(_amount) ?? 0.0;

                    if (amount > 0 && _selectedCategory != null) {
                      final note = _noteController.text.trim();
                      final tx = Transaction(
                        title: note.isNotEmpty ? note : _selectedCategory!,
                        category: _selectedCategory!,
                        amount: amount,
                        date: _selectedDate,
                        isIncome: _isIncome,
                        budgetType: _budgetType,
                      );

                      context.read<BudgetCubit>().addTransaction(tx);
                    }
                    Navigator.pop(context);
                  },

                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBucketToggle(AppLocalizations loc) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildBucketOption(
              'essential', loc.translate('essential'), _budgetType == 'essential'),
          _buildBucketOption(
              'lifestyle', loc.translate('lifestyle'), _budgetType == 'lifestyle'),
        ],
      ),
    );
  }

  Widget _buildBucketOption(String type, String label, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _budgetType = type;
            _selectedCategory = type == 'essential'
                ? _essentialCategories.first['label']
                : _lifestyleCategories.first['label'];
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.white70,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionTypeToggle(AppLocalizations loc) {

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => _onTypeToggle(false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !_isIncome ? AppColors.error : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    loc.translate('expenses'),
                    style: TextStyle(
                      color:
                          !_isIncome ? Colors.white : AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _onTypeToggle(true),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _isIncome ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    loc.translate('income'),
                    style: TextStyle(
                      color:
                          _isIncome ? Colors.black : AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKey('1'),
            _buildKey('2'),
            _buildKey('3'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKey('4'),
            _buildKey('5'),
            _buildKey('6'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKey('7'),
            _buildKey('8'),
            _buildKey('9'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKey('.'),
            _buildKey('0'),
            _buildKey('backspace', icon: Icons.backspace),
          ],
        ),
      ],
    );
  }

  Widget _buildKey(String value, {IconData? icon}) {
    return InkWell(
      onTap: () => _onKeyPress(value),
      borderRadius: BorderRadius.circular(40),
      child: Container(
        width: 80,
        height: 60,
        alignment: Alignment.center,
        child: icon != null
            ? Icon(icon, size: 24)
            : Text(value,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold)),
      ),
    );
  }
}