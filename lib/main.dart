import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _background = Color(0xFF101214);
const _surface = Color(0xFF1B1E22);
const _yellow = Color(0xFFF0B90B);
const _muted = Color(0xFF9BA1A8);

void main() {
  runApp(const RoutineNotesApp());
}

class RoutineNotesApp extends StatelessWidget {
  const RoutineNotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daymark',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _background,
        colorScheme: const ColorScheme.dark(
          primary: _yellow,
          secondary: _yellow,
          surface: _surface,
          onPrimary: Colors.black,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          color: _surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF2D3136)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _yellow),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: _yellow,
          foregroundColor: Colors.black,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: _surface,
          indicatorColor: _yellow.withValues(alpha: 0.18),
          labelTextStyle: WidgetStateProperty.resolveWith(
            (states) => TextStyle(
              color: states.contains(WidgetState.selected) ? _yellow : _muted,
              fontSize: 11,
            ),
          ),
        ),
        useMaterial3: true,
      ),
      home: const _AppLoader(),
    );
  }
}

class _AppLoader extends StatefulWidget {
  const _AppLoader();

  @override
  State<_AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<_AppLoader> {
  late Future<_AppData> _load;

  @override
  void initState() {
    super.initState();
    _load = _AppData.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_AppData>(
      future: _load,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, color: _yellow, size: 40),
                    const SizedBox(height: 12),
                    const Text('Your saved data could not be loaded.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => setState(() {
                        _load = _AppData.load();
                      }),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: _yellow)),
          );
        }
        return _LoginScreen(data: snapshot.data!);
      },
    );
  }
}

class _AppData {
  _AppData({
    required this.courses,
    required this.schedule,
    required this.goals,
    required this.plans,
    required this.reminders,
  });

  final List<_Course> courses;
  final List<_ScheduleItem> schedule;
  final List<_Goal> goals;
  final List<_Plan> plans;
  final List<_Reminder> reminders;

  static const _storageKey = 'daymark_app_data_v1';

  static Future<_AppData> load() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(_storageKey);
    if (stored == null) return _AppData.sample();

    final decoded = jsonDecode(stored) as Map<String, dynamic>;
    return _AppData(
      courses: _readList(decoded, 'courses', _Course.fromJson),
      schedule: _readList(decoded, 'schedule', _ScheduleItem.fromJson),
      goals: _readList(decoded, 'goals', _Goal.fromJson),
      plans: _readList(decoded, 'plans', _Plan.fromJson),
      reminders: _readList(decoded, 'reminders', _Reminder.fromJson),
    );
  }

  static List<T> _readList<T>(
    Map<String, dynamic> data,
    String key,
    T Function(Map<String, dynamic>) decode,
  ) {
    final values = data[key] as List<dynamic>? ?? [];
    return values
        .map((value) => decode(value as Map<String, dynamic>))
        .toList();
  }

  static _AppData sample() {
    final tomorrow = DateUtils.dateOnly(DateTime.now())
        .add(const Duration(days: 1));
    return _AppData(
      courses: [
        _Course(id: _newId(), name: 'Programming', code: 'IT201'),
        _Course(id: _newId(), name: 'Database Systems', code: 'IT202'),
        _Course(id: _newId(), name: 'User Experience Design', code: 'IT203'),
      ],
      schedule: [
        _ScheduleItem(
          id: _newId(),
          time: '08:30',
          activity: 'Review lecture notes',
          why: 'Start the day with a clear picture of what you learned.',
          action: 'Read yesterday’s notes and write down one question.',
        ),
        _ScheduleItem(
          id: _newId(),
          time: '10:00',
          activity: 'Programming practice',
          why:
              'Small, regular practice builds stronger problem-solving skills.',
          action: 'Complete one exercise from this week’s lab.',
        ),
        _ScheduleItem(
          id: _newId(),
          time: '14:00',
          activity: 'Focused study session',
          why: 'A dedicated block makes room for deeper learning.',
          action: 'Study one topic for 45 minutes, then take a short break.',
        ),
      ],
      goals: [],
      plans: [
        _Plan(
          id: _newId(),
          title: 'Prepare for tomorrow’s classes',
          description: 'Pack notes and review the lecture outline.',
          dateTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 19),
        ),
      ],
      reminders: [],
    );
  }

  Map<String, dynamic> toJson() => {
    'courses': courses.map((item) => item.toJson()).toList(),
    'schedule': schedule.map((item) => item.toJson()).toList(),
    'goals': goals.map((item) => item.toJson()).toList(),
    'plans': plans.map((item) => item.toJson()).toList(),
    'reminders': reminders.map((item) => item.toJson()).toList(),
  };

  Future<void> save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_storageKey, jsonEncode(toJson()));
  }
}

