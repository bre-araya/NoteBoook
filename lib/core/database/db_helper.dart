import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../features/notes/domain/models/note_model.dart';
import '../../features/notes/domain/models/folder_model.dart';
import '../../features/notes/domain/models/tag_model.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'notes.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notes(
        id TEXT PRIMARY KEY,
        title TEXT,
        content TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        tags TEXT,
        folderId TEXT,
        images TEXT,
        voicePath TEXT,
        isLocked INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE folders(
        id TEXT PRIMARY KEY,
        name TEXT,
        color INTEGER,
        createdAt TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE tags(
        id TEXT PRIMARY KEY,
        name TEXT,
        color INTEGER,
        createdAt TEXT
      )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE notes ADD COLUMN updatedAt TEXT');
      await db.execute('ALTER TABLE notes ADD COLUMN tags TEXT');
      await db.execute('ALTER TABLE notes ADD COLUMN folderId TEXT');
      await db.execute('ALTER TABLE notes ADD COLUMN images TEXT');
      await db.execute('ALTER TABLE notes ADD COLUMN voicePath TEXT');
      await db.execute('ALTER TABLE notes ADD COLUMN isLocked INTEGER DEFAULT 0');
      await db.execute('''
        CREATE TABLE folders(
          id TEXT PRIMARY KEY,
          name TEXT,
          color INTEGER,
          createdAt TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE tags(
          id TEXT PRIMARY KEY,
          name TEXT,
          color INTEGER,
          createdAt TEXT
        )
      ''');
    }
  }

  // CRUD Operations for Notes
  Future<void> insertNote(NoteModel note) async {
    final db = await database;
    await db.insert(
      'notes',
      {
        'id': note.id,
        'title': note.title,
        'content': note.content,
        'createdAt': note.createdAt.toIso8601String(),
        'updatedAt': note.updatedAt?.toIso8601String(),
        'tags': note.tags.join(','),
        'folderId': note.folderId,
        'images': note.images.join(','),
        'voicePath': note.voicePath,
        'isLocked': note.isLocked ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<NoteModel>> getNotes() async {
    final db = await database;
    final maps = await db.query('notes', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) {
      return NoteModel(
        id: maps[i]['id'] as String,
        title: maps[i]['title'] as String,
        content: maps[i]['content'] as String,
        createdAt: DateTime.parse(maps[i]['createdAt'] as String),
        updatedAt: maps[i]['updatedAt'] != null ? DateTime.parse(maps[i]['updatedAt'] as String) : null,
        tags: (maps[i]['tags'] as String?)?.split(',').where((e) => e.isNotEmpty).toList() ?? [],
        folderId: maps[i]['folderId'] as String?,
        images: (maps[i]['images'] as String?)?.split(',').where((e) => e.isNotEmpty).toList() ?? [],
        voicePath: maps[i]['voicePath'] as String?,
        isLocked: (maps[i]['isLocked'] as int?) == 1,
      );
    });
  }

  Future<void> updateNote(NoteModel note) async {
    final db = await database;
    await db.update(
      'notes',
      {
        'title': note.title,
        'content': note.content,
        'updatedAt': DateTime.now().toIso8601String(),
        'tags': note.tags.join(','),
        'folderId': note.folderId,
        'images': note.images.join(','),
        'voicePath': note.voicePath,
        'isLocked': note.isLocked ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // CRUD Operations for Folders
  Future<void> insertFolder(FolderModel folder) async {
    final db = await database;
    await db.insert(
      'folders',
      {
        'id': folder.id,
        'name': folder.name,
        'color': folder.color,
        'createdAt': folder.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FolderModel>> getFolders() async {
    final db = await database;
    final maps = await db.query('folders', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) {
      return FolderModel(
        id: maps[i]['id'] as String,
        name: maps[i]['name'] as String,
        color: maps[i]['color'] as int,
        createdAt: DateTime.parse(maps[i]['createdAt'] as String),
      );
    });
  }

  Future<void> updateFolder(FolderModel folder) async {
    final db = await database;
    await db.update(
      'folders',
      {
        'name': folder.name,
        'color': folder.color,
      },
      where: 'id = ?',
      whereArgs: [folder.id],
    );
  }

  Future<void> deleteFolder(String id) async {
    final db = await database;
    await db.delete(
      'folders',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Operations for Tags
  Future<void> insertTag(TagModel tag) async {
    final db = await database;
    await db.insert(
      'tags',
      {
        'id': tag.id,
        'name': tag.name,
        'color': tag.color,
        'createdAt': tag.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TagModel>> getTags() async {
    final db = await database;
    final maps = await db.query('tags', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) {
      return TagModel(
        id: maps[i]['id'] as String,
        name: maps[i]['name'] as String,
        color: maps[i]['color'] as int,
        createdAt: DateTime.parse(maps[i]['createdAt'] as String),
      );
    });
  }

  Future<void> updateTag(TagModel tag) async {
    final db = await database;
    await db.update(
      'tags',
      {
        'name': tag.name,
        'color': tag.color,
      },
      where: 'id = ?',
      whereArgs: [tag.id],
    );
  }

  Future<void> deleteTag(String id) async {
    final db = await database;
    await db.delete(
      'tags',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteNote(String id) async {
    final db = await database;
    await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
