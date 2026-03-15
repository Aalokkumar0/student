import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neumorphic_container.dart';
import 'expense_model.dart';
import 'finance_controller.dart';
import '../../features/auth/auth_repository.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expensesAsync = ref.watch(expensesProvider);
    final user = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      backgroundColor: AppColors.backgroundStart,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryAccent,
        onPressed: () => _showAddExpenseDialog(context, ref, user?.uid ?? ''),
        child: const Icon(Icons.add, color: AppColors.cardSurface),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My Wallet',
                    style: GoogleFonts.outfit(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  NeumorphicContainer(
                    padding: const EdgeInsets.all(10),
                    borderRadius: 12,
                    child: const Icon(
                      Icons.calendar_today,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: expensesAsync.when(
                data: (expenses) {
                  final totalSpent = expenses.fold(
                    0.0,
                    (sum, item) => sum + item.amount,
                  );

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Balance / Total Spent Card
                        NeumorphicContainer(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          borderRadius: 20,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Spent (This Month)',
                                style: GoogleFonts.outfit(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '\$${totalSpent.toStringAsFixed(2)}',
                                style: GoogleFonts.outfit(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ).animate().scale(),

                        const SizedBox(height: 24),

                        // Chart
                        if (expenses.isNotEmpty)
                          SizedBox(
                            height: 200,
                            child: _SpendingChart(expenses: expenses),
                          ).animate().fadeIn(delay: 200.ms),

                        const SizedBox(height: 24),
                        Text(
                          'Recent Transactions',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),

                        if (expenses.isEmpty)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32.0),
                              child: Text(
                                'No expenses yet.',
                                style: GoogleFonts.outfit(
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ),
                          ),

                        ...expenses.map(
                          (expense) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: NeumorphicContainer(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: const BoxDecoration(
                                      color: AppColors.backgroundStart,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _getCategoryIcon(expense.category),
                                      color: AppColors.primaryAccent,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          expense.title,
                                          style: GoogleFonts.outfit(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          DateFormat(
                                            'MMM d, y',
                                          ).format(expense.date),
                                          style: GoogleFonts.outfit(
                                            fontSize: 12,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '-\$${expense.amount.toStringAsFixed(2)}',
                                    style: GoogleFonts.outfit(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 80), // Fab space
                      ],
                    ),
                  );
                },
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryAccent,
                  ),
                ),
                error: (e, st) => Center(child: Text('Error: $e')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Icons.fastfood;
      case ExpenseCategory.transport:
        return Icons.directions_bus;
      case ExpenseCategory.entertainment:
        return Icons.movie;
      case ExpenseCategory.study:
        return Icons.book;
      case ExpenseCategory.other:
        return Icons.category;
    }
  }

  void _showAddExpenseDialog(
    BuildContext context,
    WidgetRef ref,
    String userId,
  ) {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    ExpenseCategory selectedCategory = ExpenseCategory.food;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppColors.cardSurface,
          title: Text(
            'Add Expense',
            style: GoogleFonts.outfit(color: AppColors.textPrimary),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Title',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.textMuted),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                style: const TextStyle(color: AppColors.textPrimary),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  hintText: 'Amount',
                  hintStyle: TextStyle(color: AppColors.textMuted),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.textMuted),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButton<ExpenseCategory>(
                value: selectedCategory,
                dropdownColor: AppColors.cardSurface,
                style: GoogleFonts.outfit(color: AppColors.textPrimary),
                onChanged: (val) {
                  if (val != null) setState(() => selectedCategory = val);
                },
                items: ExpenseCategory.values
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(e.name.toUpperCase()),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (titleController.text.isNotEmpty &&
                    amountController.text.isNotEmpty) {
                  final amount = double.tryParse(amountController.text) ?? 0.0;
                  final expense = ExpenseModel(
                    id: const Uuid().v4(),
                    title: titleController.text,
                    amount: amount,
                    date: DateTime.now(),
                    category: selectedCategory,
                    userId: userId,
                  );
                  ref
                      .read(financeControllerProvider.notifier)
                      .addExpense(expense);
                  Navigator.pop(context);
                }
              },
              child: const Text(
                'Add',
                style: TextStyle(color: AppColors.primaryAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpendingChart extends StatelessWidget {
  final List<ExpenseModel> expenses;

  const _SpendingChart({required this.expenses});

  @override
  Widget build(BuildContext context) {
    // Aggregate by category
    final Map<ExpenseCategory, double> data = {};
    for (var e in expenses) {
      data[e.category] = (data[e.category] ?? 0) + e.amount;
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: data.entries.map((e) {
          final isLarge =
              e.key == ExpenseCategory.food; // Simple highlight logic
          return PieChartSectionData(
            color: _getCategoryColor(e.key),
            value: e.value,
            title: '',
            radius: isLarge ? 60 : 50,
            badgeWidget: Text(
              e.key.name[0].toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            badgePositionPercentageOffset: .98,
          );
        }).toList(),
      ),
    );
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.food:
        return Colors.orange;
      case ExpenseCategory.transport:
        return Colors.blue;
      case ExpenseCategory.entertainment:
        return Colors.purple;
      case ExpenseCategory.study:
        return Colors.teal;
      case ExpenseCategory.other:
        return Colors.grey;
    }
  }
}
