import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'task_model.dart';
import 'tasks_repository.dart';

final tasksProvider = StreamProvider<List<TaskModel>>((ref) {
  final repository = ref.watch(tasksRepositoryProvider);
  return repository.getTasks();
});

final tasksControllerProvider = AsyncNotifierProvider<TasksController, void>(
  () {
    return TasksController();
  },
);

class TasksController extends AsyncNotifier<void> {
  late final TasksRepository _repository;

  @override
  FutureOr<void> build() {
    _repository = ref.read(tasksRepositoryProvider);
  }

  Future<void> addTask(TaskModel task) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.addTask(task));
  }

  Future<void> updateTask(TaskModel task) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.updateTask(task));
  }

  Future<void> deleteTask(String taskId) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _repository.deleteTask(taskId));
  }

  Future<void> toggleTaskCompletion(TaskModel task) async {
    // Optimistic update could be done here, but for now strict loading state
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _repository.toggleTaskCompletion(task),
    );
  }
}
