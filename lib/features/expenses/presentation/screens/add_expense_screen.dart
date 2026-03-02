import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../config/themes/app_colors.dart';
import '../../domain/entities/expense_category_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../bloc/expense_bloc.dart';
import '../bloc/expense_event.dart';
import '../bloc/expense_state.dart';

class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  bool _isIncome = false;
  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  String? _selectedCategoryId;
  String _paymentMode = 'cash';
  DateTime _selectedDate = DateTime.now();

  final _paymentModes = [
    {'key': 'cash', 'label': 'Cash', 'icon': '💵'},
    {'key': 'upi', 'label': 'UPI', 'icon': '📱'},
    {'key': 'card', 'label': 'Card', 'icon': '💳'},
    {'key': 'bank_transfer', 'label': 'Bank', 'icon': '🏦'},
    {'key': 'wallet', 'label': 'Wallet', 'icon': '👛'},
  ];

  @override
  void initState() {
    super.initState();
    context.read<ExpenseBloc>().add(const LoadCategories());
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocListener<ExpenseBloc, ExpenseState>(
      listener: (context, state) {
        if (state is ExpenseLoading) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (_) => Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const CircularProgressIndicator(
                  color: AppColors.expenseColor,
                ),
              ),
            ),
          );
        } else if (state is TransactionAdded) {
          // Dismiss loading dialog if showing
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Transaction added! ✨',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
          context.pop();
        } else if (state is ExpenseError) {
          // Dismiss loading dialog if showing
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [const Color(0xFF0F0B1A), const Color(0xFF151028)]
                  : [const Color(0xFFF6F4FF), const Color(0xFFFFF6EC)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  // ── Back + Title
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: Icon(
                          Icons.arrow_back_ios_rounded,
                          size: 20,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Add Transaction',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : AppColors.lightTextPrimary,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: 20),

                  // ── Type Toggle
                  _buildTypeToggle(isDark)
                      .animate()
                      .fadeIn(duration: 300.ms, delay: 100.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 28),

                  // ── Amount Input
                  _buildAmountInput(isDark)
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 200.ms)
                      .scale(
                        begin: const Offset(0.95, 0.95),
                        end: const Offset(1, 1),
                      ),
                  const SizedBox(height: 24),

                  // ── Title
                  _buildTextField(
                        controller: _titleController,
                        label: 'Title',
                        hint: 'e.g. Coffee, Salary, Groceries',
                        icon: Iconsax.text,
                        isDark: isDark,
                      )
                      .animate()
                      .fadeIn(duration: 300.ms, delay: 300.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 20),

                  // ── Categories
                  Text(
                    'Category',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ).animate().fadeIn(duration: 300.ms, delay: 350.ms),
                  const SizedBox(height: 10),
                  _buildCategoryGrid(
                    isDark,
                  ).animate().fadeIn(duration: 300.ms, delay: 400.ms),
                  const SizedBox(height: 20),

                  // ── Payment Mode
                  Text(
                    'Payment Mode',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ).animate().fadeIn(duration: 300.ms, delay: 450.ms),
                  const SizedBox(height: 10),
                  _buildPaymentChips(
                    isDark,
                  ).animate().fadeIn(duration: 300.ms, delay: 500.ms),
                  const SizedBox(height: 20),

                  // ── Date Picker
                  _buildDatePicker(isDark)
                      .animate()
                      .fadeIn(duration: 300.ms, delay: 550.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 20),

                  // ── Note
                  _buildTextField(
                        controller: _noteController,
                        label: 'Note (optional)',
                        hint: 'Add a note...',
                        icon: Iconsax.note_1,
                        isDark: isDark,
                        maxLines: 3,
                      )
                      .animate()
                      .fadeIn(duration: 300.ms, delay: 600.ms)
                      .slideY(begin: 0.05, end: 0),
                  const SizedBox(height: 28),

                  // ── Save Button
                  _buildSaveButton(isDark)
                      .animate()
                      .fadeIn(duration: 400.ms, delay: 700.ms)
                      .slideY(begin: 0.1, end: 0),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeToggle(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurfaceVariant.withValues(alpha: 0.6)
            : AppColors.grey200.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(child: _typeButton('Expense', false, isDark)),
          Expanded(child: _typeButton('Income', true, isDark)),
        ],
      ),
    );
  }

  Widget _typeButton(String label, bool isIncome, bool isDark) {
    final isSelected = _isIncome == isIncome;
    final color = isIncome ? AppColors.success : AppColors.error;

    return GestureDetector(
      onTap: () => setState(() => _isIncome = isIncome),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isSelected
                ? Colors.white
                : (isDark ? AppColors.grey400 : AppColors.grey600),
          ),
        ),
      ),
    );
  }

  Widget _buildAmountInput(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkCard.withValues(alpha: 0.7)
            : AppColors.lightCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: (_isIncome ? AppColors.success : AppColors.error).withValues(
            alpha: 0.3,
          ),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (_isIncome ? AppColors.success : AppColors.error).withValues(
              alpha: 0.08,
            ),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            _isIncome ? 'Income Amount' : 'Expense Amount',
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.grey500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Rs',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    color: _isIncome ? AppColors.success : AppColors.error,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              SizedBox(
                width: 200,
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 44,
                    fontWeight: FontWeight.w900,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                    letterSpacing: -2,
                  ),
                  decoration: InputDecoration(
                    hintText: '0',
                    hintStyle: GoogleFonts.poppins(
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      color: AppColors.grey300,
                      letterSpacing: -2,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkCard.withValues(alpha: 0.7)
                : AppColors.lightCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.darkDivider : AppColors.grey200,
              width: 0.5,
            ),
          ),
          child: TextField(
            controller: controller,
            maxLines: maxLines,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.grey400,
              ),
              prefixIcon: Icon(icon, size: 20, color: AppColors.grey500),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryGrid(bool isDark) {
    return BlocBuilder<ExpenseBloc, ExpenseState>(
      buildWhen: (prev, curr) => curr is ExpenseLoaded,
      builder: (context, state) {
        List<ExpenseCategoryEntity> categories = [];
        if (state is ExpenseLoaded) {
          categories = state.categories
              .where((c) => c.isIncome == _isIncome)
              .toList();
        }

        if (categories.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Loading categories...',
                style: GoogleFonts.poppins(color: AppColors.grey500),
              ),
            ),
          );
        }

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: categories.map((cat) {
            final isSelected = _selectedCategoryId == cat.id;
            final catColor = _parseColor(cat.color);

            return GestureDetector(
              onTap: () => setState(() => _selectedCategoryId = cat.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: (MediaQuery.of(context).size.width - 78) / 3,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? catColor.withValues(alpha: isDark ? 0.3 : 0.15)
                      : (isDark
                            ? AppColors.darkCard.withValues(alpha: 0.7)
                            : AppColors.lightCard),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? catColor
                        : (isDark ? AppColors.darkDivider : AppColors.grey200),
                    width: isSelected ? 2 : 0.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: catColor.withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  children: [
                    Text(cat.icon, style: const TextStyle(fontSize: 26)),
                    const SizedBox(height: 6),
                    Text(
                      cat.name,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildPaymentChips(bool isDark) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _paymentModes.map((mode) {
        final isSelected = _paymentMode == mode['key'];
        return GestureDetector(
          onTap: () => setState(() => _paymentMode = mode['key']!),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.expenseColor.withValues(
                      alpha: isDark ? 0.3 : 0.15,
                    )
                  : (isDark
                        ? AppColors.darkCard.withValues(alpha: 0.7)
                        : AppColors.lightCard),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppColors.expenseColor
                    : (isDark ? AppColors.darkDivider : AppColors.grey200),
                width: isSelected ? 1.5 : 0.5,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(mode['icon']!, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  mode['label']!,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? AppColors.expenseColor
                        : (isDark ? AppColors.grey400 : AppColors.grey600),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDatePicker(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime(2024),
              lastDate: DateTime.now(),
            );
            if (picked != null) setState(() => _selectedDate = picked);
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkCard.withValues(alpha: 0.7)
                  : AppColors.lightCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.darkDivider : AppColors.grey200,
                width: 0.5,
              ),
            ),
            child: Row(
              children: [
                Icon(Iconsax.calendar_1, size: 20, color: AppColors.grey500),
                const SizedBox(width: 12),
                Text(
                  DateFormat('dd MMM yyyy').format(_selectedDate),
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(bool isDark) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _onSave,
        style: ElevatedButton.styleFrom(
          backgroundColor: _isIncome
              ? AppColors.success
              : AppColors.expenseColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 0,
        ),
        child: Text(
          _isIncome ? 'ADD INCOME' : 'ADD EXPENSE',
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  void _onSave() {
    final amountText = _amountController.text.trim();
    if (amountText.isEmpty || double.tryParse(amountText) == null) {
      _showError('Please enter a valid amount');
      return;
    }
    if (_titleController.text.trim().isEmpty) {
      _showError('Please enter a title');
      return;
    }
    if (_selectedCategoryId == null) {
      _showError('Please select a category');
      return;
    }

    final userId = Supabase.instance.client.auth.currentUser!.id;
    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';

    context.read<ExpenseBloc>().add(
      AddTransaction(
        TransactionEntity(
          id: '',
          userId: userId,
          categoryId: _selectedCategoryId,
          title: _titleController.text.trim(),
          amount: double.parse(amountText),
          type: _isIncome ? 'income' : 'expense',
          paymentMode: _paymentMode,
          transactionDate: _selectedDate,
          transactionTime: timeStr,
          note: _noteController.text.trim().isEmpty
              ? null
              : _noteController.text.trim(),
          createdAt: now,
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
        ),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Color _parseColor(String? hex) {
    if (hex == null || hex.isEmpty) return AppColors.grey500;
    try {
      return Color(int.parse(hex.replaceFirst('#', '0xFF')));
    } catch (_) {
      return AppColors.grey500;
    }
  }
}
