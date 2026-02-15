import 'package:intl/intl.dart';

class Event {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final String category; // z.B. "Arbeit", "Privat", "Termin"
  final String source; // wie wurde der Termin hinzugefügt: "PDF", "Excel", "Manual"

  Event({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    this.category = 'Termin',
    this.source = 'Manual',
  });

  // Für Datenbankenspeicherung
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'category': category,
      'source': source,
    };
  }

  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] ?? '',
      startTime: DateTime.parse(map['startTime'] as String),
      endTime: DateTime.parse(map['endTime'] as String),
      category: map['category'] ?? 'Termin',
      source: map['source'] ?? 'Manual',
    );
  }

  String getFormattedDate() {
    return DateFormat('dd.MM.yyyy').format(startTime);
  }

  String getFormattedTime() {
    return DateFormat('HH:mm').format(startTime);
  }

  @override
  String toString() => title;
}
