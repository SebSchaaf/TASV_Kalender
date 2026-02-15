import 'package:flutter/foundation.dart';
import '../models/event.dart';
import '../services/database_service.dart';
import 'dart:uuid/uuid.dart' as uuid_pkg;

class EventProvider extends ChangeNotifier {
  final List<Event> _events = [];
  final DatabaseService _db = DatabaseService();

  List<Event> get events => _events;

  EventProvider() {
    _initialize();
  }

  Future<void> _initialize() async {
    await _db.init();
    await loadEvents();
  }

  Future<void> loadEvents() async {
    _events.clear();
    final savedEvents = await _db.getEvents();
    _events.addAll(savedEvents);
    notifyListeners();
  }

  Future<void> addEvent(Event event) async {
    _events.add(event);
    await _db.insertEvent(event);
    notifyListeners();
  }

  Future<void> addMultipleEvents(List<Event> newEvents) async {
    _events.addAll(newEvents);
    for (var event in newEvents) {
      await _db.insertEvent(event);
    }
    notifyListeners();
  }

  Future<void> deleteEvent(String eventId) async {
    _events.removeWhere((e) => e.id == eventId);
    await _db.deleteEvent(eventId);
    notifyListeners();
  }

  Future<void> updateEvent(Event event) async {
    final index = _events.indexWhere((e) => e.id == event.id);
    if (index != -1) {
      _events[index] = event;
      await _db.updateEvent(event);
      notifyListeners();
    }
  }

  List<Event> getEventsForDate(DateTime date) {
    return _events.where((event) {
      return event.startTime.year == date.year &&
          event.startTime.month == date.month &&
          event.startTime.day == date.day;
    }).toList();
  }

  Event createEventFromData({
    required String title,
    required DateTime startTime,
    DateTime? endTime,
    String description = '',
    String category = 'Termin',
    String source = 'Manual',
  }) {
    return Event(
      id: const uuid_pkg.Uuid().v4(),
      title: title,
      description: description,
      startTime: startTime,
      endTime: endTime ?? startTime.add(const Duration(hours: 1)),
      category: category,
      source: source,
    );
  }
}
