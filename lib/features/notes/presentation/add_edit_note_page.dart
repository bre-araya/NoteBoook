import 'package:flutter/material.dart'; // Imports Flutter’s Material UI components like Scaffold, AppBar, Icons, Colors....
import 'package:intl/intl.dart'; // Imports the intl package to format dates.
import '../domain/models/note_model.dart';
import '../domain/models/folder_model.dart';
import '../../../core/database/db_helper.dart'; // DBHelper → handles database operations
import '../../../core/services/auth_service.dart'; // AuthService → handles authentication logic
import 'auth_dialog.dart'; // Custom dialog widget used to create PIN authentication.

class AddEditNotePage extends StatefulWidget {
  final NoteModel? note; // this means page can receive an existing note. and if null-> we are adding, if not null->we are editing.

  const AddEditNotePage({super.key, this.note});// Constructors, this accepts optional note. by using super.key

  @override
  State<AddEditNotePage> createState() => _AddEditNotePageState();// Connects widget to its state class
}
// State Variables
class _AddEditNotePageState extends State<AddEditNotePage> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  final DBHelper _dbHelper = DBHelper();
  final AuthService _authService = AuthService();

  List<FolderModel> _folders = [];
  FolderModel? _selectedFolder;
 // bool _isLocked = false;

// initState() is called when the state object is first created. It’s used to initialize state variables and perform setup tasks.
  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.note?.title ?? '');
    _contentController =
        TextEditingController(text: widget.note?.content ?? '');
    // _isLocked = widget.note?.isLocked ?? false;
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    final folders = await _dbHelper.getFolders();

    FolderModel? selectedFolder;
    
    if (widget.note != null && widget.note!.folderId != null) {
      final folderExists =
          folders.any((f) => f.id == widget.note!.folderId);
      if (folderExists) {
        selectedFolder =
            folders.firstWhere((f) => f.id == widget.note!.folderId);
      } else {
        selectedFolder = null;
      }
    }

    

    if (!mounted) return; // Prevents calling setState if widget is already disposed.
    setState(() {
      _folders = folders;
      _selectedFolder = selectedFolder;
    });
  }

  @override
  // Prevents memory leaks and Frees memory
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote() {
    if (_titleController.text.trim().isEmpty) return;// Prevent empty title, stops saving empty note!

    final note = NoteModel(
      id: widget.note?.id ?? DateTime.now().toString(),
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      createdAt: widget.note?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      folderId: _selectedFolder?.id,
      images: widget.note?.images ?? [],
      voicePath: widget.note?.voicePath,
    );

    Navigator.pop(context, note);
  }

  Future<void> _createNewFolder() async {
    final TextEditingController folderNameController =
        TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Folder'),
        content: TextField(
          controller: folderNameController,
          decoration: const InputDecoration(
            hintText: 'Enter folder name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (folderNameController.text.trim().isNotEmpty) {
                Navigator.pop(context, folderNameController.text.trim());
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final newFolder = FolderModel( // Create new folder model
        id: DateTime.now().toString(),
        name: result,
        color: 0xFF2196F3,
        createdAt: DateTime.now(),
      );

      await _dbHelper.insertFolder(newFolder); // Insert new folder into database

      final folders = await _dbHelper.getFolders(); // Get all folders from database or reload folders

      if (!mounted) return;
      setState(() {
        _folders = folders;
        _selectedFolder =
            folders.firstWhere((f) => f.id == newFolder.id, orElse: () => newFolder);
      });
    }
  }

  @override
  Widget build(BuildContext context) { // Describes UI layout.
  // Measure real line height using TextPainter to ensure perfect alignment of lines with text.
    final textStyle = const TextStyle(
      fontFamily: 'RobotoSlab',
      fontSize: 16,
      height: 1.75,
      color: Colors.black87,
      );
    
    final textPainter = TextPainter(
      text: TextSpan(text: 'A\nA', style: textStyle),
      textDirection: Directionality.of(context),
      );

    textPainter.layout();

    final metrics = textPainter.computeLineMetrics().first;

    final realLineHeight = metrics.height;
    final baselineOffset = metrics.ascent;

    return Scaffold( // Basic page structure.
      appBar: AppBar(
        title: Text(widget.note == null ? 'Add Your Diary' : 'Edit Your Diary'),// Dynamic title
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveNote,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              DateFormat('EEEE, MMMM d, y')
                  .format(widget.note?.createdAt ?? DateTime.now()),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Color.fromARGB(255, 134, 4, 233),
              ),
            ),
            const SizedBox(height: 16),
            // Title Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.title, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: TextField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          hintText: 'Note Title',
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Folder Card
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.folder,
                            color: Theme.of(context).primaryColor),
                        const SizedBox(width: 8),
                        const Text(
                          'Folder',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButton<FolderModel?>(
                        value: _selectedFolder,
                        hint: const Text('Select Folder'),
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: [
                          DropdownMenuItem<FolderModel?>(
                            value: null,
                            child: Row(
                              children: const [
                                Icon(Icons.folder_off,
                                    size: 18, color: Colors.grey),
                                SizedBox(width: 8),
                                Text('No Folder',
                                    style: TextStyle(color: Colors.grey)),
                              ],
                            ),
                          ),
                          ..._folders.map((folder) {
                            return DropdownMenuItem<FolderModel?>(
                              value: folder,
                              child: Text(folder.name),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedFolder = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _createNewFolder,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.blue.shade300),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add,
                                size: 20, color: Colors.blue.shade600),
                            const SizedBox(width: 8),
                            Text(
                              'Create New Folder',
                              style: TextStyle(
                                color: Colors.blue.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Content Card with gradient and animated styling
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.fromARGB(255, 6, 49, 242),
                      Color(0xFF764ba2),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color.fromARGB(255, 8, 51, 239).withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(3),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Stack(
                      children: [
                        // Lined background
                        Positioned.fill(
                          child: CustomPaint(
                            painter: LinedPaperPainter(
                              lineColor: Colors.blue.withOpacity(0.25),
                              lineHeight: realLineHeight, // Use measured line height for perfect alignment
                              baselineOffset: baselineOffset, // Use measured baseline offset for perfect alignment
                            ),
                          ),
                        ),

                        // Decorative icon
                        Positioned(
                          top: 8,
                          right: 8,
                          child: AnimatedOpacity(
                            opacity: _contentController.text.isNotEmpty ? 1.0 : 0.3,
                            duration: const Duration(milliseconds: 300),
                            child: Icon(
                              Icons.edit_note,
                              size: 32,
                              color: Colors.blue.shade300,
                            ),
                          ),
                        ),

                        // TextField
                        Positioned.fill(
                          child: TextField(
                            controller: _contentController,
                            keyboardType: TextInputType.multiline,
                            maxLines: null,
                            scrollPhysics: const ClampingScrollPhysics(),
                            decoration: const InputDecoration(
                              hintText: 'Write your amazing note here...',
                              hintStyle: TextStyle(
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                              border: InputBorder.none,
                              isCollapsed: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: const TextStyle(
                              fontFamily: 'RobotoSlab',
                              fontSize: 16,
                              height: 1.75,
                              color: Colors.black87,
                            ),
                            strutStyle: const StrutStyle(
                              height: 1.75,
                              forceStrutHeight: true,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}

// Custom painter for lined paper effect
class LinedPaperPainter extends CustomPainter {
  final Color lineColor;
  final double lineHeight;
  final double baselineOffset;

  LinedPaperPainter({
    this.lineColor = Colors.grey,
    required this.lineHeight,
    required this.baselineOffset,
  });

  //LinedPaperPainter({this.lineColor = Colors.grey, this.lineHeight = 24, this.topPadding = 0.0});


  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;

    double y = baselineOffset; // Start from the baseline offset to align with text
    
    while (y < size.height) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      y += lineHeight;
    }
  }


  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
