// lib/presentation/pages/task_detail/task_detail_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/entities/reminder.dart';
import '../../../domain/enums/reminder_type.dart';
import '../../bloc/task/task_bloc.dart';
import '../../bloc/task/task_event.dart';
import '../../bloc/task/task_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_state.dart';
import '../../bloc/reminder/reminder_bloc.dart';
import '../../bloc/reminder/reminder_event.dart';
import '../../bloc/reminder/reminder_state.dart';
import '../../widgets/priority_badge.dart';
import '../task_create/task_create_page.dart';
import 'package:uuid/uuid.dart';

class TaskDetailPage extends StatelessWidget {
  final Task task;

  const TaskDetailPage({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocListener<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskLoaded) {
          Navigator.of(context).pop();
        } else if (state is TaskError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: colorScheme.error,
            ),
          );
        }
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            // ── App Bar ────────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: 180,
              pinned: true,
              backgroundColor: task.isCompleted
                  ? Colors.green
                  : colorScheme.primary,
              foregroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: task.isCompleted
                          ? [Colors.green.shade400, Colors.green.shade700]
                          : [
                        colorScheme.primary,
                        colorScheme.primary.withOpacity(0.75),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 80, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          PriorityBadge(priority: task.priority),
                          const SizedBox(width: 8),
                          if (task.isCompleted)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle_rounded,
                                      size: 12, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text(
                                    'Terminée',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  tooltip: 'Modifier',
                  onPressed: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => TaskCreatePage(taskToEdit: task),
                      ),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded),
                  tooltip: 'Supprimer',
                  onPressed: () => _confirmDelete(context),
                ),
              ],
            ),

            // ── Body ───────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Description
                    if (task.description.isNotEmpty) ...[
                      _DetailSection(
                        icon: Icons.notes_rounded,
                        title: 'Description',
                        child: Text(
                          task.description,
                          style:
                          Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Dates
                    _DetailSection(
                      icon: Icons.info_outline_rounded,
                      title: 'Informations',
                      child: Column(
                        children: [
                          _InfoRow(
                            label: 'Échéance',
                            value: _formatDateTime(task.dueDate),
                            icon: Icons.calendar_today_rounded,
                            valueColor: _isOverdue(task)
                                ? colorScheme.error
                                : null,
                          ),
                          const SizedBox(height: 10),
                          _InfoRow(
                            label: 'Créée le',
                            value: _formatDateTime(task.createdAt),
                            icon: Icons.add_circle_outline_rounded,
                          ),
                          const SizedBox(height: 10),
                          _InfoRow(
                            label: 'Statut',
                            value: task.isCompleted
                                ? 'Terminée ✓'
                                : _isOverdue(task)
                                ? 'En retard !'
                                : 'En cours',
                            icon: Icons.flag_outlined,
                            valueColor: task.isCompleted
                                ? Colors.green
                                : _isOverdue(task)
                                ? colorScheme.error
                                : colorScheme.primary,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Catégorie
                    _DetailSection(
                      icon: Icons.category_outlined,
                      title: 'Catégorie',
                      child: BlocBuilder<CategoryBloc, CategoryState>(
                        builder: (context, state) {
                          if (state is CategoryLoaded) {
                            final cat = state.categories.firstWhere(
                                  (c) => c.id == task.categoryId,
                              orElse: () => state.categories.isNotEmpty
                                  ? state.categories.first
                                  : throw Exception('No category'),
                            );
                            return Row(
                              children: [
                                Text(
                                  cat.icon,
                                  style: const TextStyle(fontSize: 18),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  cat.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            );
                          }
                          return Text(
                            task.categoryId.isEmpty
                                ? 'Non catégorisée'
                                : task.categoryId,
                            style: TextStyle(
                                color: colorScheme.onSurfaceVariant),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Rappel
                    _DetailSection(
                      icon: Icons.notifications_outlined,
                      title: 'Ajouter un rappel',
                      child: BlocListener<ReminderBloc, ReminderState>(
                        listener: (context, state) {
                          if (state is ReminderScheduled) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Rappel programmé ✓'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else if (state is ReminderError) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(state.message),
                                backgroundColor: colorScheme.error,
                              ),
                            );
                          } else if (state is NotificationPermissionDenied) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Permission notifications refusée'),
                              ),
                            );
                          }
                        },
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _ReminderQuickButton(
                              label: '30 min avant',
                              icon: Icons.schedule_rounded,
                              onTap: () => _scheduleReminder(
                                context,
                                task.dueDate
                                    .subtract(const Duration(minutes: 30)),
                              ),
                            ),
                            _ReminderQuickButton(
                              label: '1h avant',
                              icon: Icons.alarm_rounded,
                              onTap: () => _scheduleReminder(
                                context,
                                task.dueDate
                                    .subtract(const Duration(hours: 1)),
                              ),
                            ),
                            _ReminderQuickButton(
                              label: '1 jour avant',
                              icon: Icons.today_rounded,
                              onTap: () => _scheduleReminder(
                                context,
                                task.dueDate
                                    .subtract(const Duration(days: 1)),
                              ),
                            ),
                            _ReminderQuickButton(
                              label: 'Personnalisé',
                              icon: Icons.tune_rounded,
                              onTap: () =>
                                  _pickCustomReminder(context),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Actions
                    if (!task.isCompleted)
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () {
                            context
                                .read<TaskBloc>()
                                .add(CompleteTaskEvent(task.id));
                          },
                          icon: const Icon(Icons.check_circle_rounded),
                          label: const Text('Marquer comme terminée'),
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.green,
                            minimumSize: const Size(double.infinity, 52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isOverdue(Task t) =>
      !t.isCompleted && t.dueDate.isBefore(DateTime.now());

  void _scheduleReminder(BuildContext context, DateTime time) {
    if (time.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Cette heure est déjà passée'),
        ),
      );
      return;
    }
    final reminder = Reminder(
      id: const Uuid().v4(),
      taskId: task.id,
      reminderTime: time,
      type: ReminderType.notification,
    );
    context.read<ReminderBloc>().add(ScheduleReminderEvent(reminder));
  }

  Future<void> _pickCustomReminder(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: task.dueDate.subtract(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: task.dueDate,
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
          task.dueDate.subtract(const Duration(hours: 1))),
    );
    if (time == null || !context.mounted) return;

    final reminderTime = DateTime(
        date.year, date.month, date.day, time.hour, time.minute);
    _scheduleReminder(context, reminderTime);
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Supprimer la tâche'),
        content: Text('Voulez-vous vraiment supprimer "${task.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(ctx).pop();
              context.read<TaskBloc>().add(DeleteTaskEvent(task.id));
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    final date =
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    final time =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$date à $time';
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────

class _DetailSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;

  const _DetailSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: colorScheme.primary),
              const SizedBox(width: 6),
              Text(
                title,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 15, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          '$label : ',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? colorScheme.onSurface,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _ReminderQuickButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _ReminderQuickButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: colorScheme.primaryContainer.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colorScheme.primary.withOpacity(0.25),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: colorScheme.primary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}