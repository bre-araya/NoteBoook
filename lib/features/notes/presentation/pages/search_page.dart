import 'package:flutter/material.dart';
import '../../domain/models/note_model.dart';
import '../../domain/models/tag_model.dart';
import '../../../../core/database/db_helper.dart';
import '../../../../shared/widgets/smart_note_grid.dart';
import '../add_edit_note_page.dart';


class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final DBHelper _dbHelper = DBHelper();
  final TextEditingController _searchController = TextEditingController();
  List<NoteModel> _allNotes = [];
  List<NoteModel> _filteredNotes = [];
  List<TagModel> _tags = [];
  List<String> _selectedTags = [];
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final notes = await _dbHelper.getNotes();
    final tags = await _dbHelper.getTags();
    setState(() {
      _allNotes = notes;
      _filteredNotes = notes;
      _tags = tags;
    });
  }

  void _filterNotes() {
    setState(() {
      _filteredNotes = _allNotes.where((note) {
        // Keyword search
        final keywordMatch = _searchController.text.isEmpty ||
            note.title.toLowerCase().contains(_searchController.text.toLowerCase()) ||
            note.content.toLowerCase().contains(_searchController.text.toLowerCase());

        // Tag filter
        final tagMatch = _selectedTags.isEmpty ||
            _selectedTags.any((tag) => note.tags.contains(tag));

        // Date filter
        final dateMatch = (_startDate == null || note.createdAt.isAfter(_startDate!)) &&
            (_endDate == null || note.createdAt.isBefore(_endDate!.add(const Duration(days: 1))));

        return keywordMatch && tagMatch && dateMatch;
      }).toList();
    });
  }

  Future<void> _selectDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked.start;
        _endDate = picked.end;
      });
      _filterNotes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Notes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search by keyword...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (_) => _filterNotes(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _startDate != null && _endDate != null
                            ? '${_startDate!.toLocal().toString().split(' ')[0]} - ${_endDate!.toLocal().toString().split(' ')[0]}'
                            : 'Select date range',
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: _selectDateRange,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: _tags.map((tag) {
                    final isSelected = _selectedTags.contains(tag.name);
                    return FilterChip(
                      label: Text(tag.name),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedTags.add(tag.name);
                          } else {
                            _selectedTags.remove(tag.name);
                          }
                        });
                        _filterNotes();
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Expanded(
            child: SmartNoteGrid(
              notes: _filteredNotes,
              isStaggered: true,
              crossAxisCount: 2,
              onNoteTap: (note, index) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddEditNotePage(note: note),
                  ),
                ).then((_) => _loadData());
              },
              onNoteDelete: (index) async {
                await _dbHelper.deleteNote(_filteredNotes[index].id);
                _loadData();
              },
            ),
          ),

        ],
      ),
    );
  }
}
