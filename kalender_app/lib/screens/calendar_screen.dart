import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/event_provider.dart';
import '../services/file_import_service.dart';
import 'event_detail_screen.dart';
import 'add_event_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
    _selectedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kalender'),
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            onPressed: _importFile,
            tooltip: 'PDF/Excel importieren',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _addNewEvent(context),
            tooltip: 'Neuer Termin',
          ),
        ],
      ),
      body: Consumer<EventProvider>(
        builder: (context, eventProvider, _) {
          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2000),
                lastDay: DateTime.utc(2100),
                focusedDay: _focusedDay,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
                eventLoader: (day) =>
                    eventProvider.getEventsForDate(day),
                calendarStyle: CalendarStyle(
                  markerDecoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Termine für ${_selectedDay.day}.${_selectedDay.month}.${_selectedDay.year}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _buildEventsList(
                  context,
                  eventProvider.getEventsForDate(_selectedDay),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEventsList(BuildContext context, List events) {
    if (events.isEmpty) {
      return const Center(
        child: Text('Keine Termine an diesem Tag'),
      );
    }

    return ListView.builder(
      itemCount: events.length,
      itemBuilder: (context, index) {
        final event = events[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(event.title),
            subtitle: Text('${event.getFormattedTime()} Uhr'),
            trailing: Chip(
              label: Text(event.source),
              backgroundColor: event.source == 'PDF'
                  ? Colors.red[100]
                  : event.source == 'Excel'
                      ? Colors.green[100]
                      : Colors.grey[100],
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EventDetailScreen(event: event),
              ),
            ),
          ),
        );
      },
    );
  }

  void _addNewEvent(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEventScreen(
          selectedDate: _selectedDay,
        ),
      ),
    );
  }

  Future<void> _importFile() async {
    try {
      final events = await FileImportService.pickAndImportFile();

      if (events.isNotEmpty && mounted) {
        await context.read<EventProvider>().addMultipleEvents(events);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${events.length} Termine importiert'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Import: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
