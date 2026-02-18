class Todo {
  String id;
  String title;
  bool isCompleted;
  String priority;      // 'high', 'medium', 'low'
  String category;      // 'work', 'personal', 'shopping', etc.
  DateTime? dueDate;

  Todo({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.priority = 'medium',
    this.category = 'personal',
    this.dueDate,
  });

  factory Todo.fromFirestore(Map<String, dynamic> data, String id) {
    return Todo(
      id: id,
      title: data['title'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
      priority: data['priority'] ?? 'medium',
      category: data['category'] ?? 'personal',
      dueDate: data['dueDate'] != null
          ? DateTime.parse(data['dueDate'])
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'isCompleted': isCompleted,
      'priority': priority,
      'category': category,
      'dueDate': dueDate?.toIso8601String(),
    };
  }
}