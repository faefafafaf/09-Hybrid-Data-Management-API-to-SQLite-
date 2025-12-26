class Contact {
  int? id;             // ID ของ SQLite (Local)
  String? firestoreId; // ID ของ Firebase (Cloud)
  String name;
  String phoneNumber;
  int isSynced;        // 0 = ยังไม่ Sync, 1 = Sync แล้ว

  Contact({
    this.id,
    this.firestoreId,
    required this.name,
    required this.phoneNumber,
    this.isSynced = 0, // Default คือ 0 (Offline)
  });

  // แปลง Object -> Map สำหรับบันทึก
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'firestoreId': firestoreId,
      'name': name,
      'phoneNumber': phoneNumber,
      'isSynced': isSynced,
    };
  }
  
  // แปลง Object -> Map สำหรับส่งขึ้น Firebase (ไม่เอา id เครื่อง)
  Map<String, dynamic> toFirestoreMap() {
    return {
      'name': name,
      'phoneNumber': phoneNumber,
    };
  }

  // สร้าง Object จาก Map (SQLite)
  static Contact fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'],
      firestoreId: map['firestoreId'],
      name: map['name'],
      phoneNumber: map['phoneNumber'],
      isSynced: map['isSynced'] ?? 0,
    );
  }

  // สร้าง Object จาก Firebase Map
  static Contact fromFirestoreMap(Map<String, dynamic> map, String firestoreId) {
    return Contact(
      firestoreId: firestoreId,
      name: map['name'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      isSynced: 1, // ข้อมูลจาก Firebase ถือว่า Sync แล้ว
    );
  }

  // สร้าง Object จาก API JSON
  factory Contact.fromApi(Map<String, dynamic> json) {
    return Contact(
      name: json['name'] ?? '',
      phoneNumber: json['phone'] ?? '',
      isSynced: 0, // ข้อมูลใหม่ยังไม่ได้ Sync
    );
  }
}