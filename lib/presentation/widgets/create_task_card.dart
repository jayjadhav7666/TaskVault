import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:taskvault/core/theme/app_theme.dart';
import 'package:taskvault/core/utils/helpers.dart';
import 'package:taskvault/core/utils/validators.dart';
import 'package:taskvault/data/models/task_model.dart';
import 'package:taskvault/data/models/user_model.dart';
import 'package:taskvault/presentation/providers/auth_provider.dart';
import 'package:taskvault/presentation/providers/task_provider.dart';


class CreateTaskScreen extends StatefulWidget {
  final TaskModel? existingTask;

  const CreateTaskScreen({super.key, this.existingTask});

  bool get isEditing => existingTask != null;

  @override
  State<CreateTaskScreen> createState() => _CreateTaskScreenState();
}

class _CreateTaskScreenState extends State<CreateTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  TaskPriority _priority = TaskPriority.medium;
  UserModel? _assignedUser;
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing) {
      final t = widget.existingTask!;
      _titleController.text = t.title;
      _descriptionController.text = t.description;
      _priority = t.priority;
      _dueDate = t.dueDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 2)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.accent,
            onPrimary: AppColors.primary,
            surface: AppColors.card,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_assignedUser == null && !widget.isEditing) {
      AppHelpers.showSnackBar(
          context, 'Please assign this tasks to a user', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final provider = context.read<TaskProvider>();
    bool success;

    if (widget.isEditing) {
      final updated = widget.existingTask!.copyWith(
        title: _titleController.text,
        description: _descriptionController.text,
        priority: _priority,
        dueDate: _dueDate,
        clearDueDate: _dueDate == null,
        assignedTo: _assignedUser?.uid ?? widget.existingTask!.assignedTo,
        assignedToName:
        _assignedUser?.fullName ?? widget.existingTask!.assignedToName,
        updatedAt: DateTime.now(),
      );
      success = await provider.updateTask(updated);
    } else {
      success = await provider.createTask(
        title: _titleController.text,
        description: _descriptionController.text,
        priority: _priority,
        assignedTo: _assignedUser!.uid,
        assignedToName: _assignedUser!.fullName,
        createdBy: auth.currentUser!.uid,
        createdByName: auth.currentUser!.fullName,
        dueDate: _dueDate,
      );
    }

    if (!mounted) return;

    if (success) {
      AppHelpers.showSnackBar(
        context,
        widget.isEditing ? 'Task updated!' : 'Task created!',
        isSuccess: true,
      );
      Navigator.pop(context);
    } else {
      AppHelpers.showSnackBar(
        context,
        provider.errorMessage ?? 'Failed to save tasks',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Task' : 'New Task'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Consumer<TaskProvider>(
            builder: (_, provider, __) => TextButton(
              onPressed: provider.isSubmitting ? null : _submit,
              child: provider.isSubmitting
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.accent),
              )
                  : Text(
                widget.isEditing ? 'Update' : 'Create',
                style: const TextStyle(
                    color: AppColors.accent, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Title
            _buildSectionLabel(context, 'Task Title'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(color: AppColors.textPrimary),
              maxLength: 100,
              validator: Validators.validateTaskTitle,
              onTapOutside: (_){
                FocusManager.instance.primaryFocus?.unfocus();
              },
              decoration: const InputDecoration(
                hintText: 'What needs to be done?',
                prefixIcon: Icon(Icons.title_rounded, size: 20),
                counterStyle: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ).animate().fadeIn(delay: 100.ms, duration: 300.ms),

            const SizedBox(height: 20),

            // Description
            _buildSectionLabel(context, 'Description (optional)'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(color: AppColors.textPrimary),
              validator: Validators.validateDescription,
              onTapOutside: (_){
                FocusManager.instance.primaryFocus?.unfocus();
              },
              decoration: const InputDecoration(
                hintText: 'Add more details...',
                alignLabelWithHint: true,
                counterStyle: TextStyle(color: AppColors.textMuted, fontSize: 11),
              ),
            ).animate().fadeIn(delay: 150.ms, duration: 300.ms),

            const SizedBox(height: 20),

            // Priority
            _buildSectionLabel(context, 'Priority'),
            const SizedBox(height: 8),
            _buildPrioritySelector()
                .animate()
                .fadeIn(delay: 200.ms, duration: 300.ms),

            const SizedBox(height: 20),

            // Assign To
            _buildSectionLabel(context, 'Assign To'),
            const SizedBox(height: 8),
            _buildAssigneeDropdown(context)
                .animate()
                .fadeIn(delay: 250.ms, duration: 300.ms),

            const SizedBox(height: 20),

            // Due Date
            _buildSectionLabel(context, 'Due Date (optional)'),
            const SizedBox(height: 8),
            _buildDueDatePicker()
                .animate()
                .fadeIn(delay: 300.ms, duration: 300.ms),

            const SizedBox(height: 40),

            // Submit
            Consumer<TaskProvider>(
              builder: (_, provider, __) => SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: provider.isSubmitting ? null : _submit,
                  icon: provider.isSubmitting
                      ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: AppColors.primary))
                      : Icon(widget.isEditing
                      ? Icons.save_rounded
                      : Icons.add_task_rounded),
                  label: Text(widget.isEditing ? 'Update Task' : 'Create Task'),
                ),
              ),
            ).animate().fadeIn(delay: 350.ms, duration: 300.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Text(label,
        style: Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600));
  }

  Widget _buildPrioritySelector() {
    return Row(
      children: TaskPriority.values.map((p) {
        final isSelected = _priority == p;
        final color = AppHelpers.getPriorityColor(p);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _priority = p),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? color.withOpacity(0.15) : AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : AppColors.divider,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(AppHelpers.getPriorityIcon(p), color: color, size: 20),
                    const SizedBox(height: 4),
                    Text(p.label,
                        style: TextStyle(
                          color: isSelected ? color : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        )),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAssigneeDropdown(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (_, provider, __) {
        // Pre-select existing assignee when editing
        if (widget.isEditing && _assignedUser == null && provider.users.isNotEmpty) {
          final match = provider.users.where(
                (u) => u.uid == widget.existingTask!.assignedTo,
          );
          if (match.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback(
                  (_) => setState(() => _assignedUser = match.first),
            );
          }
        }

        if (provider.users.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              children: [
                const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: AppColors.accent)),
                const SizedBox(width: 12),
                Text('Loading users...',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          );
        }

        return DropdownButtonFormField<UserModel>(
          value: _assignedUser,
          style: const TextStyle(color: AppColors.textPrimary),
          dropdownColor: AppColors.card,
          hint: Text('Select a user',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.textMuted)),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.person_pin_outlined, size: 20),
          ),
          items: provider.users.map((user) {
            return DropdownMenuItem<UserModel>(
              value: user,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: AppColors.accentSecondary.withOpacity(0.2),
                    child: Text(
                      AppHelpers.getInitials(user.fullName),
                      style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.accentSecondary,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.fullName,
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(fontSize: 13)),
                        Text(user.email,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontSize: 11),
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (user) => setState(() => _assignedUser = user),
        );
      },
    );
  }

  Widget _buildDueDatePicker() {
    return GestureDetector(
      onTap: _pickDueDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _dueDate != null ? AppColors.accent : AppColors.divider,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color:
              _dueDate != null ? AppColors.accent : AppColors.textSecondary,
            ),
            const SizedBox(width: 12),
            Text(
              _dueDate != null
                  ? DateFormat('EEE, MMM d, yyyy').format(_dueDate!)
                  : 'Set due date',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: _dueDate != null
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
                fontSize: 14,
              ),
            ),
            const Spacer(),
            if (_dueDate != null)
              GestureDetector(
                onTap: () => setState(() => _dueDate = null),
                child: const Icon(Icons.close_rounded,
                    size: 18, color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}