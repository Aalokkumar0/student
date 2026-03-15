import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/neumorphic_container.dart';
import 'task_model.dart';
import 'tasks_controller.dart';
import '../../features/auth/auth_repository.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(tasksProvider);
    final user = ref.watch(authRepositoryProvider).currentUser;

    return Scaffold(
      backgroundColor: AppColors.backgroundStart,
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryAccent,
        onPressed: () => _showAddTaskDialog(context, ref, user?.uid ?? ''),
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
                    'My Tasks',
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
                      Icons.filter_list,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: tasksAsync.when(
                data: (tasks) {
                  if (tasks.isEmpty) {
                    return Center(
                      child: Text(
                        'No tasks yet. Add one!',
                        style: GoogleFonts.outfit(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ).animate().fadeIn();
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return Dismissible(
                            key: Key(task.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              color: AppColors.error,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                              ),
                            ),
                            onDismissed: (_) {
                              ref
                                  .read(tasksControllerProvider.notifier)
                                  .deleteTask(task.id);
                            },
                            child: _TaskItem(task: task),
                          )
                          .animate()
                          .fadeIn(delay: (50 * index).ms)
                          .slideY(begin: 0.2);
                    },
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

  void _showAddTaskDialog(BuildContext context, WidgetRef ref, String userId) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        title: Text(
          'New Task',
          style: GoogleFonts.outfit(color: AppColors.textPrimary),
        ),
        content: TextField(
          controller: titleController,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Task Title',
            hintStyle: TextStyle(color: AppColors.textMuted),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.textMuted),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.primaryAccent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                final task = TaskModel(
                  id: const Uuid().v4(),
                  // Client side ID generation or let server do it? Repository handles it? Repository .add uses auto-id.
                  // But TaskModel needs ID. So using uuid is fine or empty string and let repo fix it?
                  // Repo uses .add(task.toMap()), Firestore generates ID.
                  // BUT TaskModel fromMap reads doc.id.
                  // So when adding, ID can be empty string or anything.
                  title: titleController.text,
                  description: '',
                  dueDate: DateTime.now(),
                  priority: TaskPriority.medium,
                  category: TaskCategory.personal,
                  userId: userId,
                  createdAt: DateTime.now(),
                  // id: '', // Firestore will assign, but for local model before write?
                );
                ref.read(tasksControllerProvider.notifier).addTask(task);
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
    );
  }
}

class _TaskItem extends ConsumerWidget {
  final TaskModel task;
  const _TaskItem({required this.task});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: NeumorphicContainer(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                ref
                    .read(tasksControllerProvider.notifier)
                    .toggleTaskCompletion(task);
              },
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primaryAccent, width: 2),
                  color: task.isCompleted
                      ? AppColors.primaryAccent
                      : Colors.transparent,
                ),
                child: task.isCompleted
                    ? const Icon(
                        Icons.check,
                        size: 16,
                        color: AppColors.cardSurface,
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      color: AppColors.textPrimary,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                      decorationColor: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    DateFormat('MMM d').format(task.dueDate),
                    style: GoogleFonts.outfit(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _getPriorityColor(task.priority),
                boxShadow: [
                  BoxShadow(
                    color: _getPriorityColor(
                      task.priority,
                    ).withValues(alpha: 0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.error;
      case TaskPriority.medium:
        return Colors.amber;
      case TaskPriority.low:
        return AppColors.success;
    }
  }
}
