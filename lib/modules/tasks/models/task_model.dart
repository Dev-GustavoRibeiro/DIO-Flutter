class TaskModel {
  final String? objectId;
  final String title;
  final String description;
  final bool isDone;
  final String priority; // 'alta', 'média', 'baixa'
  final DateTime? dueDate;

  TaskModel({
    this.objectId,
    required this.title,
    required this.description,
    this.isDone = false,
    required this.priority,
    this.dueDate,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    final rawDate = json['dueDate'];
    if (rawDate != null) {
      if (rawDate is Map && rawDate.containsKey('iso')) {
        parsedDate = DateTime.tryParse(rawDate['iso'].toString())?.toLocal();
      } else {
        parsedDate = DateTime.tryParse(rawDate.toString())?.toLocal();
      }
    }

    return TaskModel(
      objectId: json['objectId'] as String?,
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isDone: json['isDone'] as bool? ?? false,
      priority: json['priority']?.toString() ?? 'média',
      dueDate: parsedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (objectId != null) 'objectId': objectId,
      'title': title,
      'description': description,
      'isDone': isDone,
      'priority': priority,
      if (dueDate != null)
        'dueDate': {
          '__type': 'Date',
          'iso': dueDate!.toUtc().toIso8601String(),
        },
    };
  }

  TaskModel copyWith({
    String? objectId,
    String? title,
    String? description,
    bool? isDone,
    String? priority,
    DateTime? dueDate,
  }) {
    return TaskModel(
      objectId: objectId ?? this.objectId,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
    );
  }
}
