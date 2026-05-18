import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/modeles.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('gestion_academique.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {

    final dbPath = await getDatabasesPath();

    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {

    await db.execute('''
      CREATE TABLE classes (
        id TEXT PRIMARY KEY,
        intitule TEXT NOT NULL,
        filiere TEXT NOT NULL,
        niveau TEXT NOT NULL,
        annee_academique TEXT NOT NULL,
        frais_scolarite INTEGER NOT NULL,
        places_max INTEGER NOT NULL,
        places_occupees INTEGER DEFAULT 0
      )
    ''');
  }
  Future<int> insertClasse(Classe classe) async {

  final db = await instance.database;

  return await db.insert(
    'classes',
    classe.toJson(),
  );
}
}