String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

class _Course {
  _Course({required this.id, required this.name, required this.code});
  final String id;
  String name;
  String code;
  final List<_Note> notes = [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'code': code,
    'notes': notes.map((note) => note.toJson()).toList(),
  };

  static _Course fromJson(Map<String, dynamic> json) {
    final course = _Course(
      id: json['id'] as String,
      name: json['name'] as String,
      code: json['code'] as String? ?? '',
    );
    course.notes.addAll(
      (json['notes'] as List<dynamic>? ?? []).map(
        (note) => _Note.fromJson(note as Map<String, dynamic>),
      ),
    );
    return course;
  }
}

class _Note {
  _Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });
  final String id;
  String title;
  String body;
  DateTime updatedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
  };

  static _Note fromJson(Map<String, dynamic> json) => _Note(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}

class _ScheduleItem {
  _ScheduleItem({
    required this.id,
    required this.time,
    required this.activity,
    required this.why,
    required this.action,
  });
  final String id;
  String time;
  String activity;
  String why;
  String action;

  Map<String, dynamic> toJson() => {
    'id': id,
    'time': time,
    'activity': activity,
    'why': why,
    'action': action,
  };

  static _ScheduleItem fromJson(Map<String, dynamic> json) => _ScheduleItem(
    id: json['id'] as String,
    time: json['time'] as String,
    activity: json['activity'] as String,
    why: json['why'] as String,
    action: json['action'] as String,
  );
}

class _Goal {
  _Goal({
    required this.id,
    required this.title,
    required this.details,
    required this.period,
    this.isComplete = false,
  });
  final String id;
  String title;
  String details;
  String period;
  bool isComplete;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'details': details,
    'period': period,
    'isComplete': isComplete,
  };

  static _Goal fromJson(Map<String, dynamic> json) => _Goal(
    id: json['id'] as String,
    title: json['title'] as String,
    details: json['details'] as String,
    period: json['period'] as String,
    isComplete: json['isComplete'] as bool? ?? false,
  );
}

class _Plan {
  _Plan({
    required this.id,
    required this.title,
    required this.description,
    required this.dateTime,
  });
  final String id;
  String title;
  String description;
  DateTime dateTime;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'dateTime': dateTime.toIso8601String(),
  };

  static _Plan fromJson(Map<String, dynamic> json) => _Plan(
    id: json['id'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    dateTime: DateTime.parse(json['dateTime'] as String),
  );
}

class _Reminder {
  _Reminder({
    required this.id,
    required this.title,
    required this.dateTime,
    this.isComplete = false,
  });
  final String id;
  String title;
  DateTime dateTime;
  bool isComplete;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'dateTime': dateTime.toIso8601String(),
    'isComplete': isComplete,
  };

  static _Reminder fromJson(Map<String, dynamic> json) => _Reminder(
    id: json['id'] as String,
    title: json['title'] as String,
    dateTime: DateTime.parse(json['dateTime'] as String),
    isComplete: json['isComplete'] as bool? ?? false,
  );
}

class _LoginScreen extends StatefulWidget {
  const _LoginScreen({required this.data});
  final _AppData data;

