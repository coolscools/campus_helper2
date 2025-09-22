import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'campus_helper.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Create classrooms table
    await db.execute('''
      CREATE TABLE classrooms(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        room_number TEXT NOT NULL,
        building TEXT NOT NULL,
        capacity INTEGER NOT NULL,
        amenities TEXT,
        status TEXT DEFAULT 'available',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Create bookings table
    await db.execute('''
      CREATE TABLE bookings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        classroom_id INTEGER,
        start_time DATETIME NOT NULL,
        end_time DATETIME NOT NULL,
        purpose TEXT,
        status TEXT DEFAULT 'active',
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(id),
        FOREIGN KEY (classroom_id) REFERENCES classrooms(id)
      )
    ''');

    // Insert sample data for testing
    await _insertSampleData(db);
  }

  Future<void> _insertSampleData(Database db) async {
    // Sample user
    await db.insert('users', {
      'name': 'Demo Student',
      'email': 'student@college.edu',
      'password': 'password123'
    });

    // Sample classrooms
    await db.insert('classrooms', {
      'room_number': 'A101',
      'building': 'Engineering Block A',
      'capacity': 30,
      'amenities': 'Projector, Whiteboard',
      'status': 'available'
    });

    await db.insert('classrooms', {
      'room_number': 'B205',
      'building': 'Science Block B',
      'capacity': 50,
      'amenities': 'Smart Board, AC',
      'status': 'occupied'
    });

    await db.insert('classrooms', {
      'room_number': 'C301',
      'building': 'Arts Block C',
      'capacity': 40,
      'amenities': 'Projector, Sound System',
      'status': 'available'
    });
  }

  // User operations
  Future<int> insertUser(Map<String, dynamic> user) async {
    Database db = await database;
    return await db.insert('users', user);
  }

  Future<Map<String, dynamic>?> getUser(String email, String password) async {
    Database db = await database;
    List<Map<String, dynamic>> results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return results.isNotEmpty ? results.first : null;
  }

  // Classroom operations
  Future<List<Map<String, dynamic>>> getAllClassrooms() async {
    Database db = await database;
    return await db.query('classrooms');
  }

  Future<List<Map<String, dynamic>>> searchClassrooms(String query) async {
    Database db = await database;
    return await db.query(
      'classrooms',
      where: 'room_number LIKE ? OR building LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
  }

  Future<int> updateClassroomStatus(int id, String status) async {
    Database db = await database;
    return await db.update(
      'classrooms',
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Booking operations
  Future<int> insertBooking(Map<String, dynamic> booking) async {
    Database db = await database;
    return await db.insert('bookings', booking);
  }

  Future<List<Map<String, dynamic>>> getUserBookings(int userId) async {
    Database db = await database;
    return await db.rawQuery('''
      SELECT b.*, c.room_number, c.building 
      FROM bookings b 
      JOIN classrooms c ON b.classroom_id = c.id 
      WHERE b.user_id = ? AND b.status = 'active'
    ''', [userId]);
  }

  // New: Cancel a booking and free the classroom
  Future<void> cancelBooking(int bookingId) async {
    final db = await database;
    await db.transaction((txn) async {
      // Find the booking to get classroom_id
      final rows = await txn.query(
        'bookings',
        where: 'id = ?',
        whereArgs: [bookingId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw Exception('Booking not found');
      }
      final classroomId = rows.first['classroom_id'] as int;

      // Mark booking as cancelled (so it disappears from active list)
      await txn.update(
        'bookings',
        {'status': 'cancelled'},
        where: 'id = ?',
        whereArgs: [bookingId],
      );

      // Mark the classroom as available again
      await txn.update(
        'classrooms',
        {'status': 'available'},
        where: 'id = ?',
        whereArgs: [classroomId],
      );
    });
  }

  // New: Add a new classroom
  Future<int> insertClassroom(Map<String, dynamic> classroom) async {
    final db = await database;
    return await db.insert('classrooms', classroom);
  }
}
