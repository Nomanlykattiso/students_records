// database_helper.dart
// This class is the ONLY place in the app that talks to SQLite directly.
// Every screen goes through DatabaseHelper.instance instead of opening
// its own separate connection.

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'student.dart';

class DatabaseHelper {
  // Private constructor — nobody outside this file can create a new
  // DatabaseHelper() directly.
  DatabaseHelper._();

  // The ONE and only instance of this class (singleton pattern).
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;

  // Whenever code calls "DatabaseHelper.instance.database", this runs.
  // If the database is already open, it reuses it (fast).
  // If not, it opens it once, then remembers it in _db.
  Future<Database> get database async {
    _db ??= await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'student_records.db'),
      version: 1,
      // onCreate only runs the FIRST time the database file is created.
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE students(
            id        INTEGER PRIMARY KEY AUTOINCREMENT,
            indexNo   TEXT NOT NULL UNIQUE,
            fullName  TEXT NOT NULL,
            programme TEXT NOT NULL,
            level     INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  // ---------------- CRUD METHODS ----------------
  // CRUD = Create, Read, Update, Delete — the four basic
  // things you do to data in any database.

  // CREATE — add a new student
  Future<int> insertStudent(Student s) async {
    final db = await database;
    return db.insert(
      'students',
      s.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // READ — get all students, sorted by name
  Future<List<Student>> allStudents() async {
    final db = await database;
    final rows = await db.query('students', orderBy: 'fullName ASC');
    return rows.map(Student.fromMap).toList();
  }

  // UPDATE — change an existing student's details
  Future<int> updateStudent(Student s) async {
    final db = await database;
    return db.update(
      'students',
      s.toMap(),
      where: 'id = ?',
      whereArgs: [s.id],
    );
  }

  // DELETE — remove a student by their id
  Future<int> deleteStudent(int id) async {
    final db = await database;
    return db.delete('students', where: 'id = ?', whereArgs: [id]);
  }
}