  @override
  State<_LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<_LoginScreen> {
  void _openApp() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => _HomeScreen(data: widget.data)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _yellow.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: _yellow,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Make today\ncount.',
                    style: Theme.of(context).textTheme.headlineLarge
                        ?.copyWith(fontWeight: FontWeight.w700, height: 1.1),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'A calm space for your study routine, notes and plans.',
                    style: TextStyle(color: _muted, height: 1.5),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: _openApp,
                      child: const Text(
                        'Continue as guest',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeScreen extends StatefulWidget {
  const _HomeScreen({required this.data});
  final _AppData data;

  @override
  State<_HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<_HomeScreen> {
  int _tab = 0;
  _AppData get data => widget.data;

  Future<void> _save() async {
    try {
      await data.save();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your changes: $error')),
      );
    }
    if (mounted) setState(() {});
  }

  void _changed() => unawaited(_save());

  Future<void> _addReminder({
    required String suggestedTitle,
    DateTime? suggestedDate,
  }) async {
    final reminder = await showDialog<_Reminder>(
      context: context,
      builder: (_) => _ReminderDialog(
        suggestedTitle: suggestedTitle,
        suggestedDate: suggestedDate,
      ),
    );
    if (reminder == null) return;
    data.reminders.add(reminder);
    _changed();
  }

  Future<void> _showReminders() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            _RemindersScreen(reminders: data.reminders, onChanged: _changed),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['Courses', 'Schedule', 'Goals', 'Plans'];
    final pages = [
      _CoursesScreen(data: data, onChanged: _changed),
      _ScheduleScreen(
        data: data,
        onChanged: _changed,
        onAddReminder: _addReminder,
      ),
      _GoalsScreen(data: data, onChanged: _changed),
      _PlansScreen(
        data: data,
        onChanged: _changed,
        onAddReminder: _addReminder,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_tab],
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Reminders',
            onPressed: _showReminders,
            icon: Badge(
              isLabelVisible: data.reminders.any((item) => !item.isComplete),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Courses',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded),
            label: 'Schedule',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag_rounded),
            label: 'Goals',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note_rounded),
            label: 'Plans',
          ),
        ],
      ),
    );
  }
}

class _CoursesScreen extends StatelessWidget {
  const _CoursesScreen({required this.data, required this.onChanged});
  final _AppData data;
  final VoidCallback onChanged;

