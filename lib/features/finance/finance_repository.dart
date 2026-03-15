import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'expense_model.dart';
import '../auth/auth_repository.dart';

final financeRepositoryProvider = Provider<FinanceRepository>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  return FinanceRepository(FirebaseFirestore.instance, user?.uid);
});

class FinanceRepository {
  final FirebaseFirestore _firestore;
  final String? _userId;

  FinanceRepository(this._firestore, this._userId);

  CollectionReference get _expensesRef {
    if (_userId == null) throw Exception('User not logged in');
    return _firestore.collection('users').doc(_userId).collection('expenses');
  }

  Stream<List<ExpenseModel>> getExpenses() {
    if (_userId == null) return Stream.value([]);
    return _expensesRef.orderBy('date', descending: true).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .map((doc) => ExpenseModel.fromFirestore(doc))
          .toList();
    });
  }

  Future<void> addExpense(ExpenseModel expense) async {
    await _expensesRef.add(expense.toMap());
  }

  Future<void> deleteExpense(String expenseId) async {
    await _expensesRef.doc(expenseId).delete();
  }
}
