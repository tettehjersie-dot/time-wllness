import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/task_model.dart';
import '../models/focus_session.dart';

class AppState extends ChangeNotifier {
  late Box<Task> _taskBox;
  late Box<FocusSession> _focusBox;

  List<Task> _tasks = [];
  List<FocusSession> _focusSessions = [];

  List<Task> get tasks => _tasks;
  List<FocusSession> get focusSessions => _focusSessions;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    // Clear old boxes if they contain incompatible data from previous versions
    try {
      _taskBox = await Hive.openBox<Task>('tasks');
    } catch (_) {
      await Hive.deleteBoxFromDisk('tasks');
      _taskBox = await Hive.openBox<Task>('tasks');
    }

    try {
      _focusBox = await Hive.openBox<FocusSession>('focus_sessions');
    } catch (_) {
      await Hive.deleteBoxFromDisk('focus_sessions');
      _focusBox = await Hive.openBox<FocusSession>('focus_sessions');
    }

    _loadData();
    _isInitialized = true;
    notifyListeners();
  }

  void _loadData() {
    _tasks = _taskBox.values.toList();
    _focusSessions = _focusBox.values.toList();
  }

  // Task Logic
  Future<String?> addTask(Task task) async {
    bool hasOverlap = _tasks.any((existingTask) {
      if (existingTask.startTime.year != task.startTime.year ||
          existingTask.startTime.month != task.startTime.month ||
          existingTask.startTime.day != task.startTime.day) return false;
      return (task.startTime.isBefore(existingTask.endTime) &&
              task.endTime.isAfter(existingTask.startTime));
    });

    if (hasOverlap) return "This task overlaps with an existing schedule!";

    try {
      await _taskBox.add(task);
      _tasks = _taskBox.values.toList();
      notifyListeners();
      return null;
    } catch (e) {
      return "Failed to save task: $e";
    }
  }

  Future<void> toggleTask(String id) async {
    try {
      final task = _tasks.firstWhere((t) => t.id == id);
      task.isCompleted = !task.isCompleted;
      await task.save();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> deleteTask(String id) async {
    try {
      final task = _tasks.firstWhere((t) => t.id == id);
      await task.delete();
      _tasks = _taskBox.values.toList();
      notifyListeners();
    } catch (_) {}
  }

  // Focus Session Logic
  Future<void> logFocusSession(int durationSeconds) async {
    try {
      final session = FocusSession(
        completedAt: DateTime.now(),
        durationSeconds: durationSeconds,
      );
      await _focusBox.add(session);
      _focusSessions = _focusBox.values.toList();
      notifyListeners();
    } catch (_) {}
  }

  // Derived Productivity Stats
  List<Task> get _todayTasks => _tasks.where((t) =>
    t.startTime.year == DateTime.now().year &&
    t.startTime.month == DateTime.now().month &&
    t.startTime.day == DateTime.now().day
  ).toList();

  int get todayTasksCompleted =>
      _todayTasks.where((t) => t.isCompleted).length;

  int get todayTasksTotal => _todayTasks.length;

  int get todayFocusMinutes {
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";
    return _focusSessions
        .where((s) =>
          "${s.completedAt.year}-${s.completedAt.month}-${s.completedAt.day}" == todayStr)
        .fold(0, (sum, s) => sum + (s.durationSeconds / 60).round());
  }

  int get weeklyTasksCompleted {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    return _tasks.where((t) =>
      t.isCompleted &&
      t.startTime.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
      t.startTime.isBefore(startOfWeek.add(const Duration(days: 7)))
    ).length;
  }

  int get streak {
    int count = 0;
    final now = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final day = now.subtract(Duration(days: i));
      final hasCompleted = _tasks.any((t) =>
        t.isCompleted &&
        t.startTime.year == day.year &&
        t.startTime.month == day.month &&
        t.startTime.day == day.day
      );
      if (hasCompleted) {
        count++;
      } else if (i > 0) {
        break;
      }
    }
    return count;
  }

  int get bestHour {
    final completed = _tasks.where((t) => t.isCompleted).toList();
    if (completed.isEmpty) return 9;
    final hourCounts = <int, int>{};
    for (final t in completed) {
      hourCounts[t.startTime.hour] = (hourCounts[t.startTime.hour] ?? 0) + 1;
    }
    return hourCounts.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  double get todayProgress {
    if (todayTasksTotal == 0) return 0.0;
    return (todayTasksCompleted / todayTasksTotal).clamp(0.0, 1.0);
  }

  String get insightMessage {
    if (todayTasksTotal == 0) {
      return "No tasks scheduled today. Add some to get started!";
    }
    if (todayTasksCompleted == todayTasksTotal) {
      return "All tasks done today! You're on fire.";
    }
    if (todayFocusMinutes >= 60) {
      return "You've focused for ${todayFocusMinutes}m today. Keep the momentum going!";
    }
    if (streak >= 3) {
      return "$streak-day streak! Consistency is your superpower.";
    }
    if (todayTasksCompleted > 0) {
      return "${todayTasksCompleted} of ${todayTasksTotal} tasks done. Finish strong!";
    }
    return "Ready to tackle today? Start with your first task!";
  }
}