  Future<void> _addCourse(BuildContext context) async {
    final result = await _showTextForm(
      context,
      title: 'Add course',
      fields: const [
        _FormFieldSpec('Course name', required: true),
        _FormFieldSpec('Course code'),
      ],
      submitLabel: 'Add course',
    );
    if (result == null) return;
    data.courses.add(_Course(id: _newId(), name: result[0], code: result[1]));
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your study space',
              style: TextStyle(color: _muted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: data.courses.isEmpty
                  ? _EmptyState(
                      icon: Icons.menu_book_outlined,
                      title: 'No courses yet',
                      message: 'Add a course to start keeping your study notes together.',
                      action: FilledButton.icon(
                        onPressed: () => _addCourse(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add a course'),
                      ),
                    )
                  : ListView.separated(
                      itemCount: data.courses.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final course = data.courses[index];
                        return Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 8,
                            ),
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFF2D2A1C),
                              child: Icon(Icons.book_outlined, color: _yellow),
                            ),
                            title: Text(
                              course.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${course.code.isEmpty ? 'Course' : course.code} · ${course.notes.length} notes',
                              style: const TextStyle(color: _muted),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value != 'delete') return;
                                final confirmed = await _confirmDelete(
                                  context,
                                  'Delete course?',
                                  'This also deletes all notes in ${course.name}.',
                                );
                                if (confirmed) {
                                  data.courses.remove(course);
                                  onChanged();
                                }
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete course'),
                                ),
                              ],
                            ),
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => _NotesScreen(
                                    course: course,
                                    onChanged: onChanged,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-course',
        onPressed: () => _addCourse(context),
        tooltip: 'Add course',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _NotesScreen extends StatelessWidget {
  const _NotesScreen({required this.course, required this.onChanged});
  final _Course course;
  final VoidCallback onChanged;

  Future<void> _editNote(BuildContext context, [_Note? note]) async {
    final result = await _showTextForm(
      context,
      title: note == null ? 'New study note' : 'Edit study note',
      fields: [
        _FormFieldSpec('Title', initial: note?.title ?? '', required: true),
        _FormFieldSpec(
          'Note',
          initial: note?.body ?? '',
          required: true,
          multiline: true,
        ),
      ],
      submitLabel: note == null ? 'Save note' : 'Save changes',
    );
    if (result == null) return;
    if (note == null) {
      course.notes.insert(
        0,
        _Note(
          id: _newId(),
          title: result[0],
          body: result[1],
          updatedAt: DateTime.now(),
        ),
      );
    } else {
      note
        ..title = result[0]
        ..body = result[1]
        ..updatedAt = DateTime.now();
    }
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(course.name),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: course.notes.isEmpty
          ? _EmptyState(
              icon: Icons.sticky_note_2_outlined,
              title: 'No notes yet',
              message:
                  'Keep useful explanations and ideas for this course here.',
              action: FilledButton.icon(
                onPressed: () => _editNote(context),
                icon: const Icon(Icons.add),
                label: const Text('Write a note'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 90),
              itemCount: course.notes.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final note = course.notes[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                note.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Edit note',
                              onPressed: () => _editNote(context, note),
                              icon: const Icon(Icons.edit_outlined, size: 20),
                            ),
                            IconButton(
                              tooltip: 'Delete note',
                              onPressed: () async {
                                final confirmed = await _confirmDelete(
                                  context,
                                  'Delete note?',
                                  'This study note will be removed.',
                                );
                                if (confirmed) {
                                  course.notes.remove(note);
                                  onChanged();
                                }
                              },
                              icon: const Icon(Icons.delete_outline, size: 20),
                            ),
                          ],
                        ),
                        Text(
                          _formatDate(note.updatedAt),
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                        const SizedBox(height: 10),
                        Text(note.body, style: const TextStyle(height: 1.5)),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-note',
        onPressed: () => _editNote(context),
        tooltip: 'Write a note',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _ScheduleScreen extends StatelessWidget {
  const _ScheduleScreen({
    required this.data,
    required this.onChanged,
    required this.onAddReminder,
  });
  final _AppData data;
  final VoidCallback onChanged;
  final Future<void> Function({
    required String suggestedTitle,
    DateTime? suggestedDate,
  })
  onAddReminder;

  Future<void> _editAction(BuildContext context, _ScheduleItem item) async {
    final result = await _showTextForm(
      context,
      title: 'What to do',
      fields: [
        _FormFieldSpec('Action note', initial: item.action, multiline: true),
      ],
      submitLabel: 'Save',
    );
    if (result == null) return;
    item.action = result[0];
    onChanged();
  }

  Future<void> _addScheduleItem(BuildContext context) async {
    final result = await _showTextForm(
      context,
      title: 'Add schedule',
      fields: const [
        _FormFieldSpec('Time', required: true),
        _FormFieldSpec('Activity', required: true),
        _FormFieldSpec('Why it matters', required: true, multiline: true),
        _FormFieldSpec('Action note', multiline: true),
      ],
      submitLabel: 'Add schedule',
    );
    if (result == null) return;
    data.schedule.add(
      _ScheduleItem(
        id: _newId(),
        time: result[0],
        activity: result[1],
        why: result[2],
        action: result[3],
      ),
    );
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: data.schedule.isEmpty
          ? _EmptyState(
              icon: Icons.calendar_today_outlined,
              title: 'Your schedule is clear',
              message: 'Add a schedule activity to plan your study routine.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                const Text(
                  'A steady routine, one step at a time.',
                  style: TextStyle(color: _muted),
                ),
                const SizedBox(height: 14),
                for (final item in data.schedule)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _LabeledText(label: 'TIME', text: item.time),
                          const SizedBox(height: 10),
                          _LabeledText(label: 'ACTIVITY', text: item.activity),
                          const SizedBox(height: 10),
                          _LabeledText(
                            label: 'WHY IT MATTERS',
                            text: item.why,
                            muted: true,
                          ),
                          const SizedBox(height: 14),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF25271F),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(
                                  Icons.check_circle_outline,
                                  color: _yellow,
                                  size: 19,
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'WHAT TO DO',
                                        style: TextStyle(
                                          color: _yellow,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 11,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.action.isEmpty
                                            ? 'Add an action note for this activity.'
                                            : item.action,
                                        style: const TextStyle(height: 1.4),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            children: [
                              TextButton.icon(
                                onPressed: () => _editAction(context, item),
                                icon: const Icon(
                                  Icons.note_alt_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  item.action.isEmpty
                                      ? 'Add note'
                                      : 'Edit note',
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => onAddReminder(
                                  suggestedTitle: item.activity,
                                ),
                                icon: const Icon(
                                  Icons.notifications_active_outlined,
                                  size: 18,
                                ),
                                label: const Text('Add reminder'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addScheduleItem(context),
        tooltip: 'Add schedule',
        icon: const Icon(Icons.add),
        label: const Text('Add schedule'),
      ),
    );
  }
}

class _GoalsScreen extends StatelessWidget {
  const _GoalsScreen({required this.data, required this.onChanged});
  final _AppData data;
  final VoidCallback onChanged;

  static const _periods = ['Weekly', 'Monthly', 'Yearly'];

  Future<void> _addGoal(BuildContext context) async {
    final result = await showDialog<_GoalFormResult>(
      context: context,
      builder: (_) => const _GoalDialog(),
    );
    if (result == null) return;
    data.goals.add(
      _Goal(
        id: _newId(),
        title: result.title,
        details: result.details,
        period: result.period,
      ),
    );
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: _periods.length,
      child: Scaffold(
        body: Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 6, 20, 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Choose a horizon and make progress.',
                  style: TextStyle(color: _muted),
                ),
              ),
            ),
            TabBar(
              tabs: _periods.map((period) => Tab(text: period)).toList(),
              labelColor: _yellow,
              unselectedLabelColor: _muted,
              indicatorColor: _yellow,
            ),
            Expanded(
              child: TabBarView(
                children: _periods.map((period) {
                  final goals = data.goals
                      .where((goal) => goal.period == period)
                      .toList();
                  if (goals.isEmpty) {
                    return _EmptyState(
                      icon: Icons.flag_outlined,
                      title: 'No $period goals',
                      message: 'Add a goal to give your study time direction.',
                      action: FilledButton.icon(
                        onPressed: () => _addGoal(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add a goal'),
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 90),
                    itemCount: goals.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final goal = goals[index];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.fromLTRB(
                            8,
                            6,
                            10,
                            6,
                          ),
                          leading: Checkbox(
                            value: goal.isComplete,
                            onChanged: (value) {
                              goal.isComplete = value ?? false;
                              onChanged();
                            },
                          ),
                          title: Text(
                            goal.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: goal.isComplete
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: goal.details.isEmpty
                              ? null
                              : Text(
                                  goal.details,
                                  style: const TextStyle(color: _muted),
                                ),
                          trailing: IconButton(
                            tooltip: 'Delete goal',
                            onPressed: () async {
                              final confirmed = await _confirmDelete(
                                context,
                                'Delete goal?',
                                'This goal will be removed.',
                              );
                              if (confirmed) {
                                data.goals.remove(goal);
                                onChanged();
                              }
                            },
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'add-goal',
          onPressed: () => _addGoal(context),
          tooltip: 'Add goal',
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _GoalFormResult {
  const _GoalFormResult(this.title, this.details, this.period);
  final String title;
  final String details;
  final String period;
}

class _GoalDialog extends StatefulWidget {
  const _GoalDialog();

  @override
  State<_GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<_GoalDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _details = TextEditingController();
  String _period = 'Weekly';

  @override
  void dispose() {
    _title.dispose();
    _details.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a goal'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Goal'),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _details,
                decoration: const InputDecoration(
                  labelText: 'Details (optional)',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _period,
                decoration: const InputDecoration(labelText: 'Time period'),
                items: const [
                  DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
                  DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                  DropdownMenuItem(value: 'Yearly', child: Text('Yearly')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _period = value);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _GoalFormResult(
                _title.text.trim(),
                _details.text.trim(),
                _period,
              ),
            );
          },
          child: const Text('Add goal'),
        ),
      ],
    );
  }
}

class _PlansScreen extends StatelessWidget {
  const _PlansScreen({
    required this.data,
    required this.onChanged,
    required this.onAddReminder,
  });
  final _AppData data;
  final VoidCallback onChanged;
  final Future<void> Function({
    required String suggestedTitle,
    DateTime? suggestedDate,
  })
  onAddReminder;

  Future<void> _addPlan(BuildContext context) async {
    final result = await showDialog<_PlanFormResult>(
      context: context,
      builder: (_) => const _PlanDialog(),
    );
    if (result == null) return;
    data.plans.add(
      _Plan(
        id: _newId(),
        title: result.title,
        description: result.description,
        dateTime: result.dateTime,
      ),
    );
    onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final plans = [...data.plans]
      ..sort((first, second) => first.dateTime.compareTo(second.dateTime));
    return Scaffold(
      body: plans.isEmpty
          ? _EmptyState(
              icon: Icons.event_note_outlined,
              title: 'Nothing planned yet',
              message: 'Add a plan for tomorrow or a date further ahead.',
              action: FilledButton.icon(
                onPressed: () => _addPlan(context),
                icon: const Icon(Icons.add),
                label: const Text('Add a plan'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 90),
              itemCount: plans.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final plan = plans[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.event_available_outlined,
                              color: _yellow,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    plan.title,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    _formatDateTime(plan.dateTime),
                                    style: const TextStyle(
                                      color: _yellow,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Delete plan',
                              onPressed: () async {
                                final confirmed = await _confirmDelete(
                                  context,
                                  'Delete plan?',
                                  'This plan will be removed.',
                                );
                                if (confirmed) {
                                  data.plans.remove(plan);
                                  onChanged();
                                }
                              },
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                        if (plan.description.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            plan.description,
                            style: const TextStyle(color: _muted, height: 1.4),
                          ),
                        ],
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () => onAddReminder(
                              suggestedTitle: plan.title,
                              suggestedDate: plan.dateTime,
                            ),
                            icon: const Icon(
                              Icons.notifications_active_outlined,
                              size: 18,
                            ),
                            label: const Text('Add reminder'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add-plan',
        onPressed: () => _addPlan(context),
        tooltip: 'Add plan',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _PlanFormResult {
  const _PlanFormResult(this.title, this.description, this.dateTime);
  final String title;
  final String description;
  final DateTime dateTime;
}

class _PlanDialog extends StatefulWidget {
  const _PlanDialog();

  @override
  State<_PlanDialog> createState() => _PlanDialogState();
}

class _PlanDialogState extends State<_PlanDialog> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  DateTime _date = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(context: context, initialTime: _time);
    if (selected != null) setState(() => _time = selected);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add a plan'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Plan title'),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                decoration: const InputDecoration(
                  labelText: 'Details (optional)',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              _PickerButton(
                icon: Icons.calendar_today_outlined,
                label: 'Date',
                value: _formatDate(_date),
                onPressed: _pickDate,
              ),
              _PickerButton(
                icon: Icons.schedule,
                label: 'Time',
                value: _time.format(context),
                onPressed: _pickTime,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _PlanFormResult(
                _title.text.trim(),
                _description.text.trim(),
                DateTime(
                  _date.year,
                  _date.month,
                  _date.day,
                  _time.hour,
                  _time.minute,
                ),
              ),
            );
          },
          child: const Text('Add plan'),
        ),
      ],
    );
  }
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog({required this.suggestedTitle, this.suggestedDate});
  final String suggestedTitle;
  final DateTime? suggestedDate;

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(
    text: widget.suggestedTitle,
  );
  late DateTime _date = widget.suggestedDate == null
      ? DateUtils.dateOnly(DateTime.now())
      : DateUtils.dateOnly(widget.suggestedDate!);
  late TimeOfDay _time = widget.suggestedDate == null
      ? TimeOfDay.now()
      : TimeOfDay.fromDateTime(widget.suggestedDate!);

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isBefore(DateUtils.dateOnly(DateTime.now()))
          ? DateUtils.dateOnly(DateTime.now())
          : _date,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (selected != null) setState(() => _date = selected);
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(context: context, initialTime: _time);
    if (selected != null) setState(() => _time = selected);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New reminder'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Reminder title'),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 12),
            _PickerButton(
              icon: Icons.calendar_today_outlined,
              label: 'Date',
              value: _formatDate(_date),
              onPressed: _pickDate,
            ),
            _PickerButton(
              icon: Icons.schedule,
              label: 'Time',
              value: _time.format(context),
              onPressed: _pickTime,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _Reminder(
                id: _newId(),
                title: _title.text.trim(),
                dateTime: DateTime(
                  _date.year,
                  _date.month,
                  _date.day,
                  _time.hour,
                  _time.minute,
                ),
              ),
            );
          },
          child: const Text('Save reminder'),
        ),
      ],
    );
  }
}

class _RemindersScreen extends StatelessWidget {
  const _RemindersScreen({required this.reminders, required this.onChanged});
  final List<_Reminder> reminders;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final sorted = [...reminders]
      ..sort((first, second) => first.dateTime.compareTo(second.dateTime));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: sorted.isEmpty
          ? const _EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'No reminders',
              message: 'Add reminders from a schedule activity or plan. They will be listed here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              itemCount: sorted.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final reminder = sorted[index];
                return Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: reminder.isComplete,
                      onChanged: (value) {
                        reminder.isComplete = value ?? false;
                        onChanged();
                      },
                    ),
                    title: Text(
                      reminder.title,
                      style: TextStyle(
                        decoration: reminder.isComplete
                            ? TextDecoration.lineThrough
                            : null,
                        color: reminder.isComplete ? _muted : null,
                      ),
                    ),
                    subtitle: Text(
                      _formatDateTime(reminder.dateTime),
                      style: const TextStyle(color: _muted),
                    ),
                    trailing: IconButton(
                      tooltip: 'Delete reminder',
                      onPressed: () async {
                        final confirmed = await _confirmDelete(
                          context,
                          'Delete reminder?',
                          'This reminder will be removed.',
                        );
                        if (confirmed) {
                          reminders.remove(reminder);
                          onChanged();
                        }
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _FormFieldSpec {
  const _FormFieldSpec(
    this.label, {
    this.initial = '',
    this.required = false,
    this.multiline = false,
  });
  final String label;
  final String initial;
  final bool required;
  final bool multiline;
}

Future<List<String>?> _showTextForm(
  BuildContext context, {
  required String title,
  required List<_FormFieldSpec> fields,
  required String submitLabel,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) =>
        _TextFormDialog(title: title, fields: fields, submitLabel: submitLabel),
  );
}

class _TextFormDialog extends StatefulWidget {
  const _TextFormDialog({
    required this.title,
    required this.fields,
    required this.submitLabel,
  });
  final String title;
  final List<_FormFieldSpec> fields;
  final String submitLabel;

  @override
  State<_TextFormDialog> createState() => _TextFormDialogState();
}

class _TextFormDialogState extends State<_TextFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final List<TextEditingController> _controllers = widget.fields
      .map((field) => TextEditingController(text: field.initial))
      .toList();

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var index = 0; index < widget.fields.length; index++) ...[
                if (index > 0) const SizedBox(height: 12),
                TextFormField(
                  controller: _controllers[index],
                  autofocus: index == 0,
                  maxLines: widget.fields[index].multiline ? 5 : 1,
                  minLines: widget.fields[index].multiline ? 3 : 1,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: widget.fields[index].label,
                    alignLabelWithHint: widget.fields[index].multiline,
                  ),
                  validator: widget.fields[index].required
                      ? _requiredValidator
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              _controllers.map((controller) => controller.text.trim()).toList(),
            );
          },
          child: Text(widget.submitLabel),
        ),
      ],
    );
  }
}

String? _requiredValidator(String? value) {
  if ((value ?? '').trim().isEmpty) return 'This field is required';
  return null;
}

Future<bool> _confirmDelete(
  BuildContext context,
  String title,
  String message,
) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFFB63B3B),
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return result ?? false;
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 42, color: _yellow),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, height: 1.45),
            ),
            if (action != null) ...[const SizedBox(height: 18), action!],
          ],
        ),
      ),
    );
  }
}

class _LabeledText extends StatelessWidget {
  const _LabeledText({
    required this.label,
    required this.text,
    this.muted = false,
  });
  final String label;
  final String text;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _yellow,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          text,
          style: TextStyle(
            color: muted ? _muted : null,
            height: 1.4,
            fontWeight: muted ? FontWeight.normal : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PickerButton extends StatelessWidget {
  const _PickerButton({
    required this.icon,
    required this.label,
    required this.value,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: _yellow),
      title: Text(label, style: const TextStyle(fontSize: 13, color: _muted)),
      subtitle: Text(value),
      trailing: const Icon(Icons.chevron_right),
      onTap: onPressed,
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

String _formatDateTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '${_formatDate(date)} · $hour:$minute';
}
