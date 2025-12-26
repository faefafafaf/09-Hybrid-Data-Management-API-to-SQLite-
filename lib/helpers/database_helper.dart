import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;
import '../models/contact.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper.internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper.internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    final pathDB = await getDatabasesPath();
    final dbPath = path.join(pathDB, 'contacts_offline.db');

    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute(
          'CREATE TABLE contacts ('
          'id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'firestoreId TEXT, '
          'name TEXT, '
          'phoneNumber TEXT, '
          'isSynced INTEGER DEFAULT 0)',
        );
      },
    );
  }

  // Insert และคืนค่า ID ของ Local
  Future<int> insertContact(Contact contact) async {
    final db = await database;
    return await db.insert('contacts', contact.toMap());
  }

  // Update ข้อมูล
  Future<int> updateContact(Contact contact) async {
    final db = await database;
    return await db.update(
      'contacts',
      contact.toMap(),
      where: 'id = ?',
      whereArgs: [contact.id],
    );
  }

  // Update เฉพาะสถานะ Sync และ firestoreId
  Future<void> updateSyncStatus(int localId, String firestoreId) async {
    final db = await database;
    await db.update(
      'contacts',
      {'isSynced': 1, 'firestoreId': firestoreId},
      where: 'id = ?',
      whereArgs: [localId],
    );
  }

  // Delete ฟังก์ชันลบข้อมูลในเครื่อง
  Future<void> deleteContact(int id) async {
    final db = await database;
    await db.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ดึงข้อมูลทั้งหมด
  Future<List<Contact>> getContacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('contacts');
    return List.generate(maps.length, (i) => Contact.fromMap(maps[i]));
  }

  // ดึงเฉพาะข้อมูลที่ยังไม่ได้ Sync (isSynced = 0)
  Future<List<Contact>> getUnsyncedContacts() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'contacts',
      where: 'isSynced = ?',
      whereArgs: [0],
    );
    return List.generate(maps.length, (i) => Contact.fromMap(maps[i]));
  }

  // ลบข้อมูลทั้งหมด (สำหรับ Sync จาก Firebase)
  Future<void> clearAllContacts() async {
    final db = await database;
    await db.delete('contacts');
  }
}