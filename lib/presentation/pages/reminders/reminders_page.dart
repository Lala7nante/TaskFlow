// lib/presentation/pages/reminders/reminders_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/reminder/reminder_bloc.dart';
import '../../bloc/reminder/reminder_event.dart';
import '../../bloc/reminder/reminder_state.dart';
import '../../bloc/task/task_bloc.dart';
import '../../bloc/task/task_state.dart';
import '../../widgets/reminder_tile.dart';
import '../../../domain/entities/reminder.dart';
import '../../../domain/enums/reminder_type.dart';
import 'package:uuid/uuid.dart';

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Rappels',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_off_outlined),
            tooltip: 'Tout annuler',
            onPressed: () => _confirmCancelAll(context),
          ),
        ],
      ),
      body: BlocBuilder<ReminderBloc, ReminderState>(
        builder: (context, reminderState) {
          if (reminderState is ReminderLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (reminderState is ReminderError) {
            return _buildError(context, reminderState.message);
          }

          if (reminderState is NotificationPermissionDenied) {
            return _buildPermissionDenied(context);
          }

          return BlocBuilder<TaskBloc, TaskState>(
            builder: (context, taskState) {
              if (taskState is! TaskLoaded) {
                return const Center(child: CircularProgressIndicator());
              }

              // Build a map of taskId -> taskTitle for display
              final taskMap = {
                for (final t in taskState.tasks) t.id: t.title,
              };

              // Collect all reminders from tasks (placeholder list for now)
              // In a full implementation, reminders would come from a ReminderRepository
              final now = DateTime.now();
              final upcomingTasks = taskState.tasks
                  .where((t) => !t.isCompleted && t.dueDate.isAfter(now))
                  .toList()
                ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

              if (upcomingTasks.isEmpty) {
                return _buildEmptyState(context);
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Permission banner ──────────────────────────────
                  if (reminderState is NotificationPermissionDenied)
                    _PermissionBanner(
                      onRequest: () => context
                          .read<ReminderBloc>()
                          .add(const RequestNotificationPermissionEvent()),
                    ),

                  // ── Section header ─────────────────────────────────
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text(
                      'Tâches à venir',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),

                  // ── List ───────────────────────────────────────────
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80),
                      itemCount: upcomingTasks.length,
                      itemBuilder: (context, index) {
                        final task = upcomingTasks[index];
                        final reminder = Reminder(
                          id: task.id,
                          taskId: task.id,
                          reminderTime: task.dueDate,
                          type: ReminderType.notification,
                          isActive: true,
                        );
                        return ReminderTile(
                          reminder: reminder,
                          taskTitle: task.title,
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddReminderSheet(context),
        icon: const Icon(Icons.add_alert_rounded),
        label: const Text('Ajouter un rappel'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.notifications_none_rounded,
            size: 64,
            color: colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucun rappel',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Vos rappels apparaîtront ici.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.outlineVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline_rounded, size: 48, color: colorScheme.error),
          const SizedBox(height: 12),
          Text(message, style: TextStyle(color: colorScheme.error)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context
                .read<ReminderBloc>()
                .add(const RequestNotificationPermissionEvent()),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionDenied(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.notifications_off_rounded,
              size: 64,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Notifications désactivées',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Autorisez les notifications pour recevoir vos rappels de tâches.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context
                  .read<ReminderBloc>()
                  .add(const RequestNotificationPermissionEvent()),
              icon: const Icon(Icons.notifications_active_rounded),
              label: const Text('Autoriser les notifications'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmCancelAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Annuler tous les rappels'),
        content: const Text(
          'Voulez-vous vraiment annuler tous les rappels actifs ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Non'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(ctx).pop();
              context
                  .read<ReminderBloc>()
                  .add(const CancelAllRemindersEvent());
            },
            child: const Text('Tout annuler'),
          ),
        ],
      ),
    );
  }

  void _showAddReminderSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<ReminderBloc>(),
        child: const _AddReminderSheet(),
      ),
    );
  }
}

// ── Permission Banner ──────────────────────────────────────────────────────

class _PermissionBanner extends StatelessWidget {
  final VoidCallback onRequest;
  const _PermissionBanner({required this.onRequest});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded,
              color: colorScheme.onErrorContainer),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Notifications non autorisées',
              style: TextStyle(
                color: colorScheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onRequest,
            child: const Text('Autoriser'),
          ),
        ],
      ),
    );
  }
}

