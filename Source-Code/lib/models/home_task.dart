/// Priority levels for household chores and management tasks.
enum TaskPriority { low, medium, high }

/// Represents a home management chore or recurring household task.
class HomeTask {
  const HomeTask({
    required this.id,
    required this.title,
    required this.room,
    this.isCompleted = false,
    this.priority = TaskPriority.medium,
    this.dueLabel = 'Today',
  });

  final String id;
  final String title;
  final String room;
  final bool isCompleted;
  final TaskPriority priority;
  final String dueLabel;

  HomeTask copyWith({
    String? id,
    String? title,
    String? room,
    bool? isCompleted,
    TaskPriority? priority,
    String? dueLabel,
  }) {
    return HomeTask(
      id: id ?? this.id,
      title: title ?? this.title,
      room: room ?? this.room,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      dueLabel: dueLabel ?? this.dueLabel,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'room': room,
        'isCompleted': isCompleted,
        'priority': priority.name,
        'dueLabel': dueLabel,
      };

  factory HomeTask.fromJson(Map<String, dynamic> json) {
    final priorityName = json['priority'] as String? ?? 'medium';
    final priority = TaskPriority.values.firstWhere(
      (p) => p.name == priorityName,
      orElse: () => TaskPriority.medium,
    );
    return HomeTask(
      id: json['id'] as String,
      title: json['title'] as String,
      room: json['room'] as String? ?? 'General',
      isCompleted: json['isCompleted'] as bool? ?? false,
      priority: priority,
      dueLabel: json['dueLabel'] as String? ?? 'Today',
    );
  }
}
