import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../repositories/contact_repository.dart';

class AddPersonScreen extends StatefulWidget {
  const AddPersonScreen({super.key});
  @override
  State<AddPersonScreen> createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends State<AddPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _repository = ContactRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // 1. บังคับพื้นหลังเป็นสีขาวทึบ (แก้ภาพซ้อน)
      appBar: AppBar(title: const Text('Add Person')),
      body: Container(
        color: Colors.white, // ชั้นที่ 2: ถมสีขาวทับลงไปที่ Body โดยตรง
        width: double.infinity,
        height: double.infinity,
        child: SingleChildScrollView( // เพิ่ม ScrollView กันคีย์บอร์ดบัง
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 20), // เว้นระยะด้านบนนิดนึง
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    filled: true,
                    fillColor: Color(0xFFF5F5F5),
                    border: OutlineInputBorder(),
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                  ),
                  validator: (v) => v!.isEmpty ? 'Enter name' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    filled: true, 
                    fillColor: Color(0xFFF5F5F5),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v!.isEmpty ? 'Enter phone' : null,
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 55, // ปุ่มสูงขึ้นอีกนิด
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue, // สีปุ่มชัดๆ
                      foregroundColor: Colors.white, // สีตัวหนังสือ
                      elevation: 5, // มีเงาเล็กน้อย
                    ),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final newContact = Contact(
                          name: _nameController.text,
                          phoneNumber: _phoneController.text,
                        );
                        await _repository.addContact(newContact);
                        if (mounted) Navigator.pop(context);
                      }
                    },
                    child: const Text('Save Person', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}