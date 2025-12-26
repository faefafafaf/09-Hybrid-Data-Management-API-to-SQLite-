import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../repositories/contact_repository.dart';

class EditPersonScreen extends StatefulWidget {
  const EditPersonScreen({super.key});
  @override
  State<EditPersonScreen> createState() => _EditPersonScreenState();
}

class _EditPersonScreenState extends State<EditPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _repository = ContactRepository();
  
  Contact? _contact;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_contact == null) {
      _contact = ModalRoute.of(context)!.settings.arguments as Contact;
      _nameController.text = _contact!.name;
      _phoneController.text = _contact!.phoneNumber;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Person')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
              TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone')),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    // อัปเดตข้อมูลใน Object เดิม
                    _contact!.name = _nameController.text;
                    _contact!.phoneNumber = _phoneController.text;

                    // สั่ง Repository อัปเดต
                    await _repository.updateContact(_contact!);

                    // ส่งค่ากลับไปหน้า View
                    if (mounted) Navigator.pop(context, _contact);
                  }
                },
                child: const Text('Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}