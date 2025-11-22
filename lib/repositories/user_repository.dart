import '../models/user.dart';
import '../database_helper.dart';

class UserRepository {
  Future<List<User>> getUsers() async {
    try {
      final db = await DatabaseHelper.initDb();
      final List<Map<String, dynamic>> maps = await db.query('users');
      return List.generate(maps.length, (i) {
        return User.fromMap(maps[i]);
      });
    } catch (e) {
      print('Error getting users: $e');
      rethrow;
    }
  }

  Future<int> insertUser(User user) async {
    try {
      final db = await DatabaseHelper.initDb();
      return await db.insert('users', user.toMap());
    } catch (e) {
      print('Error inserting user: $e');
      rethrow;
    }
  }

  Future<int> updateUser(User user) async {
    try {
      final db = await DatabaseHelper.initDb();
      return await db.update(
        'users',
        user.toMap(),
        where: 'id = ?',
        whereArgs: [user.id],
      );
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  Future<int> deleteUser(int id) async {
    try {
      final db = await DatabaseHelper.initDb();
      return await db.delete('users', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('Error deleting user: $e');
      rethrow;
    }
  }
}
