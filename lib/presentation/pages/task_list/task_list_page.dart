// lib/presentation/pages/task_list/task_list_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/enums/priority.dart';
import '../../bloc/task/task_bloc.dart';
import '../../bloc/task/task_event.dart';
import '../../bloc/task/task_state.dart';
import '../../bloc/category/category_bloc.dart';
import '../../bloc/category/category_state.dart';
import '../../widgets/task_card.dart';
import '../../widgets/category_chip.dart';
import '../../widgets/priority_badge.dart';
import '../task_create/task_create_page.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _selectedCategoryId;
  Priority? _selectedPriority;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  bool _showSearch = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: _showSearch
            ? TextField(
          controller: _searchController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Rechercher une tâche...',
            border: InputBorder.none,
            hintStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          style: Theme.of(context).textTheme.bodyLarge,
          onChanged: (v) => setState(() => _searchQuery = v),
        )
            : const Text(
          'Mes tâches',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(_showSearch ? Icons.close_rounded : Icons.search_rounded),
            onPressed: () {
              setState(() {
                _showSearch = !_showSearch;
                if (!_showSearch) {
                  _searchQuery = '';
                  _searchController.clear();
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => _showFilterSheet(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Toutes'),
            Tab(text: 'En cours'),
            Tab(text: 'Terminées'),
          ],
        ),
      ),

      body: Column(
        children: [
          // ── Category filter ─────────────────────────────────────────
          BlocBuilder<CategoryBloc, CategoryState>(
            builder: (context, state) {
              if (state is! CategoryLoaded || state.categories.isEmpty) {
                return const SizedBox.shrink();
              }

              return SizedBox(
                height: 56,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 10),
                  itemCount: state.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final category = state.categories[index];
                    return CategoryChip(
                      category: category,
                      isSelected: _selectedCategoryId == category.id,
                      onTap: () {
                        setState(() {
                          _selectedCategoryId =
                          _selectedCategoryId == category.id
                              ? null
                              : category.id;
                        });
                      },
                    );
                  },
                ),
              );
            },
          ),

          // ── Task list ───────────────────────────────────────────────
          Expanded(
            child: BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                if (state is TaskLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is TaskError) {
                  return _buildError(context, state.message);
                }

                if (state is TaskLoaded) {
                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _buildTaskList(
                        context,
                        state,
                        filter: _TaskFilter.all,
                      ),
                      _buildTaskList(
                        context,
                        state,
                        filter: _TaskFilter.pending,
                      ),
                      _buildTaskList(
                        context,
                        state,
                        filter: _TaskFilter.completed,
                      ),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const TaskCreatePage()),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('Nouvelle tâche'),
      ),
    );
  }

  Widget _buildTaskList(
      BuildContext context,
      TaskLoaded state, {
        required _TaskFilter filter,
      }) {
    var tasks = state.tasks.where((t) {
      // Tab filter
      if (filter == _TaskFilter.pending && t.isCompleted) return false;
      if (filter == _TaskFilter.completed && !t.isCompleted) return false;

      // Category filter
      if (_selectedCategoryId != null &&
          t.categoryId != _selectedCategoryId) return false;

      // Priority filter
      if (_selectedPriority != null && t.priority != _selectedPriority) {
        return false;
      }

      // Search filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        return t.title.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q);
      }

      return true;
    }).toList();

    // Sort: incomplete first, then by due date
    tasks.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      return a.dueDate.compareTo(b.dueDate);
    });

    if (tasks.isEmpty) {
      return _buildEmptyState(context, filter);
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<TaskBloc>().add(const LoadAllTasksEvent());
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: tasks.length,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: TaskCard(task: tasks[index]),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, _TaskFilter filter) {
    final colorScheme = Theme.of(context).colorScheme;

    final config = switch (filter) {
      _TaskFilter.all => (
      icon: Icons.task_alt_rounded,
      message: 'Aucune tâche trouvée',
      sub: 'Créez votre première tâche !',
      ),
      _TaskFilter.pending => (
      icon: Icons.check_circle_outline_rounded,
      message: 'Tout est terminé !',
      sub: 'Vous avez accompli toutes vos tâches.',
      ),
      _TaskFilter.completed => (
      icon: Icons.hourglass_empty_rounded,
      message: 'Aucune tâche terminée',
      sub: 'Commencez à cocher vos tâches !',
      ),
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            config.icon,
            size: 64,
            color: colorScheme.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            config.message,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            config.sub,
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
          Icon(Icons.error_outline_rounded,
              size: 48, color: colorScheme.error),
          const SizedBox(height: 12),
          Text(
            message,
            style: TextStyle(color: colorScheme.error),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              context.read<TaskBloc>().add(const LoadAllTasksEvent());
            },
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Filtrer par priorité',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),

              Wrap(
                spacing: 10,
                children: [
                  FilterChip(
                    label: const Text('Toutes'),
                    selected: _selectedPriority == null,
                    onSelected: (_) {
                      setSheetState(() => _selectedPriority = null);
                      setState(() => _selectedPriority = null);
                    },
                  ),
                  ...Priority.values.map((p) => FilterChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PriorityBadge(
                            priority: p, showLabel: false),
                        const SizedBox(width: 6),
                        Text(_priorityLabel(p)),
                      ],
                    ),
                    selected: _selectedPriority == p,
                    onSelected: (_) {
                      setSheetState(() => _selectedPriority = p);
                      setState(() => _selectedPriority = p);
                    },
                  )),
                ],
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Appliquer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _priorityLabel(Priority p) {
    switch (p) {
      case Priority.high:
        return 'Haute';
      case Priority.normal:
        return 'Normale';
      case Priority.low:
        return 'Basse';
    }
  }
}

enum _TaskFilter { all, pending, completed }