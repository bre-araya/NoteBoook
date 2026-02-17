import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/notes/presentation/pages/notes_page.dart';
import 'features/auth/presentation/lock_screen.dart';

void main() {
  runApp(const SmartNotebookApp());
}

class SmartNotebookApp extends StatelessWidget {
  const SmartNotebookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Notebook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => const LockScreen(),
        '/notes': (context) => const NotesPage(),
      },
    );
  }
}
