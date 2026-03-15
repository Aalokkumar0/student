import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'expense_model.dart';
import 'finance_repository.dart';

final expensesProvider = StreamProvider<List<ExpenseModel>>((ref) {
  final repository = ref.watch(financeRepositoryProvider);
  return repository.getExpenses();
});

final financeControllerProvider =
    AsyncNotifierProvider<FinanceController, void>(() {
      return FinanceController();
    });

class FinanceController extends AsyncNotifier<void> {
  late final FinanceRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.read(financeRepositoryProvider);
  }

  Future<void> addExpense(ExpenseModel expense) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.addExpense(expense));
  }

  Future<void> deleteExpense(String expenseId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.deleteExpense(expenseId));
  }
}
