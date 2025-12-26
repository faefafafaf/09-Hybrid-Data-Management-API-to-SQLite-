import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../repositories/contact_repository.dart'; // อย่าลืม import Repository

class ViewPersonScreen extends StatefulWidget {
  const ViewPersonScreen({super.key});
  @override
  State<ViewPersonScreen> createState() => _ViewPersonScreenState();
}

class _ViewPersonScreenState extends State<ViewPersonScreen> {
  Contact? _contact;
  final _repository = ContactRepository(); // เรียกใช้ Repository

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_contact == null) {
      _contact = ModalRoute.of(context)!.settings.arguments as Contact;
    }
  }

  // ฟังก์ชันแสดง Dialog ยืนยันการลบ
  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete ${_contact!.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), // ปิด Dialog (ไม่ลบ)
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx); // ปิด Dialog ก่อน
              
              // สั่งลบผ่าน Repository
              await _repository.deleteContact(_contact!);

              if (mounted) {
                // ปิดหน้า View กลับไปหน้า Home
                Navigator.pop(context); 
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View Person'),
        actions: [
          // [เพิ่มส่วนนี้] ปุ่มถังขยะ
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: _confirmDelete, // กดแล้วเรียกฟังก์ชันยืนยัน
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Name: ${_contact!.name}', style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 10),
            Text('Phone: ${_contact!.phoneNumber}', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            Row(
              children: [
                const Text('Status: '),
                Icon(
                  Icons.circle,
                  size: 14,
                  color: _contact!.isSynced == 1 ? Colors.green : Colors.grey,
                ),
                Text(
                  _contact!.isSynced == 1 ? " Online" : " Offline Only",
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.edit),
        onPressed: () async {
          final result = await Navigator.pushNamed(context, '/edit_person', arguments: _contact);
          if (result is Contact) {
            setState(() {
              _contact = result;
            });
          }
        },
      ),
    );
  }
}