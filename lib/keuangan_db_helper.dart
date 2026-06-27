import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

// Model untuk catatan keuangan
class CatatanKeuangan {
  int? id;
  String nominal;
  String kategori;
  String keterangan;
  String tanggal;

  CatatanKeuangan({
    this.id,
    required this.nominal,
    required this.kategori,
    required this.keterangan,
    required this.tanggal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nominal': nominal,
      'kategori': kategori,
      'keterangan': keterangan,
      'tanggal': tanggal,
    };
  }

  factory CatatanKeuangan.fromMap(Map<String, dynamic> map) {
    return CatatanKeuangan(
      id: map['id'],
      nominal: map['nominal'].toString(),
      kategori: map['kategori'].toString(),
      keterangan: map['keterangan'] ?? '',
      tanggal: map['tanggal'] ?? '',
    );
  }
}

// SINGLETON — satu instance dipakai seluruh app
class KeuanganDbHelper {
  static final KeuanganDbHelper _instance = KeuanganDbHelper._internal();
  factory KeuanganDbHelper() => _instance;
  KeuanganDbHelper._internal();

  static Database? _database;

  Future<Database> get db async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), 'keuangan_data.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE catatan_keuangan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nominal TEXT NOT NULL,
            kategori TEXT NOT NULL,
            keterangan TEXT,
            tanggal TEXT
          )
        ''');
      },
    );
  }

  // CREATE
  Future<int> tambahCatatan(CatatanKeuangan catatan) async {
    var dbClient = await db;
    Map<String, dynamic> data = {
      'nominal': catatan.nominal,
      'kategori': catatan.kategori,
      'keterangan': catatan.keterangan,
      'tanggal': catatan.tanggal,
    };
    return await dbClient.insert('catatan_keuangan', data);
  }

  // READ
  Future<List<CatatanKeuangan>> semuaCatatan() async {
    var dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'catatan_keuangan',
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => CatatanKeuangan.fromMap(maps[i]));
  }

  // UPDATE
  Future<int> editCatatan(CatatanKeuangan catatan) async {
    var dbClient = await db;
    return await dbClient.update(
      'catatan_keuangan',
      catatan.toMap(),
      where: 'id = ?',
      whereArgs: [catatan.id],
    );
  }

  // DELETE
  Future<int> hapusCatatan(int id) async {
    var dbClient = await db;
    return await dbClient.delete(
      'catatan_keuangan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> totalPemasukan() async {
    var dbClient = await db;
    final result = await dbClient.rawQuery(
      "SELECT SUM(CAST(nominal AS REAL)) as total FROM catatan_keuangan WHERE LOWER(kategori) = 'pemasukan'",
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  Future<double> totalBelanja() async {
    var dbClient = await db;
    final result = await dbClient.rawQuery(
      "SELECT SUM(CAST(nominal AS REAL)) as total FROM catatan_keuangan WHERE LOWER(kategori) = 'belanja'",
    );
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }
}
