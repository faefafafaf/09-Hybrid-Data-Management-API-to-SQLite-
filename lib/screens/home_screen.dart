import 'package:flutter/material.dart';
import '../repositories/contact_repository.dart';
import '../models/contact.dart';
import '../services/company_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repository = ContactRepository(); // เรียกใช้ Repository
  final _companyService = CompanyService(); // สำหรับ Import ข้อมูลจากภายนอก
  List<Contact> contacts = []; // รายการทั้งหมด
  List<Contact> _filteredContacts = []; // รายการที่แสดงผล (หลังจากค้นหา)

  @override
  void initState() {
    super.initState();
    
    // Exercise 4: Auto-Sync on Startup
    // 1. Load local data first (Fast UX)
    _refreshList(); 

    // Check first run and import if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFirstRun();
    });

    // 2. Perform Background Sync
    _repository.syncData().then((_) {
      // 3. Once sync is done, reload list to update status icons (Green/Grey)
      print("Auto-Sync Completed");
      _refreshList(); 
    });
  }

  // Exercise 3: Search Functionality
  void _runFilter(String keyword) {
    List<Contact> results = [];
    if (keyword.isEmpty) {
      results = contacts; // Show all if search is empty
    } else {
      results = contacts
          .where((c) => c.name.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    }
    setState(() {
      _filteredContacts = results;
    });
  }

  void _refreshList() async {
    final data = await _repository.getAllContacts();
    setState(() {
      contacts = data;
      _filteredContacts = data; // Initialize display list
    });
  }

  Future<void> _checkFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    bool isFirstRun = prefs.getBool('isFirstRun') ?? true;
    
    // ออโต้ดึงถ้า first run หรือ contacts ว่างเปล่า
    if (isFirstRun || contacts.isEmpty) {
      if (isFirstRun) {
        await prefs.setBool('isFirstRun', false);
      }
      await _importContacts();
    }
  }

  Future<void> _importContacts() async {
    // แสดงข้อความกำลังดาวน์โหลด
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Downloading...')),
    );

    try {
      // ดึงข้อมูลจาก API
      List<Contact> importedContacts = await _companyService.fetchContacts();

      // บันทึกลงฐานข้อมูล (กันข้อมูลซ้ำ)
      int importedCount = 0;
      for (var contact in importedContacts) {
        // เช็คว่าชื่อนี้มีอยู่แล้วหรือไม่
        bool exists = contacts.any((c) => c.name == contact.name);
        if (!exists) {
          await _repository.addContact(contact);
          importedCount++;
        }
      }

      // รีเฟรชหน้าจอ
      _refreshList();

      // ซ่อน SnackBar ก่อนหน้า
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      // แสดงข้อความสำเร็จ
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('นำเข้าข้อมูลสำเร็จ! เพิ่ม $importedCount รายชื่อใหม่'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // ซ่อน SnackBar ก่อนหน้า
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      // แสดงข้อความผิดพลาด
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('เกิดข้อผิดพลาด: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // แก้ภาพซ้อน (Ghosting)
      appBar: AppBar(
        title: const Text('Contacts'),
        actions: [
          // ปุ่ม Sync Manual (ยังคงไว้สำหรับการใช้งานแบบ Manual)
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Syncing data...')),
              );
              await _repository.syncData();
              _refreshList(); // โหลดข้อมูลใหม่เพื่ออัปเดตสถานะไอคอน
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
            },
          ),
          IconButton(
            icon: const Icon(Icons.cloud_download),
            tooltip: 'Import Company Directory',
            onPressed: _importContacts,
          ),
        ],
      ),
      // Exercise 3: Search + Pull-to-Refresh + Swipe to Delete
      body: Column(
        children: [
          // Exercise 3: Search Bar
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => _runFilter(value),
            ),
          ),
          // Exercise 2 & 1: Pull-to-Refresh + Swipe to Delete
          Expanded(
            child: RefreshIndicator(
              // Exercise 2: Pull-to-Refresh for Import
              onRefresh: () async {
                await _importContacts();
              },
              child: ListView.builder(
                // Use filtered list
                itemCount: _filteredContacts.length,
                itemBuilder: (ctx, index) {
                  final contact = _filteredContacts[index];
                  
                  // Exercise 1: Swipe to Delete
                  return Dismissible(
                    key: Key(contact.id.toString()), // Unique Key is required
                    direction: DismissDirection.endToStart, // Swipe right to left
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (direction) {
                      // 1. Delete from Repository (SQLite + Firebase)
                      _repository.deleteContact(contact);

                      // 2. Remove from lists
                      setState(() {
                        contacts.remove(contact);
                        if (_filteredContacts != contacts) {
                          _filteredContacts.remove(contact);
                        }
                      });

                      // 3. Show feedback
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${contact.name} deleted')),
                      );
                    },
                    child: ListTile(
                      title: Text(contact.name),
                      subtitle: Text(contact.phoneNumber),
                      // แสดงสถานะ: เขียว=Syncแล้ว, เทา=รอSync
                      trailing: Icon(
                        Icons.cloud_done,
                        color: contact.isSynced == 1 ? Colors.green : Colors.grey,
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, '/view_person', arguments: contact)
                            .then((_) => _refreshList());
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.pushNamed(context, '/add_person')
              .then((_) => _refreshList());
        },
      ),
    );
  }
}