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
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createTables(db);
        await _insertInitialData(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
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

        if (oldVersion < 4) {
          await _createPengajuanTable(db);
        }
      },
      onOpen: (db) async {
        await _insertAdminIfMissing(db);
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

    return result.any((row) => row['name'] == column);
  }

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
  // MEMBUAT TABEL PENGAJUAN
  // =====================================

  static Future<void> _createPengajuanTable(
    DatabaseExecutor db,
  ) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pengajuan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nasabah_id INTEGER NOT NULL,
        nama_nasabah TEXT NOT NULL,
        jenis_sampah TEXT NOT NULL,
        berat REAL NOT NULL,
        harga INTEGER NOT NULL,
        total INTEGER NOT NULL,
        tanggal TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Menunggu',
        FOREIGN KEY (nasabah_id)
          REFERENCES nasabah(id)
      )
    ''');
  }

  // =====================================
  // MEMBUAT SEMUA TABEL
  // =====================================

  static Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL
      )
    ''');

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

    await db.execute('''
      CREATE TABLE IF NOT EXISTS jenis_sampah (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        harga INTEGER NOT NULL
      )
    ''');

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

    await _createPengajuanTable(db);
  }

  // =====================================
  // DATA AWAL JENIS SAMPAH
  // =====================================

  static Future<void> _insertInitialData(
    Database db,
  ) async {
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
  // MEMBUAT AKUN ADMIN DEFAULT
  // =====================================

  static Future<void> _insertAdminIfMissing(
    DatabaseExecutor db,
  ) async {
    final hasil = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: ['admin@sampahcuan.com'],
    );

    if (hasil.isEmpty) {
      await db.insert('users', {
        'nama': 'Administrator',
        'email': 'admin@sampahcuan.com',
        'password': 'admin123',
        'role': 'admin',
      });
    }
  }

  // =====================================
  // AKUN PENGGUNA
  // =====================================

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

    return result.isNotEmpty ? result.first : null;
  }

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
  // DATA NASABAH
  // =====================================

  static Future<List<Map<String, dynamic>>> getNasabah() async {
    final db = await database;

    return await db.query(
      'nasabah',
      orderBy: 'id DESC',
    );
  }

  static Future<Map<String, dynamic>?> getNasabahByUserId(
    int userId,
  ) async {
    final db = await database;

    final result = await db.query(
      'nasabah',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    return result.isNotEmpty ? result.first : null;
  }

  static Future<Map<String, dynamic>?> getNasabahById(
    int id,
  ) async {
    final db = await database;

    final result = await db.query(
      'nasabah',
      where: 'id = ?',
      whereArgs: [id],
    );

    return result.isNotEmpty ? result.first : null;
  }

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

  static Future<int> hapusNasabah(int id) async {
    final db = await database;

    return await db.delete(
      'nasabah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =====================================
  // JENIS SAMPAH
  // =====================================

  static Future<List<Map<String, dynamic>>>
      getJenisSampah() async {
    final db = await database;

    return await db.query(
      'jenis_sampah',
      orderBy: 'id DESC',
    );
  }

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

  static Future<int> hapusSampah(int id) async {
    final db = await database;

    return await db.delete(
      'jenis_sampah',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =====================================
  // TRANSAKSI
  // =====================================

  static Future<List<Map<String, dynamic>>>
      getTransaksi() async {
    final db = await database;

    return await db.query(
      'transaksi',
      orderBy: 'id DESC',
    );
  }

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

  static Future<int> tambahTransaksi({
    required int nasabahId,
    required String namaNasabah,
    required String jenisSampah,
    required double berat,
    required int harga,
    required String tanggal,
  }) async {
    final db = await database;

    if (berat <= 0) {
      throw Exception('Berat harus lebih dari 0.');
    }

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

    if (berat <= 0) {
      throw Exception('Berat harus lebih dari 0.');
    }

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
          (transaksiLama['total'] as num).toInt();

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

  static Future<int> hapusTransaksi(int id) async {
    final db = await database;

    return await db.transaction((txn) async {
      final result = await txn.query(
        'transaksi',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result.isEmpty) return 0;

      final data = result.first;
      final nasabahId = data['nasabah_id'] as int;
      final total = (data['total'] as num).toInt();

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
  // TOTAL SALDO
  // =====================================

  static Future<int> getTotalSaldo() async {
    final db = await database;

    final result = await db.rawQuery(
      'SELECT SUM(saldo) AS total FROM nasabah',
    );

    return (result.first['total'] as num?)?.toInt() ?? 0;
  }

  // =====================================
  // RIWAYAT DAN STATISTIK NASABAH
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
  // EDIT PROFIL NASABAH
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
  // PENGAJUAN SETORAN NASABAH
  // =====================================

  static Future<int> ajukanSetoran({
    required int nasabahId,
    required String namaNasabah,
    required String jenisSampah,
    required double berat,
    required int harga,
    required String tanggal,
  }) async {
    final db = await database;

    if (berat <= 0 || harga <= 0) {
      throw Exception('Berat dan harga harus lebih dari 0.');
    }

    final nasabah = await db.query(
      'nasabah',
      where: 'id = ?',
      whereArgs: [nasabahId],
    );

    if (nasabah.isEmpty) {
      throw Exception('Data nasabah tidak ditemukan.');
    }

    final total = (berat * harga).round();

    return await db.insert('pengajuan', {
      'nasabah_id': nasabahId,
      'nama_nasabah': namaNasabah,
      'jenis_sampah': jenisSampah,
      'berat': berat,
      'harga': harga,
      'total': total,
      'tanggal': tanggal,
      'status': 'Menunggu',
    });
  }

  // =====================================
  // MENAMPILKAN SEMUA PENGAJUAN
  // =====================================

  static Future<List<Map<String, dynamic>>>
      getPengajuan() async {
    final db = await database;

    return await db.query(
      'pengajuan',
      orderBy: 'id DESC',
    );
  }

  // =====================================
  // PENGAJUAN BERDASARKAN NASABAH
  // =====================================

  static Future<List<Map<String, dynamic>>>
      getPengajuanByNasabahId(int nasabahId) async {
    final db = await database;

    return await db.query(
      'pengajuan',
      where: 'nasabah_id = ?',
      whereArgs: [nasabahId],
      orderBy: 'id DESC',
    );
  }

  // =====================================
  // ADMIN MEMPROSES PENGAJUAN
  // =====================================

  static Future<void> prosesPengajuan({
    required int pengajuanId,
    required bool diterima,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      final hasil = await txn.query(
        'pengajuan',
        where: 'id = ?',
        whereArgs: [pengajuanId],
      );

      if (hasil.isEmpty) {
        throw Exception('Pengajuan tidak ditemukan.');
      }

      final data = hasil.first;

      if (data['status'] != 'Menunggu') {
        throw Exception('Pengajuan sudah diproses.');
      }

      if (diterima) {
        final nasabahId = data['nasabah_id'] as int;
        final total = (data['total'] as num).toInt();

        final nasabah = await txn.query(
          'nasabah',
          where: 'id = ?',
          whereArgs: [nasabahId],
        );

        if (nasabah.isEmpty) {
          throw Exception('Data nasabah tidak ditemukan.');
        }

        await txn.insert('transaksi', {
          'nasabah_id': nasabahId,
          'nama_nasabah': data['nama_nasabah'],
          'jenis_sampah': data['jenis_sampah'],
          'berat': data['berat'],
          'harga': data['harga'],
          'total': total,
          'tanggal': data['tanggal'],
        });

        await txn.rawUpdate(
          'UPDATE nasabah SET saldo = saldo + ? WHERE id = ?',
          [total, nasabahId],
        );

        await txn.update(
          'pengajuan',
          {'status': 'Diterima'},
          where: 'id = ?',
          whereArgs: [pengajuanId],
        );
      } else {
        await txn.update(
          'pengajuan',
          {'status': 'Ditolak'},
          where: 'id = ?',
          whereArgs: [pengajuanId],
        );
      }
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