// ── Add Reminder Sheet ─────────────────────────────────────────────────────

class _AddReminderSheet extends StatefulWidget {
  const _AddReminderSheet();

  @override
  State<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<_AddReminderSheet> {
  DateTime _reminderDate = DateTime.now().add(const Duration(hours: 1));
  TimeOfDay _reminderTime = TimeOfDay.fromDateTime(
    DateTime.now().add(const Duration(hours: 1)),
  );
  ReminderType _type = ReminderType.notification;
  String? _selectedTaskId;

  DateTime get _combined => DateTime(
    _reminderDate.year,
    _reminderDate.month,
    _reminderDate.day,
    _reminderTime.hour,
    _reminderTime.minute,
  );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminderDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _reminderDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  void _submit() {
    if (_selectedTaskId == null) return;

    final reminder = Reminder(
      id: const Uuid().v4(),
      taskId: _selectedTaskId!,
      reminderTime: _combined,
      type: _type,
    );

    context.read<ReminderBloc>().add(ScheduleReminderEvent(reminder));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'Nouveau rappel',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),

          // ── Tâche ─────────────────────────────────────────────────
          Text(
            'Tâche',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              if (state is! TaskLoaded) return const SizedBox.shrink();
              final pending =
              state.tasks.where((t) => !t.isCompleted).toList();

              return DropdownButtonFormField<String>(
                value: _selectedTaskId,
                hint: const Text('Sélectionner une tâche'),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                items: pending
                    .map((t) => DropdownMenuItem(
                  value: t.id,
                  child: Text(
                    t.title,
                    overflow: TextOverflow.ellipsis,
                  ),
                ))
                    .toList(),
                onChanged: (v) => setState(() => _selectedTaskId = v),
              );
            },
          ),
          const SizedBox(height: 16),

          // ── Date & heure ──────────────────────────────────────────
          Text(
            'Date et heure',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _PickerTile(
                  icon: Icons.calendar_today_rounded,
                  label:
                  '${_reminderDate.day.toString().padLeft(2, '0')}/${_reminderDate.month.toString().padLeft(2, '0')}/${_reminderDate.year}',
                  onTap: _pickDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PickerTile(
                  icon: Icons.access_time_rounded,
                  label: _reminderTime.format(context),
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Type ──────────────────────────────────────────────────
          Text(
            'Type de rappel',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: ReminderType.values.map((type) {
              final config = _typeConfig(type);
              final isSelected = _type == type;
              return ChoiceChip(
                avatar: Icon(config.$2, size: 16),
                label: Text(config.$1),
                selected: isSelected,
                onSelected: (_) => setState(() => _type = type),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _selectedTaskId == null ? null : _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.add_alert_rounded),
              label: const Text('Planifier le rappel'),
            ),
          ),
        ],
      ),
    );
  }

  (String, IconData) _typeConfig(ReminderType type) {
    switch (type) {
      case ReminderType.notification:
        return ('Notification', Icons.notifications_rounded);
      case ReminderType.alarm:
        return ('Alarme', Icons.alarm_rounded);
      case ReminderType.email:
        return ('Email', Icons.email_outlined);
    }
  }
}

// ── Picker Tile ────────────────────────────────────────────────────────────

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: colorScheme.surfaceVariant.withOpacity(0.4),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorScheme.outlineVariant.withOpacity(0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}