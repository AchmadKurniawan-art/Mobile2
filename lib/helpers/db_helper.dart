import 'package:sqflite/sqflite.dart';
import 'package:sqflite/sqlite_api.dart';
import '../models/problem_framing_model.dart';

/// DBHelper — Singleton class untuk mengelola database SQLite
/// menggunakan package sqflite. Berisi operasi CRUD untuk tabel
/// problem_framing_data.
class DBHelper {
  // Singleton pattern: hanya ada satu instance selama aplikasi berjalan
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  // Database instance (nullable sampai diinisialisasi)
  static Database? _database;

  // Nama & versi database
  static const String _dbName = 'intelligence_creation.db';
  static const int _dbVersion = 1;

  // Nama tabel & kolom
  static const String tableProblems = 'problem_framing';
  static const String colId = 'id';
  static const String colNamaSistem = 'nama_sistem';
  static const String colDeskripsi = 'deskripsi_masalah';
  static const String colTanggal = 'created_at';
  static const String colDetail = 'detail_json'; // disimpan sebagai JSON string

  /// Getter database: inisialisasi jika belum ada (lazy init)
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  /// Inisialisasi dan buka database SQLite
  Future<Database> _initDB() async {
    // Dapatkan path direktori database di device
    final dbPath = await getDatabasesPath();
    final path = '$dbPath/$_dbName';

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createDB, // dipanggil pertama kali database dibuat
    );
  }

  /// Membuat skema tabel saat database pertama kali dibuat
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableProblems (
        $colId       INTEGER PRIMARY KEY AUTOINCREMENT,
        $colNamaSistem  TEXT NOT NULL,
        $colDeskripsi   TEXT NOT NULL,
        $colTanggal     TEXT NOT NULL,
        $colDetail      TEXT NOT NULL
      )
    ''');
  }

  // ─────────────────────────────────────────
  //  CRUD OPERATIONS
  // ─────────────────────────────────────────

  /// CREATE — Insert satu baris data ke tabel
  Future<int> insertProblem(ProblemFramingData data) async {
    final db = await database;
    return await db.insert(
      tableProblems,
      data.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// READ ALL — Ambil semua data, diurutkan terbaru dulu
  Future<List<ProblemFramingData>> getAllProblems() async {
    final db = await database;
    final maps = await db.query(
      tableProblems,
      orderBy: '$colId DESC',
    );
    return maps.map((map) => ProblemFramingData.fromMap(map)).toList();
  }

  /// READ ONE — Ambil satu data berdasarkan ID
  Future<ProblemFramingData?> getProblemById(int id) async {
    final db = await database;
    final maps = await db.query(
      tableProblems,
      where: '$colId = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ProblemFramingData.fromMap(maps.first);
  }

  /// UPDATE — Perbarui data berdasarkan ID
  Future<int> updateProblem(ProblemFramingData data) async {
    final db = await database;
    return await db.update(
      tableProblems,
      data.toMap(),
      where: '$colId = ?',
      whereArgs: [data.id],
    );
  }

  /// DELETE — Hapus data berdasarkan ID
  Future<int> deleteProblem(int id) async {
    final db = await database;
    return await db.delete(
      tableProblems,
      where: '$colId = ?',
      whereArgs: [id],
    );
  }

  /// DELETE ALL — Hapus semua data (untuk reset)
  Future<int> deleteAllProblems() async {
    final db = await database;
    return await db.delete(tableProblems);
  }

  /// Tutup koneksi database
  Future<void> close() async {
    final db = await database;
    db.close();
  }
}
