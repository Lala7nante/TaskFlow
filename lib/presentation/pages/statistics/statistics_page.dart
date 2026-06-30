import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/enums/priority.dart';
import '../../bloc/task/task_bloc.dart';
import '../../bloc/task/task_event.dart';
import '../../bloc/task/task_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_state.dart';
import '../../widgets/stat_card.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Statistiques',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TaskError) {
            return _buildError(context, state.message);
          }

          if (state is! TaskLoaded) return const SizedBox.shrink();

          final tasks = state.tasks;
          final total = tasks.length;
          final completed = tasks.where((t) => t.isCompleted).length;
          final pending = total - completed;
          final overdue = tasks
              .where((t) =>
          !t.isCompleted && t.dueDate.isBefore(DateTime.now()))
              .length;
          final completionRate =
          total > 0 ? (completed / total * 100).round() : 0;

          final highCount =
              tasks.where((t) => t.priority == Priority.high).length;
          final normalCount =
              tasks.where((t) => t.priority == Priority.normal).length;
          final lowCount =
              tasks.where((t) => t.priority == Priority.low).length;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Vue globale',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Total',
                      value: '$total',
                      icon: Icons.task_alt_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Terminées',
                      value: '$completed',
                      icon: Icons.check_circle_outline_rounded,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'En cours',
                      value: '$pending',
                      icon: Icons.pending_outlined,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'En retard',
                      value: '$overdue',
                      icon: Icons.warning_amber_rounded,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text(
                'Taux de complétion',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _CompletionRateCard(
                rate: completionRate,
                completed: completed,
                total: total,
              ),

              const SizedBox(height: 24),

              Text(
                'Répartition par priorité',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _PriorityBreakdownCard(
                total: total,
                high: highCount,
                normal: normalCount,
                low: lowCount,
              ),

              const SizedBox(height: 24),

              Text(
                'Répartition par catégorie',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              BlocBuilder<CategoryBloc, CategoryState>(
                builder: (context, catState) {
                  if (catState is! CategoryLoaded ||
                      catState.categories.isEmpty) {
                    return _buildNoCategoryMessage(context);
                  }

                  return Column(
                    children: catState.categories.map((category) {
                      final catTasks = tasks
                          .where((t) => t.categoryId == category.id)
                          .toList();
                      final catCompleted =
                          catTasks.where((t) => t.isCompleted).length;
                      final color = _hexToColor(category.colorHex);

                      return _CategoryStatRow(
                        icon: category.icon,
                        name: category.name,
                        total: catTasks.length,
                        completed: catCompleted,
                        color: color,
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNoCategoryMessage(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        'Aucune catégorie créée.',
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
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
            onPressed: () =>
                context.read<TaskBloc>().add(const LoadAllTasksEvent()),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Color _hexToColor(String hex) {
    try {
      final buffer = StringBuffer();
      if (hex.length == 6 || hex.length == 7) buffer.write('ff');
      buffer.write(hex.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }
}

class _CompletionRateCard extends StatelessWidget {
  final int rate;
  final int completed;
  final int total;

  const _CompletionRateCard({
    required this.rate,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final color = rate >= 75
        ? Colors.green
        : rate >= 40
        ? Colors.orange
        : Colors.red;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: total > 0 ? completed / total : 0,
                        strokeWidth: 8,
                        backgroundColor: colorScheme.surfaceVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: Text(
                          '$rate%',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _rateLabel(rate),
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$completed tâche${completed > 1 ? 's' : ''} terminée${completed > 1 ? 's' : ''} sur $total',
                        style:
                        Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: total > 0 ? completed / total : 0,
                backgroundColor: colorScheme.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _rateLabel(int rate) {
    if (rate == 100) return 'Parfait ! 🎉';
    if (rate >= 75) return 'Excellent travail !';
    if (rate >= 50) return 'Bon progrès';
    if (rate >= 25) return 'Continuez !';
    return 'Commencez à cocher !';
  }
}

class _PriorityBreakdownCard extends StatelessWidget {
  final int total;
  final int high;
  final int normal;
  final int low;

  const _PriorityBreakdownCard({
    required this.total,
    required this.high,
    required this.normal,
    required this.low,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _PriorityRow(
              label: 'Haute',
              count: high,
              total: total,
              color: const Color(0xFFE53935),
              icon: Icons.keyboard_double_arrow_up_rounded,
            ),
            const SizedBox(height: 14),
            _PriorityRow(
              label: 'Normale',
              count: normal,
              total: total,
              color: const Color(0xFFFB8C00),
              icon: Icons.remove_rounded,
            ),
            const SizedBox(height: 14),
            _PriorityRow(
              label: 'Basse',
              count: low,
              total: total,
              color: const Color(0xFF43A047),
              icon: Icons.keyboard_double_arrow_down_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class _PriorityRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;
  final Color color;
  final IconData icon;

  const _PriorityRow({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final percent = total > 0 ? count / total : 0.0;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              backgroundColor: color.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 28,
          child: Text(
            '$count',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

class _CategoryStatRow extends StatelessWidget {
  final String icon;
  final String name;
  final int total;
  final int completed;
  final Color color;

  const _CategoryStatRow({
    required this.icon,
    required this.name,
    required this.total,
    required this.completed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final progress = total > 0 ? completed / total : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style:
                      Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$completed/$total',
                      style:
                      Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: color.withOpacity(0.12),
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}