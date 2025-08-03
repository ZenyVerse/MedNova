import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/auth_service.dart';
import 'ui/login_page.dart';
import 'ui/home_page.dart';
import 'firebase_options.dart'; // ✅ This connects Firebase correctly on all platforms
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Request notification permissions on app startup.  This ensures the
  // device can receive push notifications if the user grants permission.
  final _notificationService = NotificationService();
  _notificationService.requestPermission();
  runApp(MedNovaApp());
}

class MedNovaApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MedNova',
      theme: ThemeData(
        // Use Material 3 design language and generate a cohesive colour
        // scheme from a seed colour.  This gives the app a polished,
        // modern appearance with consistent accent colours and
        // automatically handles light/dark variants.
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        } else if (snapshot.hasData) {
          return HomePage();
        } else {
          return LoginPage();
        }
      },
    );
  }
}
