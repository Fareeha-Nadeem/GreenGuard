import 'package:flutter/material.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final String type;
  final DateTime date;
  final String time;
  final String reminder;
  final bool isImportant;
  final bool isCompleted;
  final String? plantName;

  Task({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.date,
    required this.time,
    required this.reminder,
    required this.isImportant,
    required this.isCompleted,
    this.plantName,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? type,
    DateTime? date,
    String? time,
    String? reminder,
    bool? isImportant,
    bool? isCompleted,
    String? plantName,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      date: date ?? this.date,
      time: time ?? this.time,
      reminder: reminder ?? this.reminder,
      isImportant: isImportant ?? this.isImportant,
      isCompleted: isCompleted ?? this.isCompleted,
      plantName: plantName ?? this.plantName,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'type': type,
    'date': date.toIso8601String(),
    'time': time,
    'reminder': reminder,
    'isImportant': isImportant,
    'isCompleted': isCompleted,
    'plantName': plantName,
  };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    type: json['type'],
    date: DateTime.parse(json['date']),
    time: json['time'],
    reminder: json['reminder'],
    isImportant: json['isImportant'],
    isCompleted: json['isCompleted'],
    plantName: json['plantName'],
  );

  IconData get icon {
    switch (type) {
      case '💧 Watering': return Icons.water_drop;
      case '🌱 Fertilizing': return Icons.eco;
      case '✂️ Pruning': return Icons.cut;
      case '🏺 Repotting': return Icons.terrain;
      case '🐛 Pest Control': return Icons.bug_report;
      default: return Icons.task_alt;
    }
  }

  Color get color {
    switch (type) {
      case '💧 Watering': return Colors.blue;
      case '🌱 Fertilizing': return Colors.green;
      case '✂️ Pruning': return Colors.orange;
      case '🏺 Repotting': return Colors.purple;
      case '🐛 Pest Control': return Colors.red;
      default: return Colors.teal;
    }
  }
  DateTime get fullDateTime {
    final parts = time.split(' ');
    final timePart = parts[0];
    final hm = timePart.split(':');

    int hour = int.parse(hm[0]);
    int minute = int.parse(hm[1]);

    if (parts.length > 1) {
      if (parts[1] == 'PM' && hour != 12) hour += 12;
      if (parts[1] == 'AM' && hour == 12) hour = 0;
    }

    return DateTime(date.year, date.month, date.day, hour, minute);
  }
}