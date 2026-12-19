import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _database;

  // =====================================
  // MEMBUKA DATABASE
  // =====================================

  static Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  // =====================================
  // MEMBUAT DATABASE
  // =====================================

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'sampahcuan.db');

    return await openDatabase(
      path,
      version: 3,

      // Mengaktifkan foreign key
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      // Membuat database baru
      onCreate: (db, version) async {
        await _createTables(db);
        await _insertInitialData(db);
      },

      // Memperbarui struktur database
      onUpgrade: (db, oldVersion, newVersion) async {

        // MIGRASI VERSI 1 KE VERSI 2
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS users (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nama TEXT NOT NULL,
              email TEXT NOT NULL UNIQUE,
              password TEXT NOT NULL,
              role TEXT NOT NULL
            )
          ''');

          await _addColumnIfMissing(
            db,
            'nasabah',
            'saldo',
            'INTEGER NOT NULL DEFAULT 0',
          );

          await _addColumnIfMissing(
            db,
            'transaksi',
            'nasabah_id',
            'INTEGER NOT NULL DEFAULT 0',
          );
        }

        // MIGRASI VERSI 2 KE VERSI 3
        if (oldVersion < 3) {
          await _addColumnIfMissing(
            db,
            'nasabah',
            'user_id',
            'INTEGER',
          );

          await db.execute('''
            CREATE UNIQUE INDEX IF NOT EXISTS
            idx_nasabah_user_id
            ON nasabah(user_id)
          ''');
        }
      },
    );
  }

  // =====================================
  // MEMERIKSA KOLOM DATABASE
  // =====================================

  static Future<bool> _columnExists(
    DatabaseExecutor db,
    String table,
    String column,
  ) async {
    final result = await db.rawQuery(
      'PRAGMA table_info($table)',
    );

    return result.any(
      (row) => row['name'] == column,
    );
  }

  // Menambahkan kolom jika belum tersedia
  static Future<void> _addColumnIfMissing(
    DatabaseExecutor db,
    String table,
    String column,
    String definition,
  ) async {
    final exists = await _columnExists(
      db,
      table,
      column,
    );

    if (!exists) {
      await db.execute(
        'ALTER TABLE $table ADD COLUMN $column $definition',
      );
    }
  }

  // =====================================
  // MEMBUAT SEMUA TABEL
  // =====================================

  static Future<void> _createTables(Database db) async {

    // TABEL USERS
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

    // TABEL NASABAH
    await db.execute('''
      CREATE TABLE IF NOT EXISTS nasabah (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER UNIQUE,
        nama TEXT NOT NULL,
        alamat TEXT,
        no_hp TEXT,
        saldo INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // TABEL JENIS SAMPAH
    await db.execute('''
      CREATE TABLE IF NOT EXISTS jenis_sampah (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL
      )
    ''');

    // TABEL TRANSAKSI
    await db.execute('''
      CREATE TABLE IF NOT EXISTS transaksi (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nasabah_id INTEGER NOT NULL,
        nama_nasabah TEXT NOT NULL,
        jenis_sampah TEXT NOT NULL,
        berat REAL NOT NULL,
        harga INTEGER NOT NULL,
        total INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        FOREIGN KEY (nasabah_id)
          REFERENCES nasabah(id)
      )
    ''');
  }

  // =====================================
  // DATA AWAL JENIS SAMPAH
  // =====================================

  static Future<void> _insertInitialData(Database db) async {
    final dataSampah = [
      {'nama': 'Plastik', 'harga': 3000},
      {'nama': 'Kertas', 'harga': 2500},
      {'nama': 'Kardus', 'harga': 2000},
      {'nama': 'Logam', 'harga': 8000},
      {'nama': 'Botol Kaca', 'harga': 1500},
    ];

    for (final data in dataSampah) {
      await db.insert('jenis_sampah', data);
    }
  }

  // =====================================
  // BAGIAN AKUN PENGGUNA
  // =====================================

  // REGISTRASI
  static Future<int> registerUser(
    String nama,
    String email,
    String password,
    String role,
  ) async {
    final db = await database;

    return await db.insert('users', {
      'nama': nama,
      'email': email,
      'password': password,
      'role': role,
    });
  }

  // LOGIN
  static Future<Map<String, dynamic>?> loginUser(
    String email,
    String password,
  ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // =====================================
  // BAGIAN NASABAH
  // =====================================

  // MENAMPILKAN NASABAH
  static Future<List<Map<String, dynamic>>> getNasabah() async {
    final db = await database;

    return await db.query(
      'nasabah',
      orderBy: 'id DESC',
    );
  }

  // MENCARI NASABAH BERDASARKAN USER ID
  static Future<Map<String, dynamic>?> getNasabahByUserId(
    int userId,
  ) async {
    final db = await database;

    final result = await db.query(
      'nasabah',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // MENAMBAHKAN NASABAH
  static Future<int> tambahNasabah(
    String nama,
    String alamat,
    String noHp, {
    int? userId,
  }) async {
    final db = await database;

    return await db.insert('nasabah', {
      'user_id': userId,
      'nama': nama,
      'alamat': alamat,
      'no_hp': noHp,
      'saldo': 0,
    });
  }

  // MENGEDIT NASABAH
  static Future<int> editNasabah(
    int id,
    String nama,
    String alamat,
    String noHp,
  ) async {
    final db = await database;

    return await db.update(
      'nasabah',
      {
        'nama': nama,
        'alamat': alamat,
        'no_hp': noHp,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // MENGHAPUS NASABAH
  static Future<int> hapusNasabah(int id) async {
    final db = await database;

    return await db.delete(
      'nasabah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =====================================
  // BAGIAN JENIS SAMPAH
  // =====================================

  // MENAMPILKAN JENIS SAMPAH
  static Future<List<Map<String, dynamic>>> getJenisSampah() async {
    final db = await database;

    return await db.query(
      'jenis_sampah',
      orderBy: 'id DESC',
    );
  }

  // MENAMBAHKAN JENIS SAMPAH
  static Future<int> tambahSampah(
    String nama,
    int harga,
  ) async {
    final db = await database;

    return await db.insert('jenis_sampah', {
      'nama': nama,
      'harga': harga,
    });
  }

  // MENGEDIT JENIS SAMPAH
  static Future<int> editSampah(
    int id,
    String nama,
    int harga,
  ) async {
    final db = await database;

    return await db.update(
      'jenis_sampah',
      {
        'nama': nama,
        'harga': harga,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // MENGHAPUS JENIS SAMPAH
  static Future<int> hapusSampah(int id) async {
    final db = await database;

    return await db.delete(
      'jenis_sampah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =====================================
  // BAGIAN TRANSAKSI
  // =====================================

  // MENAMPILKAN TRANSAKSI
  static Future<List<Map<String, dynamic>>> getTransaksi() async {
    final db = await database;

    return await db.query(
      'transaksi',
      orderBy: 'id DESC',
    );
  }

  // MENAMBAHKAN TRANSAKSI DAN MENAMBAH SALDO
  static Future<int> tambahTransaksi({
    required int nasabahId,
    required String namaNasabah,
    required String jenisSampah,
    required double berat,
    required int harga,
    required String tanggal,
  }) async {
    final db = await database;

    final total = (berat * harga).round();

    return await db.transaction((txn) async {
      final nasabah = await txn.query(
        'nasabah',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [nasabahId],
      );

      if (nasabah.isEmpty) {
        throw Exception('Nasabah tidak ditemukan.');
      }

      final id = await txn.insert('transaksi', {
        'nasabah_id': nasabahId,
        'nama_nasabah': namaNasabah,
        'jenis_sampah': jenisSampah,
        'berat': berat,
        'harga': harga,
        'total': total,
        'tanggal': tanggal,
      });

      await txn.rawUpdate(
        'UPDATE nasabah SET saldo = saldo + ? WHERE id = ?',
        [total, nasabahId],
      );

      return id;
    });
  }

  // MENGEDIT TRANSAKSI DAN MENYESUAIKAN SALDO
  static Future<int> editTransaksi({
    required int id,
    required int nasabahId,
    required String namaNasabah,
    required String jenisSampah,
    required double berat,
    required int harga,
    required String tanggal,
  }) async {
    final db = await database;

    final total = (berat * harga).round();

    return await db.transaction((txn) async {
      final lama = await txn.query(
        'transaksi',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (lama.isEmpty) {
        throw Exception('Transaksi tidak ditemukan.');
      }

      final nasabahBaru = await txn.query(
        'nasabah',
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [nasabahId],
      );

      if (nasabahBaru.isEmpty) {
        throw Exception('Nasabah tidak ditemukan.');
      }

      final transaksiLama = lama.first;

      final idNasabahLama =
          transaksiLama['nasabah_id'] as int;

      final totalLama =
          transaksiLama['total'] as int;

      if (idNasabahLama == nasabahId) {
        await txn.rawUpdate(
          'UPDATE nasabah SET saldo = saldo - ? + ? WHERE id = ?',
          [totalLama, total, nasabahId],
        );
      } else {
        await txn.rawUpdate(
          'UPDATE nasabah SET saldo = saldo - ? WHERE id = ?',
          [totalLama, idNasabahLama],
        );

        await txn.rawUpdate(
          'UPDATE nasabah SET saldo = saldo + ? WHERE id = ?',
          [total, nasabahId],
        );
      }

      return await txn.update(
        'transaksi',
        {
          'nasabah_id': nasabahId,
          'nama_nasabah': namaNasabah,
          'jenis_sampah': jenisSampah,
          'berat': berat,
          'harga': harga,
          'total': total,
          'tanggal': tanggal,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // MENGHAPUS TRANSAKSI DAN MENGEMBALIKAN SALDO
  static Future<int> hapusTransaksi(int id) async {
    final db = await database;

    return await db.transaction((txn) async {
      final result = await txn.query(
        'transaksi',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isEmpty) {
        return 0;
      }

      final data = result.first;

      final nasabahId = data['nasabah_id'] as int;
      final total = data['total'] as int;

      await txn.rawUpdate(
        'UPDATE nasabah SET saldo = saldo - ? WHERE id = ?',
        [total, nasabahId],
      );

      return await txn.delete(
        'transaksi',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  // =====================================
  // TOTAL SELURUH SALDO NASABAH
  // =====================================

  static Future<int> getTotalSaldo() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(saldo) AS total FROM nasabah',
    );

    return (result.first['total'] as num?)?.toInt() ?? 0;
  }

// =====================================
  // REGISTER NASABAH SEKALIGUS MEMBUAT DATA NASABAH
  // =====================================

  static Future<int> registerNasabahAccount({
    required String nama,
    required String email,
    required String password,
    required String alamat,
    required String noHp,
  }) async {
    final db = await database;

    return await db.transaction((txn) async {
      final userId = await txn.insert('users', {
        'nama': nama.trim(),
        'email': email.trim(),
        'password': password,
        'role': 'nasabah',
      });

      await txn.insert('nasabah', {
        'user_id': userId,
        'nama': nama.trim(),
        'alamat': alamat.trim(),
        'no_hp': noHp.trim(),
        'saldo': 0,
      });

      return userId;
    });
  }

  // =====================================
  // MENGAMBIL DATA NASABAH BERDASARKAN ID
  // =====================================

  static Future<Map<String, dynamic>?> getNasabahById(
    int id,
  ) async {
    final db = await database;

    final result = await db.query(
      'nasabah',
      where: 'id = ?',
      whereArgs: [id],
    );

    return result.isEmpty ? null : result.first;
  }

  // =====================================
  // TRANSAKSI KHUSUS NASABAH
  // =====================================

  static Future<List<Map<String, dynamic>>>
      getTransaksiByNasabahId(int nasabahId) async {
    final db = await database;

    return await db.query(
      'transaksi',
      where: 'nasabah_id = ?',
      whereArgs: [nasabahId],
      orderBy: 'id DESC',
    );
  }

  // =====================================
  // TOTAL BERAT SETORAN NASABAH
  // =====================================

  static Future<double> getTotalBeratNasabah(
    int nasabahId,
  ) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT SUM(berat) AS total
      FROM transaksi
      WHERE nasabah_id = ?
      ''',
      [nasabahId],
    );

    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  // =====================================
  // JUMLAH TRANSAKSI NASABAH
  // =====================================

  static Future<int> getJumlahTransaksiNasabah(
    int nasabahId,
  ) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT COUNT(*) AS jumlah
      FROM transaksi
      WHERE nasabah_id = ?
      ''',
      [nasabahId],
    );

    return (result.first['jumlah'] as num?)?.toInt() ?? 0;
  }

  // =====================================
  // MENGUBAH PROFIL NASABAH
  // =====================================

  static Future<int> updateProfilNasabah({
    required int nasabahId,
    required String nama,
    required String alamat,
    required String noHp,
  }) async {
    final db = await database;

    return await db.transaction((txn) async {
      final nasabah = await txn.query(
        'nasabah',
        columns: ['user_id'],
        where: 'id = ?',
        whereArgs: [nasabahId],
      );

      if (nasabah.isEmpty) {
        throw Exception('Data nasabah tidak ditemukan.');
      }

      final userId = nasabah.first['user_id'];

      await txn.update(
        'nasabah',
        {
          'nama': nama.trim(),
          'alamat': alamat.trim(),
          'no_hp': noHp.trim(),
        },
        where: 'id = ?',
        whereArgs: [nasabahId],
      );

      if (userId != null) {
        await txn.update(
          'users',
          {'nama': nama.trim()},
          where: 'id = ?',
          whereArgs: [userId],
        );
      }

      return 1;
    });
  }
  
  // =====================================
  // MENUTUP DATABASE
  // =====================================

  static Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}