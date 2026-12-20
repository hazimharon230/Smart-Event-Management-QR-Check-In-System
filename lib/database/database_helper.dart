import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/event_model.dart';
import '../models/participant_detail.dart';
import '../models/registration_model.dart';
import '../models/user_model.dart';

class CheckInResult {
  const CheckInResult({
    required this.success,
    required this.message,
    this.attendeeName,
  });

  final bool success;
  final String message;
  final String? attendeeName;
}

class EventAnalytics {
  const EventAnalytics({
    required this.capacity,
    required this.registeredCount,
    required this.checkedInCount,
    required this.remainingSeats,
    required this.peakCheckInHour,
  });

  final int capacity;
  final int registeredCount;
  final int checkedInCount;
  final int remainingSeats;
  final String? peakCheckInHour;
}

String eventQrCodeData(int eventId) => 'gather:event:$eventId';

int? eventIdFromQrCode(String value) {
  final match = RegExp(r'^gather:event:(\d+)$').firstMatch(value);
  return int.tryParse(match?.group(1) ?? '');
}

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();
  static const _databaseName = 'smart_events.db';
  static const _databaseVersion = 1;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final path = join(await getDatabasesPath(), _databaseName);
    _database = await openDatabase(
      path,
      version: _databaseVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createDB,
    );
    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL CHECK(role IN ('attendee', 'organizer'))
      )
    ''');
    await db.execute('''
      CREATE TABLE events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        category TEXT NOT NULL,
        venue TEXT NOT NULL,
        event_date TEXT NOT NULL,
        poster_path TEXT,
        capacity INTEGER NOT NULL,
        organizer_id INTEGER NOT NULL,
        FOREIGN KEY (organizer_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE registrations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        event_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        qr_token TEXT NOT NULL UNIQUE,
        status TEXT NOT NULL DEFAULT 'registered'
          CHECK(status IN ('registered', 'checked_in')),
        registered_at TEXT NOT NULL,
        checked_in_at TEXT,
        FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
        UNIQUE(event_id, user_id)
      )
    ''');

    final organizerId = await db.insert('users', {
      'name': 'Campus Events Office',
      'email': 'organizer@campus.edu',
      'password': '123456',
      'role': 'organizer',
    });
    await db.insert('users', {
      'name': 'Alex Morgan',
      'email': 'attendee@campus.edu',
      'password': '123456',
      'role': 'attendee',
    });

    final events = [
      EventModel(
        title: 'Campus Innovation Summit',
        description: 'Student founders and researchers share new ideas.',
        category: 'Technology',
        venue: 'University Conference Centre',
        eventDate: '2026-12-05T09:00:00.000',
        capacity: 180,
        organizerId: organizerId,
      ),
      EventModel(
        title: 'Winter Arts Festival',
        description: 'An evening of student music, art, and performances.',
        category: 'Arts',
        venue: 'Main Campus Quad',
        eventDate: '2026-12-12T17:30:00.000',
        capacity: 350,
        organizerId: organizerId,
      ),
      EventModel(
        title: 'Campus Wellness Walk',
        description: 'A guided community walk followed by refreshments.',
        category: 'Wellness',
        venue: 'North Campus Gardens',
        eventDate: '2027-01-18T08:30:00.000',
        capacity: 90,
        organizerId: organizerId,
      ),
    ];
    for (final event in events) {
      await db.insert('events', event.toMap());
    }
  }

  Future<UserModel?> loginUser(String email, String password) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim().toLowerCase(), password],
      limit: 1,
    );
    return rows.isEmpty ? null : UserModel.fromMap(rows.first);
  }

  Future<UserModel> registerUser(
    String name,
    String email,
    String password,
    String role,
  ) async {
    if (role != 'attendee' && role != 'organizer') {
      throw ArgumentError.value(role, 'role', 'Must be attendee or organizer.');
    }
    final db = await database;
    try {
      final id = await db.insert('users', {
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'password': password,
        'role': role,
      });
      return UserModel(
        id: id,
        name: name.trim(),
        email: email.trim().toLowerCase(),
        password: password,
        role: role,
      );
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw StateError('An account with that email already exists.');
      }
      rethrow;
    }
  }

  Future<List<EventModel>> getUpcomingEvents({
    String? category,
    DateTime? onDate,
  }) async {
    final db = await database;
    final clauses = <String>['e.event_date >= ?'];
    final args = <Object?>[DateTime.now().toIso8601String()];
    if (category != null && category.isNotEmpty) {
      clauses.add('e.category = ?');
      args.add(category);
    }
    if (onDate != null) {
      clauses.add("substr(e.event_date, 1, 10) = ?");
      args.add(_dateKey(onDate));
    }
    final rows = await db.rawQuery('''
      SELECT e.*, u.name AS organizer_name,
        (SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id)
          AS registered_count
      FROM events e JOIN users u ON u.id = e.organizer_id
      WHERE ${clauses.join(' AND ')}
      ORDER BY e.event_date
    ''', args);
    return rows.map(EventModel.fromMap).toList();
  }

  Future<List<EventModel>> getEventsForOrganizer(int organizerId) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT e.*, u.name AS organizer_name,
        (SELECT COUNT(*) FROM registrations r WHERE r.event_id = e.id)
          AS registered_count
      FROM events e JOIN users u ON u.id = e.organizer_id
      WHERE e.organizer_id = ?
      ORDER BY e.event_date
    ''',
      [organizerId],
    );
    return rows.map(EventModel.fromMap).toList();
  }

  Future<int> saveEvent(EventModel event) async {
    final db = await database;
    if (event.id == null) return db.insert('events', event.toMap());
    return db.transaction((txn) async {
      final registered = Sqflite.firstIntValue(
        await txn.rawQuery(
          'SELECT COUNT(*) FROM registrations WHERE event_id = ?',
          [event.id],
        ),
      )!;
      if (event.capacity < registered) {
        throw StateError(
          'Capacity cannot be lower than the current registration count.',
        );
      }
      return txn.update(
        'events',
        event.toMap()..remove('id'),
        where: 'id = ? AND organizer_id = ?',
        whereArgs: [event.id, event.organizerId],
      );
    });
  }

  Future<int> deleteEvent(int eventId, int organizerId) async {
    final db = await database;
    return db.delete(
      'events',
      where: 'id = ? AND organizer_id = ?',
      whereArgs: [eventId, organizerId],
    );
  }

  Future<List<ParticipantDetail>> getEventParticipants(int eventId) async {
    final db = await database;
    final rows = await db.rawQuery(
      '''
      SELECT u.name, u.email, r.status, r.registered_at, r.checked_in_at
      FROM registrations r
      JOIN users u ON u.id = r.user_id
      WHERE r.event_id = ?
      ORDER BY r.registered_at DESC
    ''',
      [eventId],
    );
    return rows.map(ParticipantDetail.fromMap).toList();
  }

  Future<RegistrationModel> registerForEvent(int eventId, int userId) async {
    final db = await database;
    return db.transaction((txn) async {
      final events = await txn.query(
        'events',
        columns: ['capacity', 'event_date'],
        where: 'id = ?',
        whereArgs: [eventId],
        limit: 1,
      );
      if (events.isEmpty)
        throw StateError('This event is no longer available.');
      if ((events.first['event_date'] as String).compareTo(
            DateTime.now().toIso8601String(),
          ) <
          0) {
        throw StateError('Registration is closed for this event.');
      }
      final alreadyRegistered = await txn.query(
        'registrations',
        columns: ['id'],
        where: 'event_id = ? AND user_id = ?',
        whereArgs: [eventId, userId],
        limit: 1,
      );
      if (alreadyRegistered.isNotEmpty) {
        throw StateError('You are already registered for this event.');
      }
      final count = Sqflite.firstIntValue(
        await txn.rawQuery(
          'SELECT COUNT(*) FROM registrations WHERE event_id = ?',
          [eventId],
        ),
      )!;
      final capacity = events.first['capacity'] as int;
      if (count >= capacity) {
        throw StateError('This event is full.');
      }

      final registration = RegistrationModel(
        eventId: eventId,
        userId: userId,
        qrToken: const Uuid().v4(),
        registeredAt: DateTime.now().toIso8601String(),
      );
      final id = await txn.insert('registrations', registration.toMap());
      return RegistrationModel(
        id: id,
        eventId: eventId,
        userId: userId,
        qrToken: registration.qrToken,
        registeredAt: registration.registeredAt,
      );
    });
  }

  Future<List<Map<String, Object?>>> getUpcomingRegistrations(
    int userId,
  ) async {
    final db = await database;
    return db.rawQuery(
      '''
      SELECT r.*, e.title, e.event_date, e.venue, e.category, e.poster_path
      FROM registrations r JOIN events e ON e.id = r.event_id
      WHERE r.user_id = ? AND e.event_date >= ?
      ORDER BY e.event_date
    ''',
      [userId, DateTime.now().toIso8601String()],
    );
  }

  Future<List<Map<String, Object?>>> getAttendanceHistory(int userId) async {
    final db = await database;
    return db.rawQuery(
      '''
      SELECT r.*, e.title, e.event_date, e.venue, e.category, e.poster_path
      FROM registrations r JOIN events e ON e.id = r.event_id
      WHERE r.user_id = ? AND (e.event_date < ? OR r.status = 'checked_in')
      ORDER BY e.event_date DESC
    ''',
      [userId, DateTime.now().toIso8601String()],
    );
  }

  Future<CheckInResult> verifyAndCheckIn(
    String scannedQrToken,
    int? activeEventId,
  ) async {
    final db = await database;
    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT r.id, r.event_id, r.status, u.name AS attendee_name
        FROM registrations r JOIN users u ON u.id = r.user_id
        WHERE r.qr_token = ?
        LIMIT 1
      ''',
        [scannedQrToken],
      );
      if (rows.isEmpty) {
        return const CheckInResult(
          success: false,
          message: 'QR token not found.',
        );
      }
      final registration = rows.first;
      if (activeEventId != null && registration['event_id'] != activeEventId) {
        return const CheckInResult(
          success: false,
          message: 'QR ticket belongs to a different event.',
        );
      }
      if (registration['status'] == 'checked_in') {
        return const CheckInResult(
          success: false,
          message: 'Attendee is already checked in.',
        );
      }
      await txn.update(
        'registrations',
        {
          'status': 'checked_in',
          'checked_in_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ? AND status != ?',
        whereArgs: [registration['id'], 'checked_in'],
      );
      return CheckInResult(
        success: true,
        message: 'Check-in successful.',
        attendeeName: registration['attendee_name'] as String,
      );
    });
  }

  Future<CheckInResult> checkInAttendeeForEvent(
    int eventId,
    int attendeeId,
  ) async {
    final db = await database;
    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT r.id, r.status, u.name AS attendee_name
        FROM registrations r
        JOIN users u ON u.id = r.user_id
        WHERE r.event_id = ? AND r.user_id = ?
        LIMIT 1
      ''',
        [eventId, attendeeId],
      );
      if (rows.isEmpty) {
        return const CheckInResult(
          success: false,
          message: 'You are not registered for this event.',
        );
      }

      final registration = rows.first;
      if (registration['status'] == 'checked_in') {
        return const CheckInResult(
          success: false,
          message: 'You are already checked in.',
        );
      }

      await txn.update(
        'registrations',
        {
          'status': 'checked_in',
          'checked_in_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ? AND status = ?',
        whereArgs: [registration['id'], 'registered'],
      );
      return CheckInResult(
        success: true,
        message: 'Check-in successful.',
        attendeeName: registration['attendee_name'] as String,
      );
    });
  }

  Future<EventAnalytics?> getEventAnalytics(int eventId) async {
    final db = await database;
    final event = await db.query(
      'events',
      columns: ['capacity'],
      where: 'id = ?',
      whereArgs: [eventId],
      limit: 1,
    );
    if (event.isEmpty) return null;
    final totals = await db.rawQuery(
      '''
      SELECT COUNT(*) AS registered_count,
        SUM(CASE WHEN status = 'checked_in' THEN 1 ELSE 0 END)
          AS checked_in_count
      FROM registrations WHERE event_id = ?
    ''',
      [eventId],
    );
    final peak = await db.rawQuery(
      '''
      SELECT strftime('%H', checked_in_at) AS hour, COUNT(*) AS check_ins
      FROM registrations
      WHERE event_id = ? AND checked_in_at IS NOT NULL
      GROUP BY hour
      ORDER BY check_ins DESC, hour
      LIMIT 1
    ''',
      [eventId],
    );
    final capacity = event.first['capacity'] as int;
    final registered = totals.first['registered_count'] as int? ?? 0;
    final checkedIn = totals.first['checked_in_count'] as int? ?? 0;
    final hour = peak.isEmpty ? null : peak.first['hour'] as String?;
    return EventAnalytics(
      capacity: capacity,
      registeredCount: registered,
      checkedInCount: checkedIn,
      remainingSeats: capacity - registered,
      peakCheckInHour: hour == null ? null : '$hour:00',
    );
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
