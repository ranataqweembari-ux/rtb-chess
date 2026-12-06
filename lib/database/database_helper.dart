import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'game_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('rtb_chess.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE game_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        white_player TEXT NOT NULL,
        black_player TEXT NOT NULL,
        game_mode TEXT NOT NULL,
        difficulty TEXT,
        result TEXT NOT NULL,
        termination_reason TEXT NOT NULL,
        pgn_moves TEXT NOT NULL,
        duration_seconds INTEGER NOT NULL,
        played_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.insert('app_settings', {'key': 'board_theme', 'value': 'classic_wooden'});
    await db.insert('app_settings', {'key': 'sound_enabled', 'value': 'true'});
    await db.insert('app_settings', {'key': 'auto_flip', 'value': 'false'});
  }

  Future<int> insertGame(GameRecord record) async {
    final db = await instance.database;
    return await db.insert('game_history', record.toMap());
  }

  Future<List<GameRecord>> getAllGames() async {
    final db = await instance.database;
    final maps = await db.query('game_history', orderBy: 'id DESC');
    return maps.map((m) => GameRecord.fromMap(m)).toList();
  }

  Future<Map<String, int>> getStats() async {
    final games = await getAllGames();
    int total = games.length;
    int whiteWins = games.where((g) => g.result == '1-0').length;
    int blackWins = games.where((g) => g.result == '0-1').length;
    int draws = games.where((g) => g.result == '1/2-1/2').length;
    return {
      'total': total,
      'whiteWins': whiteWins,
      'blackWins': blackWins,
      'draws': draws,
    };
  }

  Future<String> getSetting(String key, String defaultValue) async {
    final db = await instance.database;
    final res = await db.query('app_settings', where: 'key = ?', whereArgs: [key]);
    if (res.isNotEmpty) return res.first['value'] as String;
    return defaultValue;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await instance.database;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
