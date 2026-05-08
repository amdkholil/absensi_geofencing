import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/attendance.dart';
import '../models/app_settings.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'absensi.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE attendances (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        timestamp TEXT,
        latitude REAL,
        longitude REAL,
        photo_path TEXT,
        distance_m REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT
      )
    ''');

    // Default settings
    await db.insert('settings', {'key': 'lat_target', 'value': '-6.2000'});
    await db.insert('settings', {'key': 'lng_target', 'value': '106.8166'});
    await db.insert('settings', {'key': 'radius_m', 'value': '100.0'});
    await db.insert('settings', {'key': 'user_name', 'value': ''});
  }

  // Attendance methods
  Future<int> insertAttendance(Attendance attendance) async {
    final db = await database;
    return await db.insert('attendances', attendance.toMap());
  }

  Future<List<Attendance>> getAttendances() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('attendances', orderBy: 'timestamp DESC');
    return List.generate(maps.length, (i) => Attendance.fromMap(maps[i]));
  }

  Future<bool> hasAbsentedToday(String name) async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final List<Map<String, dynamic>> result = await db.query(
      'attendances',
      where: 'name = ? AND timestamp LIKE ?',
      whereArgs: [name, '$today%'],
    );
    return result.isNotEmpty;
  }

  // Settings methods
  Future<AppSettings> getSettings() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('settings');
    Map<String, dynamic> settingsMap = {};
    for (var row in maps) {
      settingsMap[row['key']] = row['value'];
    }
    return AppSettings.fromMap(settingsMap);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('settings', {'key': 'lat_target', 'value': settings.latTarget.toString()}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key': 'lng_target', 'value': settings.lngTarget.toString()}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key': 'radius_m', 'value': settings.radiusM.toString()}, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.insert('settings', {'key': 'user_name', 'value': settings.userName}, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }
}
