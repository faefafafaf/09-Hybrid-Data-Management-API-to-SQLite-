import '../helpers/database_helper.dart';
import '../helpers/firestore_helper.dart';
import '../models/contact.dart';

class ContactRepository {
  final _dbHelper = DatabaseHelper();
  final _firestoreHelper = FirestoreHelper();

  // เช็คว่าสามารถ Sync ได้หรือไม่ (Bypass check net for testing)
  Future<bool> _canSync() async {
    // return await _isConnected() && _firestoreHelper.isAvailable;
    return _firestoreHelper.isAvailable; // ลองบังคับให้ Sync เลย ถ้า Firebase พร้อม
  }

  // 1. เพิ่มข้อมูล (Offline First Logic)
  Future<void> addContact(Contact contact) async {
    // 1.1 เซฟลง SQLite ก่อนเสมอ (เพื่อ UX ที่เร็ว)
    contact.isSynced = 0; 
    int localId = await _dbHelper.insertContact(contact);
    contact.id = localId; // อัปเดต ID กลับมา

    // 1.2 ถ้ามีเน็ต และ Firebase พร้อม ให้ยิงขึ้น Firebase เลย
    if (await _canSync()) {
      try {
        String? firestoreId = await _firestoreHelper.addContactReturnId(contact);
        if (firestoreId != null) {
          // อัปเดต SQLite ว่า Sync แล้ว
          await _dbHelper.updateSyncStatus(localId, firestoreId);
        }
      } catch (e) {
        print("Auto Sync Failed: $e");
        // ถ้าพัง ไม่เป็นไร ข้อมูลอยู่ใน Local แล้ว รอ Sync ทีหลัง
      }
    }
  }

  // 2. แก้ไขข้อมูล
  Future<void> updateContact(Contact contact) async {
    // แก้ใน Local ก่อน และตั้งสถานะเป็น 0 (เผื่อแก้แล้วเน็ตหลุด)
    contact.isSynced = 0; 
    await _dbHelper.updateContact(contact);

    if (await _canSync() && contact.firestoreId != null) {
      try {
        bool success = await _firestoreHelper.updateContact(contact);
        if (success) {
          // ถ้าแก้บน Cloud สำเร็จ ก็กลับมาแก้สถานะเป็น 1
          await _dbHelper.updateSyncStatus(contact.id!, contact.firestoreId!);
        }
      } catch (e) {
        print("Update Cloud Failed: $e");
      }
    }
  }

  // 3. ระบบ Sync แบบ Manual (กดปุ่ม) - แบบ Bidirectional
  Future<void> syncData() async {
    if (await _canSync()) {
      // Phase 1: Push local changes to Firebase
      List<Contact> unsyncedList = await _dbHelper.getUnsyncedContacts();

      for (var contact in unsyncedList) {
        try {
          if (contact.firestoreId == null) {
            // กรณีเป็นการเพิ่มใหม่
            String? firestoreId = await _firestoreHelper.addContactReturnId(contact);
            if (firestoreId != null) {
              await _dbHelper.updateSyncStatus(contact.id!, firestoreId);
            }
          } else {
            // กรณีเป็นการแก้ไข
            bool success = await _firestoreHelper.updateContact(contact);
            if (success) {
              await _dbHelper.updateSyncStatus(contact.id!, contact.firestoreId!);
            }
          }
        } catch (e) {
          print("Sync Error item ${contact.name}: $e");
        }
      }

      // Phase 2: Pull changes from Firebase (Firebase takes precedence)
      try {
        List<Contact> firebaseContacts = await _firestoreHelper.getAllContacts();
        
        // Clear local database and replace with Firebase data
        await _dbHelper.clearAllContacts();
        
        // Insert all Firebase data into local database
        for (var contact in firebaseContacts) {
          await _dbHelper.insertContact(contact);
        }
        
        print("✅ Bidirectional sync completed - ${firebaseContacts.length} contacts synced from Firebase");
      } catch (e) {
        print("❌ Failed to pull data from Firebase: $e");
      }
    } else {
      print("⚠️ Cannot sync: No internet or Firebase not available");
    }
  }

  Future<List<Contact>> getAllContacts() => _dbHelper.getContacts();

  // ฟังก์ชันลบข้อมูล (Delete Logic)
  Future<void> deleteContact(Contact contact) async {
    // 1. ลบออกจาก SQLite ก่อนทันที (เพื่อให้ User เห็นว่าหายไปเลย)
    if (contact.id != null) {
      await _dbHelper.deleteContact(contact.id!);
    }

    // 2. ถ้ามีเน็ต Firebase พร้อม และข้อมูลนี้เคยซิงค์ขึ้น Cloud แล้ว (มี firestoreId) ให้ตามไปลบ
    if (await _canSync() && contact.firestoreId != null) {
      try {
        await _firestoreHelper.deleteContact(contact.firestoreId!);
      } catch (e) {
        print("Delete Cloud Failed: $e");
        // กรณีนี้ข้อมูลในเครื่องหายแล้ว แต่บน Cloud ยังอยู่ (เรียกว่า Ghost data)
        // ในระบบจริงอาจต้องทำ Soft Delete (Mark as deleted) แทนการลบจริงในอนาคต
      }
    }
  }
}