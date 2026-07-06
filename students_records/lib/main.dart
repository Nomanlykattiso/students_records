// main.dart
// The UI. This is where the user actually sees and taps things.

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'student.dart';

void main() => runApp(const RecordsApp());

class RecordsApp extends StatelessWidget {
  const RecordsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Student Records',
        theme: ThemeData(
          colorSchemeSeed: const Color(0xFF002060),
          useMaterial3: true,
        ),
        home: const StudentListPage(),
      );
}

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  final _dbh = DatabaseHelper.instance;
  List<Student> _students = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh(); // load students as soon as the page appears
  }

  // Re-reads everything from the database, then rebuilds the UI.
  // This is the key pattern: the database is the source of truth,
  // not some variable we update by hand.
  Future<void> _refresh() async {
    final data = await _dbh.allStudents();
    if (!mounted) return; // page might have closed while we were waiting
    setState(() {
      _students = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Student Records')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _students.isEmpty
              ? const Center(child: Text('No students yet — tap +'))
              : ListView.builder(
                  itemCount: _students.length,
                  itemBuilder: (context, i) {
                    final s = _students[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${s.level ~/ 100}')),
                      title: Text(s.fullName),
                      subtitle: Text('${s.indexNo} · ${s.programme}'),
                      onTap: () => _openForm(existing: s), // tap = edit
                      onLongPress: () => _confirmDelete(s), // hold = delete
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(), // no student passed in = add new
        child: const Icon(Icons.add),
      ),
    );
  }

  // Shows a bottom sheet with a form. Works for BOTH adding a new
  // student and editing an existing one, depending on whether
  // "existing" is null.
  Future<void> _openForm({Student? existing}) async {
    final indexCtrl = TextEditingController(text: existing?.indexNo ?? '');
    final nameCtrl = TextEditingController(text: existing?.fullName ?? '');
    final progCtrl = TextEditingController(text: existing?.programme ?? '');
    final levelCtrl =
        TextEditingController(text: existing?.level.toString() ?? '100');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              existing == null ? 'Add Student' : 'Edit Student',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            TextField(
              controller: indexCtrl,
              decoration: const InputDecoration(labelText: 'Index number'),
            ),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Full name'),
            ),
            TextField(
              controller: progCtrl,
              decoration: const InputDecoration(labelText: 'Programme'),
            ),
            TextField(
              controller: levelCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Level (100-400)'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
                final student = Student(
                  id: existing?.id,
                  indexNo: indexCtrl.text.trim(),
                  fullName: nameCtrl.text.trim(),
                  programme: progCtrl.text.trim(),
                  level: int.tryParse(levelCtrl.text) ?? 100,
                );

                if (existing == null) {
                  await _dbh.insertStudent(student);
                } else {
                  await _dbh.updateStudent(student);
                }

                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Save' : 'Update'),
            ),
          ],
        ),
      ),
    );

    _refresh(); // re-query the database so the list reflects the change
  }

  Future<void> _confirmDelete(Student s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${s.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await _dbh.deleteStudent(s.id!);
      _refresh();
    }
  }
}