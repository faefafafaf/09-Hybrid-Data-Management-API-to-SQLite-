import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'helpers/database_helper.dart';
import 'screens/home_screen.dart';
import 'screens/add_person_screen.dart';
import 'screens/edit_person_screen.dart';
import 'screens/view_person_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize SQLite (only on mobile - not supported on Web)
  if (!kIsWeb) {
    await DatabaseHelper().initDatabase();
    print("SQLite initialized successfully");
  } else {
    print("Running on Web - SQLite not available, using Firebase only");
  }
  
  // Try to initialize Firebase (optional - จะ skip ถ้าไม่มี config)
  try {
    await Firebase.initializeApp();
    print("Firebase initialized successfully");
  } catch (e) {
    print("Firebase not configured (this is OK for local testing)");
    print("Error: $e");
  }
  
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline-First App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/add_person': (context) => const AddPersonScreen(),
        '/edit_person': (context) => const EditPersonScreen(),
        '/view_person': (context) => const ViewPersonScreen(),
      },
    );
  }
}