import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:taskvault/core/theme/app_theme.dart';
import 'package:taskvault/core/utils/helpers.dart';
import 'package:taskvault/data/models/task_model.dart';


class TaskCard extends StatelessWidget {
  final TaskModel task;
  final Function(TaskStatus) onStatusChanged;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final bool isAssignee;

  const TaskCard({
    super.key,
    required this.task,
    required this.onStatusChanged,
    required this.onDelete,
    required this.onEdit,
    this.isAssignee = false,
  });

  @override
  Widget build(BuildContext context) {
    return Slidable(
      key: ValueKey(task.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.55,
        children: [
          SlidableAction(
            onPressed: (_) => onEdit(),
            backgroundColor: AppColors.accentSecondary,
            foregroundColor: Colors.white,
            icon: Icons.edit_rounded,
            label: 'Edit',
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
            ),
          ),
          SlidableAction(
            onPressed: (_) => _confirmDelete(context),
            backgroundColor: AppColors.error,
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'Delete',
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
          ),
        ],
      ),
      child: _buildCard(context),
    );
  }

  Widget _buildCard(BuildContext context) {
    final priorityColor = AppHelpers.getPriorityColor(task.priority);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            // Left priority stripe
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: priorityColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top row: title + status badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                            fontSize: 14,
                            decoration: task.status == TaskStatus.completed
                                ? TextDecoration.lineThrough
                                : null,
                            color: task.status == TaskStatus.completed
                                ? AppColors.textMuted
                                : AppColors.textPrimary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusBadge(
                        task: task,
                        onStatusChanged: onStatusChanged,
                        isAssignee: isAssignee,
                      ),
                    ],
                  ),

                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      task.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],

                  const SizedBox(height: 8),
                  // Dynamic Role Info (Assigned by / Assigned to)
                  Row(
                    children: [
                      Icon(
                        task.createdBy == task.assignedTo
                            ? Icons.person_outline_rounded
                            : (isAssignee ? Icons.person_pin_rounded : Icons.send_rounded),
                        size: 10,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        task.createdBy == task.assignedTo
                            ? 'Assigned to: You'
                            : (isAssignee
                                ? 'Assigned by: ${task.createdByName}'
                                : 'Assigned to: ${task.assignedToName}'),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 10,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Bottom row: role + priority + due date
                  Row(
                    children: [
                      // User Avatar
                      // CircleAvatar(
                      //   radius: 10,
                      //   backgroundColor:
                      //       AppColors.accentSecondary.withOpacity(0.2),
                      //   child: Text(
                      //     task.createdBy == task.assignedTo
                      //         ? 'YOU'
                      //         : AppHelpers.getInitials(isAssignee
                      //             ? task.createdByName
                      //             : task.assignedToName),
                      //     style: const TextStyle(
                      //       fontSize: 7,
                      //       color: AppColors.accentSecondary,
                      //       fontWeight: FontWeight.w700,
                      //     ),
                      //   ),
                      // ),
                      // const SizedBox(width: 5),
                      // Text(
                      //   task.createdBy == task.assignedTo
                      //       ? 'You'
                      //       : (isAssignee
                      //           ? task.createdByName.split(' ').first
                      //           : task.assignedToName.split(' ').first),
                      //   style: Theme.of(context)
                      //       .textTheme
                      //       .bodyMedium
                      //       ?.copyWith(fontSize: 11),
                      // ),
                      //
                      // const SizedBox(width: 10),

                      // Priority chip
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: priorityColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(AppHelpers.getPriorityIcon(task.priority),
                                size: 10, color: priorityColor),
                            const SizedBox(width: 3),
                            Text(
                              task.priority.label,
                              style: TextStyle(
                                  fontSize: 10,
                                  color: priorityColor,
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // Due date
                      if (task.dueDate != null)
                        Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 11,
                              color: task.isOverdue
                                  ? AppColors.error
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              AppHelpers.formatDate(task.dueDate!),
                              style: TextStyle(
                                fontSize: 10,
                                color: task.isOverdue
                                    ? AppColors.error
                                    : AppColors.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Task',style: TextStyle(color:AppColors.error ),),
        content: Text(
          'Are you sure you want to delete "${task.title}"? This cannot be undone.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) onDelete();
  }
}

// ── Status badge with tap to cycle ─────────────────────────────────────
class _StatusBadge extends StatelessWidget {
  final TaskModel task;
  final Function(TaskStatus) onStatusChanged;
  final bool isAssignee;

  const _StatusBadge({
    required this.task,
    required this.onStatusChanged,
    required this.isAssignee,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppHelpers.getStatusColor(task.status);
    return GestureDetector(
      onTap: isAssignee ? () => _showStatusPicker(context) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppHelpers.getStatusIcon(task.status),
                size: 11, color: color),
            const SizedBox(width: 4),
            Text(
              task.status.label,
              style: TextStyle(
                  fontSize: 10, color: color, fontWeight: FontWeight.w600),
            ),
            if (isAssignee) ...[
              const SizedBox(width: 3),
              Icon(Icons.expand_more_rounded, size: 11, color: color),
            ],
          ],
        ),
      ),
    );
  }

  void _showStatusPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Update Status',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            ...TaskStatus.values.map((status) {
              final color = AppHelpers.getStatusColor(status);
              final isSelected = task.status == status;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () {
                    Navigator.pop(ctx);
                    if (!isSelected) onStatusChanged(status);
                  },
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(AppHelpers.getStatusIcon(status),
                        color: color, size: 18),
                  ),
                  title: Text(status.label,
                      style: Theme.of(context).textTheme.bodyLarge),
                  trailing: isSelected
                      ? Icon(Icons.check_circle_rounded,
                      color: color, size: 20)
                      : null,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  tileColor: isSelected
                      ? color.withOpacity(0.08)
                      : Colors.transparent,
                ),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}