import 'package:flutter/material.dart';
import '../../domain/models/folder_model.dart';
import '../../../../core/database/db_helper.dart';

class FoldersPage extends StatefulWidget {
  const FoldersPage({super.key});

  @override
  State<FoldersPage> createState() => _FoldersPageState();
}

class _FoldersPageState extends State<FoldersPage> {
  final DBHelper _dbHelper = DBHelper();
  List<FolderModel> _folders = [];

  @override
  void initState() {
    super.initState();
    _loadFolders();
  }

  Future<void> _loadFolders() async {
    final folders = await _dbHelper.getFolders();
    setState(() {
      _folders = folders;
    });
  }

  Future<void> _addFolder() async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController colorController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Folder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Folder Name'),
            ),
            TextField(
              controller: colorController,
              decoration: const InputDecoration(labelText: 'Color (hex)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final folder = FolderModel(
                  id: DateTime.now().toString(),
                  name: nameController.text,
                  color: int.tryParse(colorController.text) ?? Colors.blue.value,
                  createdAt: DateTime.now(),
                );
                await _dbHelper.insertFolder(folder);
                _loadFolders();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _editFolder(FolderModel folder) async {
    final TextEditingController nameController = TextEditingController(text: folder.name);
    final TextEditingController colorController = TextEditingController(text: folder.color.toString());

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Folder'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Folder Name'),
            ),
            TextField(
              controller: colorController,
              decoration: const InputDecoration(labelText: 'Color (hex)'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final updatedFolder = folder.copyWith(
                  name: nameController.text,
                  color: int.tryParse(colorController.text) ?? folder.color,
                );
                await _dbHelper.updateFolder(updatedFolder);
                _loadFolders();
                Navigator.pop(context);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _deleteFolder(String id) async {
    await _dbHelper.deleteFolder(id);
    _loadFolders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Folders')),
      body: _folders.isEmpty
          ? const Center(child: Text('No folders yet'))
          : ListView.builder(
              itemCount: _folders.length,
              itemBuilder: (context, index) {
                final folder = _folders[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(folder.color),
                      child: const Icon(Icons.folder, color: Colors.white),
                    ),
                    title: Text(folder.name),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editFolder(folder);
                        } else if (value == 'delete') {
                          _deleteFolder(folder.id);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addFolder,
        child: const Icon(Icons.add),
      ),
    );
  }
}
