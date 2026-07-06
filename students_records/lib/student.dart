// student.dart
// This is our MODEL — it just describes what a "Student" looks like.
// It doesn't talk to the database itself.

class Student {
  final int? id; // null until the database assigns one automatically
  final String indexNo;
  final String fullName;
  final String programme;
  final int level;

  const Student({
    this.id,
    required this.indexNo,
    required this.fullName,
    required this.programme,
    required this.level,
  });

  // Converts a Student object into a Map (key-value pairs).
  // SQLite needs data in this Map format to insert/update rows.
  Map<String, dynamic> toMap() => {
        'id': id,
        'indexNo': indexNo,
        'fullName': fullName,
        'programme': programme,
        'level': level,
      };

  // The reverse: takes a row read FROM the database (a Map)
  // and turns it back into a proper Student object.
  factory Student.fromMap(Map<String, dynamic> m) => Student(
        id: m['id'] as int?,
        indexNo: m['indexNo'] as String,
        fullName: m['fullName'] as String,
        programme: m['programme'] as String,
        level: m['level'] as int,
      );
}