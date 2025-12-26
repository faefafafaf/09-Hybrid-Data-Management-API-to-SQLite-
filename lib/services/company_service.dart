import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/contact.dart';

class CompanyService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/users';

  Future<List<Contact>> fetchContacts() async {
    final response = await http.get(
      Uri.parse(_baseUrl),
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
      },
    );

    if (response.statusCode == 200) {
      List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Contact.fromApi(json)).toList();
    } else {
      throw Exception('Failed to load contacts');
    }
  }
}