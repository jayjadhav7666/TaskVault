// lib/data/repositories/task_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:taskvault/core/constants/app_constants.dart';
import 'package:taskvault/data/models/task_model.dart';

abstract class ITaskRepository {
  Stream<List<TaskModel>> getTasksStream({String? assignedTo});
  Future<TaskModel> createTask(TaskModel task);
  Future<void> updateTask(TaskModel task);
  Future<void> updateTaskStatus(String taskId, TaskStatus status);
  Future<void> deleteTask(String taskId);
  Future<List<TaskModel>> getTasksByUser(String uid);
}

class TaskRepository implements ITaskRepository {
  final FirebaseFirestore _firestore;

  TaskRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _tasksRef =>
      _firestore.collection(AppConstants.tasksCollection);

  /// Real-time stream of all tasks (restricted to creator and assignee)
  @override
  Stream<List<TaskModel>> getTasksStream({String? assignedTo}) {
    Query<Map<String, dynamic>> query =
    _tasksRef.orderBy('createdAt', descending: true);

    if (assignedTo != null) {
      // Filter where user is either the one who created it OR the one it's assigned to
      query = query.where(
        Filter.or(
          Filter('createdBy', isEqualTo: assignedTo),
          Filter('assignedTo', isEqualTo: assignedTo),
        ),
      );
    }

    return query.snapshots().map(
          (snap) => snap.docs.map(TaskModel.fromFirestore).toList(),
    );
  }

  /// Stream filtered by status
  Stream<List<TaskModel>> getTasksByStatusStream(TaskStatus status) {
    final statusStr = status == TaskStatus.inProgress
        ? 'in_progress'
        : status.label.toLowerCase();
    return _tasksRef
        .where('status', isEqualTo: statusStr)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(TaskModel.fromFirestore).toList());
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    final docRef = await _tasksRef.add(task.toMap());
    final doc = await docRef.get();
    return TaskModel.fromFirestore(doc);
  }

  @override
  Future<void> updateTask(TaskModel task) async {
    final updated = task.copyWith(updatedAt: DateTime.now());
    await _tasksRef.doc(task.id).update(updated.toMap());
  }

  @override
  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    final statusStr = status == TaskStatus.inProgress
        ? 'in_progress'
        : status.label.toLowerCase();
    await _tasksRef.doc(taskId).update({
      'status': statusStr,
      'updatedAt': Timestamp.fromDate(DateTime.now()),
    });
  }

  @override
  Future<void> deleteTask(String taskId) async {
    await _tasksRef.doc(taskId).delete();
  }

  @override
  Future<List<TaskModel>> getTasksByUser(String uid) async {
    final snap = await _tasksRef
        .where('assignedTo', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map(TaskModel.fromFirestore).toList();
  }

  /// Get task statistics for a user
  Future<Map<String, int>> getTaskStats(String uid) async {
    final tasks = await getTasksByUser(uid);
    return {
      'total': tasks.length,
      'pending': tasks.where((t) => t.status == TaskStatus.pending).length,
      'inProgress': tasks.where((t) => t.status == TaskStatus.inProgress).length,
      'completed': tasks.where((t) => t.status == TaskStatus.completed).length,
    };
  }
}