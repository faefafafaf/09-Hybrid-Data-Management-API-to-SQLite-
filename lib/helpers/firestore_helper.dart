import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/contact.dart';

class FirestoreHelper {
  CollectionReference? _contactCollection;
  bool _isFirebaseAvailable = false;

  // Lazy initialization - ตรวจสอบ Firebase ก่อนใช้งาน
  CollectionReference? get contactCollection {
    if (!_isFirebaseAvailable) {
      try {
        Firebase.app(); // ตรวจสอบว่า Firebase initialized หรือยัง
        _contactCollection = FirebaseFirestore.instance.collection('contacts');
        _isFirebaseAvailable = true;
      } catch (e) {
        _isFirebaseAvailable = false;
        return null;
      }
    }
    return _contactCollection;
  }

  // ตรวจสอบว่า Firebase พร้อมใช้งานหรือไม่
  bool get isAvailable => contactCollection != null;

  // เพิ่มข้อมูลและคืนค่า Document ID กลับมา
  Future<String?> addContactReturnId(Contact contact) async {
    if (!isAvailable) return null;
    DocumentReference docRef = await contactCollection!.add(contact.toFirestoreMap());
    return docRef.id;
  }

  // อัปเดตข้อมูลบน Cloud
  Future<bool> updateContact(Contact contact) async {
    if (!isAvailable || contact.firestoreId == null) return false;
    await contactCollection!.doc(contact.firestoreId).update(contact.toFirestoreMap());
    return true;
  }

  // ลบข้อมูลบน Cloud
  Future<bool> deleteContact(String firestoreId) async {
    if (!isAvailable) return false;
    await contactCollection!.doc(firestoreId).delete();
    return true;
  }

  // ดึงข้อมูลทั้งหมดจาก Firebase
  Future<List<Contact>> getAllContacts() async {
    if (!isAvailable) return [];
    
    QuerySnapshot snapshot = await contactCollection!.get();
    return snapshot.docs.map((doc) {
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      return Contact.fromFirestoreMap(data, doc.id);
    }).toList();
  }
}