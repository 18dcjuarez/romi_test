import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:vital_signs_app/core/errors/exceptions.dart';
import 'package:vital_signs_app/features/vital_signs/data/models/vital_sign_model.dart';

abstract class VitalSignsLocalDataSource {
  Future<List<VitalSignModel>> getVitalSigns();
  Future<VitalSignModel> getVitalSignById(String id);
  Future<void> saveVitalSign(VitalSignModel vitalSign);
  Future<void> updateVitalSign(VitalSignModel vitalSign);
  Future<void> deleteVitalSign(String id, {bool isSingleDelete});
  Future<List<VitalSignModel>> getVitalSignsByDateRange(
      DateTime start, DateTime end);
  Future<List<VitalSignModel>> getVitalSignsByType(int type);
}

class VitalSignsLocalDataSourceImpl implements VitalSignsLocalDataSource {
  static Database? _database;
  static const String _dbName = 'vital_signs.db';
  static const String _tableName = 'vital_signs';
  static const int _dbVersion = 1;

  // Singleton pattern
  static final VitalSignsLocalDataSourceImpl _instance =
      VitalSignsLocalDataSourceImpl._internal();
  factory VitalSignsLocalDataSourceImpl() => _instance;
  VitalSignsLocalDataSourceImpl._internal();

  // Obtener instancia de la base de datos
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Inicializar base de datos
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  // Crear tabla
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id TEXT PRIMARY KEY,
        type INTEGER NOT NULL,
        value REAL,
        systolic REAL,
        diastolic REAL,
        unit TEXT,
        dateTime TEXT NOT NULL,
        notes TEXT,
        isNormal INTEGER NOT NULL,
        createdAt TEXT DEFAULT CURRENT_TIMESTAMP,
        updatedAt TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Crear índices para mejorar el rendimiento
    await db.execute(
      'CREATE INDEX idx_type ON $_tableName (type)',
    );
    await db.execute(
      'CREATE INDEX idx_dateTime ON $_tableName (dateTime)',
    );
  }

  @override
  Future<List<VitalSignModel>> getVitalSigns() async {
    try {
      await Future.delayed(const Duration(seconds: 1));
      final db = await database;
      final maps = await db.query(
        _tableName,
        orderBy: 'dateTime DESC',
      );
      return maps.map((map) => VitalSignModel.fromJson(map)).toList();
    } on DatabaseException catch (e) {
      throw CacheException('Error en la base de datos: ${e.toString()}');
    } catch (e) {
      throw CacheException('Error al obtener signos vitales: ${e.toString()}');
    }
  }

  @override
  Future<VitalSignModel> getVitalSignById(String id) async {
    try {
      final db = await database;
      final maps = await db.query(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isEmpty) {
        throw CacheException('Signo vital no encontrado');
      }

      return VitalSignModel.fromJson(maps.first);
    } catch (e) {
      throw CacheException('Error al obtener signo vital: $e');
    }
  }

  @override
  Future<void> saveVitalSign(VitalSignModel vitalSign) async {
    try {
      await Future.delayed(const Duration(seconds: 2));
      final db = await database;

      await db.insert(
        _tableName,
        {
          ...vitalSign.toJson(),
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw CacheException('Error al guardar signo vital: $e');
    }
  }

  @override
  Future<void> updateVitalSign(VitalSignModel vitalSign) async {
    try {
      final db = await database;

      final result = await db.update(
        _tableName,
        {
          ...vitalSign.toJson(),
          'updatedAt': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [vitalSign.id],
      );

      if (result == 0) {
        throw CacheException('Signo vital no encontrado para actualizar');
      }
    } catch (e) {
      throw CacheException('Error al actualizar signo vital: $e');
    }
  }

  @override
  Future<void> deleteVitalSign(String id, {bool isSingleDelete = true}) async {
    try {
      if (isSingleDelete) {
        await Future.delayed(const Duration(seconds: 2));
      }
      final db = await database;
      final result = await db.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );

      if (result == 0) {
        throw CacheException('Signo vital no encontrado para eliminar');
      }
    } catch (e) {
      throw CacheException('Error al eliminar signo vital: $e');
    }
  }

  @override
  Future<List<VitalSignModel>> getVitalSignsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      // Simular delay de 3 segundos
      await Future.delayed(const Duration(seconds: 3));

      final db = await database;
      final maps = await db.query(
        _tableName,
        where: 'dateTime BETWEEN ? AND ?',
        whereArgs: [
          start.toIso8601String(),
          end.toIso8601String(),
        ],
        orderBy: 'dateTime DESC',
      );

      return maps.map((map) => VitalSignModel.fromJson(map)).toList();
    } catch (e) {
      throw CacheException(
          'Error al obtener signos vitales por rango de fecha: $e');
    }
  }

  @override
  Future<List<VitalSignModel>> getVitalSignsByType(int type) async {
    try {
      // Simular delay de 3 segundos
      await Future.delayed(const Duration(seconds: 3));

      final db = await database;
      final maps = await db.query(
        _tableName,
        where: 'type = ?',
        whereArgs: [type],
        orderBy: 'dateTime DESC',
      );

      return maps.map((map) => VitalSignModel.fromJson(map)).toList();
    } catch (e) {
      throw CacheException('Error al obtener signos vitales por tipo: $e');
    }
  }

  // Método para cerrar la base de datos
  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  // Método para eliminar toda la base de datos
  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }

  // Método para obtener estadísticas
  Future<Map<String, dynamic>> getStatistics() async {
    try {
      final db = await database;

      // Total de registros
      final totalResult =
          await db.rawQuery('SELECT COUNT(*) as total FROM $_tableName');
      final total = totalResult.first['total'] as int;

      // Registros por tipo
      final typeResult = await db.rawQuery('''
        SELECT type, COUNT(*) as count 
        FROM $_tableName 
        GROUP BY type
      ''');

      // Último registro
      final lastResult = await db.query(
        _tableName,
        orderBy: 'dateTime DESC',
        limit: 1,
      );

      return {
        'total': total,
        'byType': typeResult,
        'lastRecord': lastResult.isNotEmpty
            ? VitalSignModel.fromJson(lastResult.first)
            : null,
      };
    } catch (e) {
      throw CacheException('Error al obtener estadísticas: $e');
    }
  }
}
