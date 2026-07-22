/// Représente une tâche renvoyée par l'API backend.
class Task {
  final String id;
  final String title;
  final bool done;

  const Task({
    required this.id,
    required this.title,
    required this.done,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      done: json['done'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toCreateJson() => {'title': title};
}
