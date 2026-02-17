import 'package:flutter/material.dart';
import '../../domain/models/note_model.dart';
import '../../domain/models/folder_model.dart';
import '../../domain/models/tag_model.dart';
import '../../../../core/database/db_helper.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../shared/widgets/smart_note_grid.dart';
// AI suggestions banner removed per user request
import '../add_edit_note_page.dart';
import '../pin_dialog.dart';
import 'folders_page.dart';
import 'tags_page.dart';
import 'search_page.dart';
import 'calendar_page.dart';
import '../../../settings/presentation/pages/settings_page.dart';



class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

// Notebook painter removed; restoring original Notes grid UI

class _NotesPageState extends State<NotesPage> with TickerProviderStateMixin {
  final DBHelper _dbHelper = DBHelper();
  final AuthService _authService = AuthService();
  List<NoteModel> _notes = [];
  List<FolderModel> _folders = [];
  List<TagModel> _tags = [];
  String? _selectedFolderId;
  List<String> _selectedTagNames = [];
  String _searchQuery = '';
  bool _isGridView = true;
  late AnimationController _viewToggleController;

  @override
  void initState() {
    super.initState();
    _viewToggleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _loadFoldersAndTags();
    _loadNotes();
  }

  @override
  void dispose() {
    _viewToggleController.dispose();
    super.dispose();
  }

  void _toggleView() {
    setState(() {
      _isGridView = !_isGridView;
    });
    _viewToggleController.forward(from: 0);
  }

  Future<void> _loadNotes() async {
    final notes = await _dbHelper.getNotes();

    // Apply local filters: search, folder, tags
    final lowerQuery = _searchQuery.trim().toLowerCase();
    final filtered = notes.where((note) {
      if (lowerQuery.isNotEmpty) {
        final inTitle = note.title.toLowerCase().contains(lowerQuery);
        final inContent = note.content.toLowerCase().contains(lowerQuery);
        if (!inTitle && !inContent) return false;
      }
      if (_selectedFolderId != null && _selectedFolderId!.isNotEmpty) {
        if (note.folderId != _selectedFolderId) return false;
      }
      if (_selectedTagNames.isNotEmpty) {
        final hasTag = note.tags.any((t) => _selectedTagNames.contains(t));
        if (!hasTag) return false;
      }
      return true;
    }).toList();

    setState(() {
      _notes = filtered;
    });
  }

  Future<void> _loadFoldersAndTags() async {
    final folders = await _dbHelper.getFolders();
    final tags = await _dbHelper.getTags();
    setState(() {
      _folders = folders;
      _tags = tags;
    });
  }

  Future<void> _addNote() async {
    final newNote = await Navigator.push<NoteModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditNotePage()),
    );
    if (newNote != null) {
      await _dbHelper.insertNote(newNote);
      _loadNotes();
    }
  }

  Future<void> _editNote(NoteModel note, int index) async {
    if (note.isLocked) {
      final authenticated = await _authenticateForNote();
      if (!authenticated) return;
    }
    final updatedNote = await Navigator.push<NoteModel>(
      context,
      MaterialPageRoute(builder: (_) => AddEditNotePage(note: note)),
    );
    if (updatedNote != null) {
      await _dbHelper.updateNote(updatedNote);
      _loadNotes();
    }
  }

  Future<bool> _authenticateForNote() async {
    final useBiometric = await _authService.getUseBiometric();
    if (useBiometric && await _authService.isBiometricAvailable()) {
      return await _authService.authenticateWithBiometric();
    } else {
      // Show PIN dialog
      final pin = await showDialog<String>(
        context: context,
        builder: (_) => const PinDialog(),
      );
      if (pin != null) {
        return await _authService.authenticateWithPin(pin);
      }
      return false;
    }
  }

  void _deleteNote(int index) async {
    await _dbHelper.deleteNote(_notes[index].id);
    _loadNotes();
  }

  void _openFilterSheet() async {
    String tempQuery = _searchQuery;
    String? tempFolder = _selectedFolderId;
    List<String> tempTags = List.from(_selectedTagNames);

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Search & Filters', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    TextField(
                      decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Keyword'),
                      controller: TextEditingController(text: tempQuery),
                      onChanged: (v) => tempQuery = v,
                    ),
                    const SizedBox(height: 12),
                    const Text('Folder', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: tempFolder?.isEmpty ?? true,

                            //selected: tempFolder == null || tempFolder.isEmpty,
                            onSelected: (_) { tempFolder = null; setState(() {}); },
                          ),
                          const SizedBox(width: 8),
                          ..._folders.map((f) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(f.name),
                                selected: tempFolder == f.id,
                                onSelected: (_) { tempFolder = f.id; setState(() {}); },
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Tags', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _tags.map((t) {
                        final selected = tempTags.contains(t.name);
                        return FilterChip(
                          label: Text(t.name),
                          selected: selected,
                          onSelected: (s) {
                            if (s) {
                              tempTags.add(t.name);
                            } else {
                              tempTags.remove(t.name);
                            }
                            setState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            tempQuery = '';
                            tempFolder = null;
                            tempTags.clear();
                            Navigator.pop(context);
                          },
                          child: const Text('Clear'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            _searchQuery = tempQuery;
                            _selectedFolderId = tempFolder;
                            _selectedTagNames = tempTags;
                            Navigator.pop(context);
                            _loadNotes();
                          },
                          child: const Text('Apply'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openCalendar() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CalendarPage()),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SettingsPage()),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          AnimatedBuilder(
            animation: _viewToggleController,
            builder: (context, child) {
              return RotationTransition(
                turns: Tween(begin: 0.0, end: 0.5).animate(
                  CurvedAnimation(
                    parent: _viewToggleController,
                    curve: Curves.easeInOutCubic,
                  ),
                ),
                child: IconButton(
                  icon: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: animation,
                          child: child,
                        ),
                      );
                    },
                    child: Icon(
                      _isGridView ? Icons.view_list : Icons.grid_view,
                      key: ValueKey<bool>(_isGridView),
                    ),
                  ),
                  onPressed: _toggleView,
                  tooltip: _isGridView ? 'List View' : 'Grid View',
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _openCalendar,
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchPage()),
              );
              // reload in case notes changed
              _loadNotes();
            },
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _openFilterSheet,
            tooltip: 'Filter',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _openSettings,
            tooltip: 'Settings',
          ),
          // write note UI removed; standard notes view
        ],

      ),

      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Colors.grey.shade50],
          ),
        ),
        child: Column(
          children: [
            // AI suggestions removed
            Expanded(
              child: SmartNoteGrid(
                notes: _notes,
                isStaggered: _isGridView,
                crossAxisCount: _isGridView ? 2 : 1,
                onNoteTap: _editNote,
                onNoteDelete: _deleteNote,
                onRefresh: _loadNotes,
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _addNote,
        child: const Icon(Icons.add),
      ),
    );
  }
}
