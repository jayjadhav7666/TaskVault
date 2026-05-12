import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:taskvault/core/theme/app_theme.dart';
import 'package:taskvault/core/utils/helpers.dart';
import 'package:taskvault/data/models/task_model.dart';
import 'package:taskvault/presentation/providers/auth_provider.dart';
import 'package:taskvault/presentation/providers/task_provider.dart';
import 'package:taskvault/presentation/screens/auth/login_screen.dart';
import 'package:taskvault/presentation/screens/tasks/create_task_screen.dart';
import 'package:taskvault/presentation/widgets/filter_bar.dart';
import 'package:taskvault/presentation/widgets/stat_chip.dart';
import 'package:taskvault/presentation/widgets/task_card.dart';


class TaskHomeScreen extends StatefulWidget {
  const TaskHomeScreen({super.key});

  @override
  State<TaskHomeScreen> createState() => _TaskHomeScreenState();
}

class _TaskHomeScreenState extends State<TaskHomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      context.read<TaskProvider>().init(userId: auth.currentUser?.uid);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Sign Out',
            style: Theme.of(context).textTheme.titleLarge),
        content: Text('Are you sure you want to sign out?',
            style: Theme.of(context).textTheme.bodyMedium),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel',
                  style: TextStyle(color: AppColors.textSecondary))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Sign Out',
                  style: TextStyle(color: AppColors.error))),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().signOut();
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tasks = context.watch<TaskProvider>();
    final user = auth.currentUser;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context, user?.fullName ?? 'User', tasks),
            // Body
            Expanded(
              child: _buildBody(context, tasks),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateTaskScreen()),
        ),
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.primary,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'New Task',
          style: Theme.of(context)
              .textTheme
              .labelLarge
              ?.copyWith(color: AppColors.primary),
        ),
      ).animate().scale(delay: 500.ms, duration: 400.ms, curve: Curves.elasticOut),
    );
  }

  Widget _buildHeader(BuildContext context, String name, TaskProvider tasks) {
    final counts = tasks.statusCounts;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row
          Row(
            children: [
              // Avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accentSecondary.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: AppColors.accentSecondary.withOpacity(0.4)),
                ),
                child: Center(
                  child: Text(
                    AppHelpers.getInitials(name),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppColors.accentSecondary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, ${name.split(' ').first} 👋',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontSize: 15)),
                    Text('Here\'s your tasks overview',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                onPressed: _signOut,
                icon: const Icon(Icons.logout_rounded,
                    color: AppColors.textSecondary, size: 20),
                tooltip: 'Sign Out',
              ),
            ],
          ).animate().fadeIn(duration: 400.ms),

          const SizedBox(height: 20),

          // Title
          Text('My Tasks', style: Theme.of(context).textTheme.displayMedium)
              .animate()
              .fadeIn(delay: 100.ms, duration: 400.ms)
              .slideY(begin: 0.2, end: 0),

          const SizedBox(height: 16),

          // Stats row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                StatChip(
                  label: 'Total',
                  count: tasks.allTasks.length,
                  color: AppColors.accent,
                  icon: Icons.task_alt_rounded,
                  onTap: () => tasks.setFilterStatus(null),
                  isSelected: tasks.filterStatus == null,
                ),
                const SizedBox(width: 8),
                StatChip(
                  label: 'Pending',
                  count: counts[TaskStatus.pending] ?? 0,
                  color: AppColors.pending,
                  icon: Icons.radio_button_unchecked_rounded,
                  onTap: () => tasks.setFilterStatus(
                      tasks.filterStatus == TaskStatus.pending
                          ? null
                          : TaskStatus.pending),
                  isSelected: tasks.filterStatus == TaskStatus.pending,
                ),
                const SizedBox(width: 8),
                StatChip(
                  label: 'In Progress',
                  count: counts[TaskStatus.inProgress] ?? 0,
                  color: AppColors.inProgress,
                  icon: Icons.pending_rounded,
                  onTap: () => tasks.setFilterStatus(
                      tasks.filterStatus == TaskStatus.inProgress
                          ? null
                          : TaskStatus.inProgress),
                  isSelected: tasks.filterStatus == TaskStatus.inProgress,
                ),
                const SizedBox(width: 8),
                StatChip(
                  label: 'Done',
                  count: counts[TaskStatus.completed] ?? 0,
                  color: AppColors.completed,
                  icon: Icons.check_circle_rounded,
                  onTap: () => tasks.setFilterStatus(
                      tasks.filterStatus == TaskStatus.completed
                          ? null
                          : TaskStatus.completed),
                  isSelected: tasks.filterStatus == TaskStatus.completed,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 200.ms, duration: 400.ms),

          const SizedBox(height: 16),

          // Search & Filter bar
          FilterBar(
            controller: _searchController,
            onSearch: context.read<TaskProvider>().setSearchQuery,
            onPriorityFilter: context.read<TaskProvider>().setFilterPriority,
            selectedPriority: tasks.filterPriority,
          ).animate().fadeIn(delay: 300.ms, duration: 400.ms),

          const SizedBox(height: 16),
          const Divider(color: AppColors.divider, height: 1),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, TaskProvider tasks) {
    final user = context.watch<AuthProvider>().currentUser;
    if (tasks.state == TaskLoadState.loading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.accent),
      );
    }

    if (tasks.state == TaskLoadState.error) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded,
                color: AppColors.error, size: 48),
            const SizedBox(height: 16),
            Text('Failed to load tasks',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(tasks.errorMessage ?? '',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () {
                final auth = context.read<AuthProvider>();
                tasks.init(userId: auth.currentUser?.uid);
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final filtered = tasks.filteredTasks;

    if (filtered.isEmpty) {
      return _buildEmptyState(context, tasks);
    }

    return RefreshIndicator(
      color: AppColors.accent,
      backgroundColor: AppColors.card,
      onRefresh: () async {
        final auth = context.read<AuthProvider>();
        tasks.init(userId: auth.currentUser?.uid);
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final task = filtered[i];
          return TaskCard(
            task: task,
            isAssignee: task.assignedTo == user?.uid,
            onStatusChanged: (status) async {
              final ok = await tasks.updateTaskStatus(task, status);
              if (ok && mounted) {
                AppHelpers.showSnackBar(context, 'Status updated', isSuccess: true);
              } else if (!ok && mounted && tasks.errorMessage != null) {
                AppHelpers.showSnackBar(context, tasks.errorMessage!, isError: true);
              }
            },
            onDelete: () async {
              final ok = await tasks.deleteTask(task.id);
              if (ok && mounted) {
                AppHelpers.showSnackBar(context, 'Task deleted');
              }
            },
            onEdit: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => CreateTaskScreen(existingTask: task)),
            ),
          )
              .animate(delay: (i * 50).ms)
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.1, end: 0);
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, TaskProvider tasks) {
    final hasFilters = tasks.filterStatus != null ||
        tasks.filterPriority != null ||
        tasks.searchQuery.isNotEmpty;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.divider),
            ),
            child: Icon(
              hasFilters ? Icons.search_off_rounded : Icons.assignment_outlined,
              color: AppColors.textMuted,
              size: 36,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            hasFilters ? 'No tasks match filters' : 'No tasks yet',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            hasFilters
                ? 'Try adjusting your filters'
                : 'Tap + to create your first tasks',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (hasFilters) ...[
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: tasks.clearFilters,
              icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
              label: const Text('Clear Filters'),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.9, 0.9));
  }
}