import 'package:flutter/material.dart';
import 'package:taskvault/core/theme/app_theme.dart';
import 'package:taskvault/core/utils/helpers.dart';
import 'package:taskvault/data/models/task_model.dart';


class FilterBar extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onSearch;
  final Function(TaskPriority?) onPriorityFilter;
  final TaskPriority? selectedPriority;

  const FilterBar({
    super.key,
    required this.controller,
    required this.onSearch,
    required this.onPriorityFilter,
    this.selectedPriority,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Search field
        Expanded(
          child: SizedBox(
            height: 42,
            child: TextFormField(
              controller: controller,
              onChanged: onSearch,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
              onTapOutside: (_){
                FocusManager.instance.primaryFocus?.unfocus();
              },
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                hintStyle:
                const TextStyle(color: AppColors.textMuted, fontSize: 13),
                prefixIcon: const Icon(Icons.search_rounded,
                    size: 18, color: AppColors.textMuted),
                suffixIcon: controller.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.close_rounded,
                      size: 16, color: AppColors.textMuted),
                  onPressed: () {
                    controller.clear();
                    onSearch('');
                  },
                )
                    : null,
                contentPadding: EdgeInsets.zero,
                filled: true,
                fillColor: AppColors.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.divider),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                  const BorderSide(color: AppColors.accent, width: 1.5),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Priority filter button
        _PriorityFilterButton(
          selectedPriority: selectedPriority,
          onChanged: onPriorityFilter,
        ),
      ],
    );
  }
}

class _PriorityFilterButton extends StatelessWidget {
  final TaskPriority? selectedPriority;
  final Function(TaskPriority?) onChanged;

  const _PriorityFilterButton(
      {required this.selectedPriority, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final hasFilter = selectedPriority != null;
    final color = hasFilter
        ? AppHelpers.getPriorityColor(selectedPriority!)
        : AppColors.textSecondary;

    return GestureDetector(
      onTap: () => _showPrioritySheet(context),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: hasFilter ? color.withOpacity(0.12) : AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFilter ? color : AppColors.divider,
            width: hasFilter ? 1.5 : 1,
          ),
        ),
        child: Icon(Icons.filter_list_rounded, color: color, size: 18),
      ),
    );
  }

  void _showPrioritySheet(BuildContext context) {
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
            Text('Filter by Priority',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            // All option
            ListTile(
              onTap: () {
                Navigator.pop(ctx);
                onChanged(null);
              },
              leading: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.all_inclusive_rounded,
                    color: AppColors.textSecondary, size: 18),
              ),
              title: Text('All Priorities',
                  style: Theme.of(context).textTheme.bodyLarge),
              trailing: selectedPriority == null
                  ? const Icon(Icons.check_circle_rounded,
                  color: AppColors.accent, size: 20)
                  : null,
              shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              tileColor: selectedPriority == null
                  ? AppColors.accent.withOpacity(0.08)
                  : Colors.transparent,
            ),
            const SizedBox(height: 4),
            ...TaskPriority.values.map((p) {
              final color = AppHelpers.getPriorityColor(p);
              final isSelected = selectedPriority == p;
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: ListTile(
                  onTap: () {
                    Navigator.pop(ctx);
                    onChanged(isSelected ? null : p);
                  },
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(AppHelpers.getPriorityIcon(p),
                        color: color, size: 18),
                  ),
                  title: Text(p.label,
                      style: Theme.of(context).textTheme.bodyLarge),
                  trailing: isSelected
                      ? Icon(Icons.check_circle_rounded, color: color, size: 20)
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