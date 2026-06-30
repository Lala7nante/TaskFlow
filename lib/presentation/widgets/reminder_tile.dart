// lib/presentation/widgets/reminder_tile.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/reminder.dart';
import '../../domain/enums/reminder_type.dart';
import '../bloc/reminder/reminder_bloc.dart';
import '../bloc/reminder/reminder_event.dart';

class ReminderTile extends StatelessWidget {
  final Reminder reminder;
  final String? taskTitle;

  const ReminderTile({
    super.key,
    required this.reminder,
    this.taskTitle,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final config = _getTypeConfig(reminder.type);
    final isPast = reminder.reminderTime.isBefore(DateTime.now());

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: reminder.isActive && !isPast
            ? config.color.withOpacity(0.06)
            : colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: reminder.isActive && !isPast
              ? config.color.withOpacity(0.25)
              : colorScheme.outlineVariant.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: reminder.isActive && !isPast
                ? config.color.withOpacity(0.15)
                : colorScheme.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            config.icon,
            color: reminder.isActive && !isPast
                ? config.color
                : colorScheme.onSurfaceVariant,
            size: 22,
          ),
        ),

        // ── Title ───────────────────────────────────────────────────
        title: Text(
          taskTitle ?? 'Rappel de tâche',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: reminder.isActive && !isPast
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
            decoration: isPast ? TextDecoration.lineThrough : null,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),

        // ── Subtitle ────────────────────────────────────────────────
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 13,
                  color: isPast
                      ? colorScheme.error
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatDateTime(reminder.reminderTime),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: isPast
                        ? colorScheme.error
                        : colorScheme.onSurfaceVariant,
                    fontWeight: isPast
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: config.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    config.label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: config.color,
                    ),
                  ),
                ),
                if (isPast) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Expiré',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
                if (!reminder.isActive && !isPast) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Désactivé',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),

        // ── Trailing: cancel button ──────────────────────────────────
        trailing: reminder.isActive && !isPast
            ? IconButton(
          icon: Icon(
            Icons.notifications_off_outlined,
            color: colorScheme.onSurfaceVariant,
            size: 20,
          ),
          tooltip: 'Annuler le rappel',
          onPressed: () => _confirmCancel(context),
        )
            : Icon(
          Icons.notifications_off_rounded,
          color: colorScheme.outlineVariant,
          size: 20,
        ),
      ),
    );
  }

  void _confirmCancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Annuler le rappel'),
        content: const Text(
          'Voulez-vous vraiment annuler ce rappel ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Non'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              context
                  .read<ReminderBloc>()
                  .add(CancelReminderEvent(reminder.id));
            },
            child: const Text('Annuler le rappel'),
          ),
        ],
      ),
    );
  }

  _ReminderTypeConfig _getTypeConfig(ReminderType type) {
    switch (type) {
      case ReminderType.notification:
        return _ReminderTypeConfig(
          label: 'Notification',
          icon: Icons.notifications_rounded,
          color: const Color(0xFF6C63FF),
        );
      case ReminderType.alarm:
        return _ReminderTypeConfig(
          label: 'Alarme',
          icon: Icons.alarm_rounded,
          color: const Color(0xFFE53935),
        );
      case ReminderType.email:
        return _ReminderTypeConfig(
          label: 'Email',
          icon: Icons.email_outlined,
          color: const Color(0xFF1E88E5),
        );
    }
  }

  String _formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final d = DateTime(dt.year, dt.month, dt.day);

    final time =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    if (d == today) return "Aujourd'hui à $time";
    if (d == tomorrow) return 'Demain à $time';

    return '${dt.day.toString().padLeft(2, '0')}/'
        '${dt.month.toString().padLeft(2, '0')}/'
        '${dt.year} à $time';
  }
}

class _ReminderTypeConfig {
  final String label;
  final IconData icon;
  final Color color;

  const _ReminderTypeConfig({
    required this.label,
    required this.icon,
    required this.color,
  });
}