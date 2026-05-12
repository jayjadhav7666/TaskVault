import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:taskvault/data/models/task_model.dart';
import 'package:taskvault/data/models/user_model.dart';
import 'package:taskvault/data/repositories/auth_repository.dart';
import 'package:taskvault/data/repositories/task_repository.dart';


enum TaskLoadState { initial, loading, loaded, error }

class TaskProvider extends ChangeNotifier {
  final TaskRepository _taskRepository;
  final AuthRepository _authRepository;

  TaskLoadState _state = TaskLoadState.initial;
  List<TaskModel> _tasks = [];
  List<UserModel> _users = [];
  String? _errorMessage;
  bool _isSubmitting = false;

  // Filter state
  TaskStatus? _filterStatus;
  TaskPriority? _filterPriority;
  String _searchQuery = '';

  StreamSubscription<List<TaskModel>>? _tasksSubscription;

  TaskProvider({
    required TaskRepository taskRepository,
    required AuthRepository authRepository,
  })  : _taskRepository = taskRepository,
        _authRepository = authRepository;

  // ── Getters ─────────────────────────────────────────────
  TaskLoadState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isSubmitting => _isSubmitting;
  List<UserModel> get users => _users;
  TaskStatus? get filterStatus => _filterStatus;
  TaskPriority? get filterPriority => _filterPriority;
  String get searchQuery => _searchQuery;

  List<TaskModel> get filteredTasks {
    var tasks = List<TaskModel>.from(_tasks);

    if (_searchQuery.isNotEmpty) {
      tasks = tasks
          .where((t) =>
      t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          t.assignedToName.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    if (_filterStatus != null) {
      tasks = tasks.where((t) => t.status == _filterStatus).toList();
    }

    if (_filterPriority != null) {
      tasks = tasks.where((t) => t.priority == _filterPriority).toList();
    }

    return tasks;
  }

  List<TaskModel> get allTasks => _tasks;

  Map<TaskStatus, int> get statusCounts => {
    TaskStatus.pending: _tasks.where((t) => t.status == TaskStatus.pending).length,
    TaskStatus.inProgress: _tasks.where((t) => t.status == TaskStatus.inProgress).length,
    TaskStatus.completed: _tasks.where((t) => t.status == TaskStatus.completed).length,
  };

  // ── Init ────────────────────────────────────────────────

  void init({String? userId}) {
    _listenToTasks(userId: userId);
    _loadUsers();
  }

  void _listenToTasks({String? userId}) {
    _state = TaskLoadState.loading;
    notifyListeners();

    _tasksSubscription?.cancel();
    _tasksSubscription = _taskRepository
        .getTasksStream(assignedTo: userId)
        .listen(
          (tasks) {
        _tasks = tasks;
        _state = TaskLoadState.loaded;
        notifyListeners();
      },
      onError: (e) {
        _errorMessage = 'Failed to load tasks: $e';
        _state = TaskLoadState.error;
        notifyListeners();
      },
    );
  }

  Future<void> _loadUsers() async {
    try {
      _users = await _authRepository.getAllUsers();
      notifyListeners();
    } catch (_) {}
  }

  // ── Filters ─────────────────────────────────────────────

  void setFilterStatus(TaskStatus? status) {
    _filterStatus = status;
    notifyListeners();
  }

  void setFilterPriority(TaskPriority? priority) {
    _filterPriority = priority;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _filterStatus = null;
    _filterPriority = null;
    _searchQuery = '';
    notifyListeners();
  }

  // ── CRUD ─────────────────────────────────────────────────

  Future<bool> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required String assignedTo,
    required String assignedToName,
    required String createdBy,
    required String createdByName,
    DateTime? dueDate,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final task = TaskModel(
        id: '',
        title: title.trim(),
        description: description.trim(),
        priority: priority,
        status: TaskStatus.pending,
        createdBy: createdBy,
        createdByName: createdByName,
        assignedTo: assignedTo,
        assignedToName: assignedToName,
        dueDate: dueDate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _taskRepository.createTask(task);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create tasks: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateTask(TaskModel task) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _taskRepository.updateTask(task);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update tasks: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<bool> updateTaskStatus(TaskModel task, TaskStatus status) async {
    final currentUser = _authRepository.currentUser;
    
    // Only the assigned user can update the status
    if (currentUser == null || currentUser.uid != task.assignedTo) {
      _errorMessage = 'Only the assignee can update task status';
      notifyListeners();
      return false;
    }

    try {
      await _taskRepository.updateTaskStatus(task.id, status);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update status: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await _taskRepository.deleteTask(taskId);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete tasks: $e';
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _tasksSubscription?.cancel();
    super.dispose();
  }
}