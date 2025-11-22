import 'dart:io';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static dynamic _db;

  static Future<dynamic> initDb() async {
    if (_db != null) return _db;

    String dbName = 'mydatabase.db';
    String dbPath;

    // Initialize FFI for desktop
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // Get appropriate database path based on platform
    if (kIsWeb) {
      dbPath = 'mydatabase.db';
    } else {
      // Use Desktop folder for easy access
      String appDir = Platform.environment['USERPROFILE'] ?? 
                      Platform.environment['HOME'] ?? 
                      Directory.current.path;
      
      String dbDir = join(appDir, 'Desktop', 'sqlcipher_databases');
      await Directory(dbDir).create(recursive: true);
      dbPath = join(dbDir, dbName);
      print('Database path: $dbPath');
    }

    // Initialize empty database if it doesn't exist
    if (!await File(dbPath).exists()) {
      print('Creating new database at: $dbPath');
    }

    // Open database
    try {
      _db = await databaseFactory.openDatabase(dbPath);
      
      // Ensure table exists
      await _db.execute('''
        CREATE TABLE IF NOT EXISTS users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL,
          age INTEGER NOT NULL
        )
      ''');
    } catch (e) {
      print('Error opening database: $e');
      rethrow;
    }

    return _db;
  }

  // Export database to assets folder
  static Future<void> exportDatabaseToAssets() async {
    try {
      if (_db == null) {
        await initDb();
      }

      String dbName = 'mydatabase.db';
      String sourcePath;

      if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
        String appDir = Platform.environment['USERPROFILE'] ?? 
                        Platform.environment['HOME'] ?? 
                        Directory.current.path;
        
        String dbDir = join(appDir, 'Desktop', 'sqlcipher_databases');
        sourcePath = join(dbDir, dbName);
      } else {
        return;
      }

      // Close database before copying
      await _db.close();
      _db = null;

      // Copy to assets folder as sample.db
      String assetPath = join(Directory.current.path, 'assets', 'sample.db');
      await Directory(join(Directory.current.path, 'assets')).create(recursive: true);
      
      File sourceFile = File(sourcePath);
      if (await sourceFile.exists()) {
        await sourceFile.copy(assetPath);
        print('Database exported to assets: $assetPath');
      }

      // Reopen database
      await initDb();
    } catch (e) {
      print('Error exporting database: $e');
      rethrow;
    }
  }
}
