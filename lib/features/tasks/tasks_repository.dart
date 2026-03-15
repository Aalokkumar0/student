import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'task_model.dart';
import '../auth/auth_repository.dart';

final tasksRepositoryProvider = Provider<TasksRepository>((ref) {
  final user = ref.watch(authRepositoryProvider).currentUser;
  return TasksRepository(FirebaseFirestore.instance, user?.uid);
});

class TasksRepository {
  final FirebaseFirestore _firestore;
  final String? _userId;

  TasksRepository(this._firestore, this._userId);

  CollectionReference get _tasksRef {
    if (_userId == null) throw Exception('User not logged in');
    return _firestore.collection('users').doc(_userId).collection('tasks');
  }

  Stream<List<TaskModel>> getTasks() {
    if (_userId == null) return Stream.value([]);
    return _tasksRef.orderBy('dueDate').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList();
    });
  }

  Future<void> addTask(TaskModel task) async {
    await _tasksRef.add(task.toMap());
  }

  Future<void> updateTask(TaskModel task) async {
    await _tasksRef.doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String taskId) async {
    await _tasksRef.doc(taskId).delete();
  }

  Future<void> toggleTaskCompletion(TaskModel task) async {
    await _tasksRef.doc(task.id).update({'isCompleted': !task.isCompleted});
  }
}
