// lib/presentation/pages/settings/settings_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/reminder/reminder_bloc.dart';
import '../../bloc/reminder/reminder_event.dart';
import '../../bloc/reminder/reminder_state.dart';
import '../../bloc/task/task_bloc.dart';
import '../../bloc/task/task_event.dart';
import '../../bloc/task/task_state.dart';
import '../../bloc/theme/theme_bloc.dart';
import '../../bloc/theme/theme_event.dart';
import '../../bloc/theme/theme_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Paramètres',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Notifications ──────────────────────────────────────────────
          _SectionHeader(label: 'Notifications'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              BlocBuilder<ReminderBloc, ReminderState>(
                builder: (context, state) {
                  final isGranted = state is NotificationPermissionGranted;
                  final isDenied = state is NotificationPermissionDenied;
                  return ListTile(
                    leading: Icon(
                      Icons.notifications_outlined,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Autorisation notifications'),
                    subtitle: Text(
                      isDenied
                          ? 'Non autorisées — appuyez pour demander'
                          : isGranted
                          ? 'Autorisées'
                          : 'Appuyez pour vérifier',
                      style: TextStyle(
                        color: isDenied
                            ? colorScheme.error
                            : colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                    trailing: isDenied
                        ? Icon(Icons.warning_amber_rounded,
                        color: colorScheme.error)
                        : isGranted
                        ? const Icon(Icons.check_circle_rounded,
                        color: Colors.green)
                        : const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      context.read<ReminderBloc>().add(
                        const RequestNotificationPermissionEvent(),
                      );
                    },
                  );
                },
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: Icon(
                  Icons.notifications_off_outlined,
                  color: colorScheme.error,
                ),
                title: const Text('Annuler tous les rappels'),
                subtitle: Text(
                  'Supprime toutes les notifications planifiées',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _confirmCancelAllReminders(context),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Données ────────────────────────────────────────────────────
          _SectionHeader(label: 'Données'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              ListTile(
                leading: Icon(
                  Icons.refresh_rounded,
                  color: colorScheme.primary,
                ),
                title: const Text('Actualiser les tâches'),
                subtitle: Text(
                  'Recharge toutes les tâches depuis la base locale',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  context.read<TaskBloc>().add(const LoadAllTasksEvent());
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tâches actualisées'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: Icon(
                  Icons.delete_sweep_outlined,
                  color: colorScheme.error,
                ),
                title: const Text(
                  'Effacer toutes les tâches',
                  style: TextStyle(color: Colors.red),
                ),
                subtitle: Text(
                  'Action irréversible',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _confirmClearAllTasks(context),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ── Apparence ──────────────────────────────────────────────────
          _SectionHeader(label: 'Apparence'),
          const SizedBox(height: 8),
          BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return _SettingsCard(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.brightness_6_outlined,
                      color: colorScheme.primary,
                    ),
                    title: const Text('Thème'),
                    subtitle: Text(
                      themeState.themeMode == ThemeMode.light
                          ? 'Mode clair'
                          : themeState.themeMode == ThemeMode.dark
                          ? 'Mode sombre'
                          : 'Suit le thème du système',
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded),
                          label: Text('Clair'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded),
                          label: Text('Système'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded),
                          label: Text('Sombre'),
                        ),
                      ],
                      selected: {themeState.themeMode},
                      onSelectionChanged: (selected) {
                        context.read<ThemeBloc>().add(
                          ChangeThemeEvent(selected.first),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 24),

          // ── À propos ───────────────────────────────────────────────────
          _SectionHeader(label: 'À propos'),
          const SizedBox(height: 8),
          _SettingsCard(
            children: [
              ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/taskflow_icon.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),

                title: const Text(
                  'TaskFlow',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: Icon(
                  Icons.info_outline_rounded,
                  color: colorScheme.primary,
                ),
                title: const Text('Architecture'),
                subtitle: Text(
                  'Clean Architecture · BLoC · Isar',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
              const Divider(height: 1, indent: 56),
              ListTile(
                leading: const Icon(
                  Icons.flutter_dash_rounded,
                  color: Color(0xFF54C5F8),
                ),
                title: const Text('Construit avec Flutter'),
                subtitle: Text(
                  'SDK ≥ 3.0.0',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _confirmCancelAllReminders(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Annuler tous les rappels'),
        content: const Text(
          'Voulez-vous vraiment annuler toutes les notifications planifiées ?',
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Tous les rappels ont été annulés'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Annuler tous'),
          ),
        ],
      ),
    );
  }

  void _confirmClearAllTasks(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('Effacer toutes les tâches'),
        content: const Text(
          'Cette action supprimera définitivement toutes vos tâches. '
              'Elle est irréversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.of(ctx).pop();
              final taskState = context.read<TaskBloc>().state;
              if (taskState is TaskLoaded) {
                for (final task in taskState.tasks) {
                  context.read<TaskBloc>().add(DeleteTaskEvent(task.id));
                }
              }
            },
            child: const Text('Tout effacer'),
          ),
        ],
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        color: Theme.of(context).colorScheme.primary,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: colorScheme.outlineVariant.withOpacity(0.4),
        ),
      ),
      child: Column(children: children),
    );
  }
}