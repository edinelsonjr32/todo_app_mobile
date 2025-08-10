class Task {
  final int id;
  final String title;
  final String? notes;
  final bool completed;
  final DateTime? dueAt;

  Task({
    required this.id,
    required this.title,
    this.notes,
    required this.completed,
    this.dueAt,
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: _asInt(j['id'] ?? j['task_id'] ?? j['uuid']),
        title: (j['title'] ?? '').toString(),
        notes: j['notes'] as String?,
        completed: _asBool(j['completed']),
        // aceita due_at (Laravel) e dueAt (variações)
        dueAt: j['due_at'] != null
            ? DateTime.parse(j['due_at'])
            : (j['dueAt'] != null ? DateTime.parse(j['dueAt']) : null),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'notes': notes,
        'completed': completed,
        'due_at': dueAt?.toIso8601String(),
      };

  static int _asInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) {
      final p = int.tryParse(v);
      if (p != null) return p;
    }
    throw const FormatException(
        'Campo "id" ausente ou inválido no JSON de Task');
  }

  static bool _asBool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.toLowerCase().trim();
      return s == 'true' || s == '1';
    }
    return false;
  }
}
