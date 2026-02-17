import 'package:flutter/material.dart';
import '../../domain/models/tag_model.dart';
import '../../../../core/database/db_helper.dart';

class TagsPage extends StatefulWidget {
  const TagsPage({super.key});

  @override
  State<TagsPage> createState() => _TagsPageState();
}

class _TagsPageState extends State<TagsPage> {
  final DBHelper _dbHelper = DBHelper();
  List<TagModel> _tags = [];

  @override
  void initState() {
    super.initState();
    _loadTags();
  }

  Future<void> _loadTags() async {
    final tags = await _dbHelper.getTags();
    setState(() {
      _tags = tags;
    });
  }

  Future<void> _addTag() async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController colorController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Tag'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Tag Name'),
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
                final tag = TagModel(
                  id: DateTime.now().toString(),
                  name: nameController.text,
                  color: int.tryParse(colorController.text) ?? Colors.blue.value,
                  createdAt: DateTime.now(),
                );
                await _dbHelper.insertTag(tag);
                _loadTags();
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _editTag(TagModel tag) async {
    final TextEditingController nameController = TextEditingController(text: tag.name);
    final TextEditingController colorController = TextEditingController(text: tag.color.toString());

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Tag'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Tag Name'),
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
                final updatedTag = tag.copyWith(
                  name: nameController.text,
                  color: int.tryParse(colorController.text) ?? tag.color,
                );
                await _dbHelper.updateTag(updatedTag);
                _loadTags();
                Navigator.pop(context);
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _deleteTag(String id) async {
    await _dbHelper.deleteTag(id);
    _loadTags();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tags')),
      body: _tags.isEmpty
          ? const Center(child: Text('No tags yet'))
          : ListView.builder(
              itemCount: _tags.length,
              itemBuilder: (context, index) {
                final tag = _tags[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(tag.color),
                      child: const Icon(Icons.tag, color: Colors.white),
                    ),
                    title: Text(tag.name),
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
                          _editTag(tag);
                        } else if (value == 'delete') {
                          _deleteTag(tag.id);
                        }
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTag,
        child: const Icon(Icons.add),
      ),
    );
  }
}
