import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const CampusCompanionApp());

/// -------- Preference Keys (single source of truth) --------
class PrefsKeys {
  static const darkMode = 'dark_mode';
  static const department = 'preferred_department';
  static const language = 'preferred_language';
}

const List<String> departments = [
  'Computer Science',
  'Software Engineering',
  'Electrical Engineering',
  'Business Administration',
  'Mathematics',
];

const List<String> languages = ['English', 'Urdu', 'Arabic', 'French'];

class CampusCompanionApp extends StatefulWidget {
  const CampusCompanionApp({super.key});
  @override
  State<CampusCompanionApp> createState() => _CampusCompanionAppState();
}

class _CampusCompanionAppState extends State<CampusCompanionApp> {
  // ---- In-memory state ----
  bool _darkMode = false;
  String _department = departments.first;
  String _language = languages.first;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadAll(); // load saved values on start
  }

  // =====================================================
  //  LOAD  (runs once on app start)
  // =====================================================
  Future<void> _loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _darkMode = prefs.getBool(PrefsKeys.darkMode) ?? false;
      _department = prefs.getString(PrefsKeys.department) ?? departments.first;
      _language = prefs.getString(PrefsKeys.language) ?? languages.first;
      _loaded = true;
    });
  }

  // =====================================================
  //  SAVE  (runs on every change)
  // =====================================================
  Future<void> _saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(PrefsKeys.darkMode, value);
    setState(() => _darkMode = value);
  }

  Future<void> _saveDepartment(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PrefsKeys.department, value);
    setState(() => _department = value);
  }

  Future<void> _saveLanguage(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(PrefsKeys.language, value);
    setState(() => _language = value);
  }

  // =====================================================
  //  CLEAR ALL
  // =====================================================
  Future<void> _clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    setState(() {
      _darkMode = false;
      _department = departments.first;
      _language = languages.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Loading splash while reading disk (prevents theme flash)
    if (!_loaded) {
      return const MaterialApp(
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp(
      title: 'Campus Companion',
      debugShowCheckedModeBanner: false,
      theme: _darkMode
          ? ThemeData.dark(useMaterial3: true)
          : ThemeData.light(useMaterial3: true),
      home: SettingsScreen(
        darkMode: _darkMode,
        department: _department,
        language: _language,
        onDarkModeChanged: _saveDarkMode,
        onDepartmentChanged: _saveDepartment,
        onLanguageChanged: _saveLanguage,
        onClearAll: _clearAll,
      ),
    );
  }
}

// =========================================================
//  SETTINGS SCREEN
// =========================================================
class SettingsScreen extends StatelessWidget {
  final bool darkMode;
  final String department;
  final String language;
  final ValueChanged<bool> onDarkModeChanged;
  final ValueChanged<String> onDepartmentChanged;
  final ValueChanged<String> onLanguageChanged;
  final Future<void> Function() onClearAll;

  const SettingsScreen({
    super.key,
    required this.darkMode,
    required this.department,
    required this.language,
    required this.onDarkModeChanged,
    required this.onDepartmentChanged,
    required this.onLanguageChanged,
    required this.onClearAll,
  });

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear All Preferences?'),
        content: const Text(
          'Dark Mode, Department and Language will reset to defaults. '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await onClearAll();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All preferences cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---- Live preview of what is currently saved ----
          Card(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Currently Saved',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Dark Mode : ${darkMode ? "ON" : "OFF"}'),
                  Text('Department : $department'),
                  Text('Language : $language'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ---- PREFERENCE 1: Dark Mode ----
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode),
            title: const Text('Dark Mode'),
            subtitle: const Text('Theme preference'),
            value: darkMode,
            onChanged: onDarkModeChanged,
          ),
          const Divider(),

          // ---- PREFERENCE 2: Department ----
          ListTile(
            leading: const Icon(Icons.school),
            title: const Text('Preferred Department'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: DropdownButton<String>(
                isExpanded: true,
                value: department,
                items: departments
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) onDepartmentChanged(v);
                },
              ),
            ),
          ),
          const Divider(),

          // ---- PREFERENCE 3: Language ----
          ListTile(
            leading: const Icon(Icons.language),
            title: const Text('Language'),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: DropdownButton<String>(
                isExpanded: true,
                value: language,
                items: languages
                    .map((l) => DropdownMenuItem(value: l, child: Text(l)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) onLanguageChanged(v);
                },
              ),
            ),
          ),
          const SizedBox(height: 32),

          // ---- Clear ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.delete_forever),
              label: const Text('Clear All Preferences'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: () => _confirmClear(context),
            ),
          ),
        ],
      ),
    );
  }
}