import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../domain/models/note_model.dart';
import '../../../../core/database/db_helper.dart';
import '../add_edit_note_page.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final DBHelper _dbHelper = DBHelper();
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<NoteModel>> _notesByDate = {};

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await _dbHelper.getNotes();
    final Map<DateTime, List<NoteModel>> notesByDate = {};

    for (final note in notes) {
      final date = DateTime(
        note.createdAt.year,
        note.createdAt.month,
        note.createdAt.day,
      );
      if (notesByDate[date] == null) {
        notesByDate[date] = [];
      }
      notesByDate[date]!.add(note);
    }

    setState(() {
      _notesByDate = notesByDate;
    });
  }

  List<NoteModel> _getNotesForDay(DateTime day) {
    final date = DateTime(day.year, day.month, day.day);
    return _notesByDate[date] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
      ),
      body: Column(
        children: [
          TableCalendar<NoteModel>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            onDaySelected: (selectedDay, focusedDay) {
              if (!isSameDay(_selectedDay, selectedDay)) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              }
            },
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() {
                  _calendarFormat = format;
                });
              }
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            eventLoader: _getNotesForDay,
          ),
          const SizedBox(height: 8.0),
          Expanded(
            child: _selectedDay != null
                ? _buildNotesList(_getNotesForDay(_selectedDay!))
                : const Center(
                    child: Text('Select a date to view notes'),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesList(List<NoteModel> notes) {
    if (notes.isEmpty) {
      return const Center(
        child: Text('No notes for this date'),
      );
    }

    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            title: Text(note.title),
            subtitle: Text(
              note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () {
              // Navigate to edit note
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditNotePage(note: note),
                ),
              ).then((_) => _loadNotes());
            },
          ),
        );
      },
    );
  }
}
