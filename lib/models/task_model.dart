import 'dart:convert';

/// مهمة في قايمة المهام، ممكن يكون ليها منبّه (مرة واحدة أو كل يوم).
class TaskModel {
  final String id;
  String title;
  bool done;
  DateTime? reminderTime;
  bool repeatDaily;
  String? doneDate; // للمهام اليومية: آخر يوم اتعلّمت فيه
  final DateTime createdAt;

  TaskModel({
    required this.id,
    required this.title,
    this.done = false,
    this.reminderTime,
    this.repeatDaily = false,
    this.doneDate,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  static String todayKey() {
    final n = DateTime.now();
    return '${n.year}-${n.month}-${n.day}';
  }

  /// المهمة اليومية بتبقى "متعملة" النهارده بس، وبكرة ترجع فاضية.
  bool get isDoneNow => repeatDaily ? doneDate == todayKey() : done;

  void setDone(bool value) {
    if (repeatDaily) {
      doneDate = value ? todayKey() : null;
    } else {
      done = value;
    }
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'done': done,
        'reminderTime': reminderTime?.toIso8601String(),
        'repeatDaily': repeatDaily,
        'doneDate': doneDate,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TaskModel.fromMap(Map<String, dynamic> m) => TaskModel(
        id: m['id'],
        title: m['title'] ?? '',
        done: m['done'] ?? false,
        reminderTime: m['reminderTime'] != null
            ? DateTime.tryParse(m['reminderTime'])
            : null,
        repeatDaily: m['repeatDaily'] ?? false,
        doneDate: m['doneDate'],
        createdAt: DateTime.tryParse(m['createdAt'] ?? '') ?? DateTime.now(),
      );

  String toJson() => jsonEncode(toMap());
  factory TaskModel.fromJson(String s) => TaskModel.fromMap(jsonDecode(s));
}
