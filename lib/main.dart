import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'screens/login_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.instance.database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const lavenderPrimary = Color(0xFFB39DDB); // soft lavender
    const lavenderDark = Color(0xFF9575CD);
    const lavenderLight = Color(0xFFF3EFFF);

    return MaterialApp(
      title: 'Aplikasi Manajemen Karyawan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: lavenderPrimary,
        scaffoldBackgroundColor: lavenderLight,

        colorScheme: ColorScheme.fromSeed(
          seedColor: lavenderPrimary,
          primary: lavenderPrimary,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: lavenderPrimary,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),

        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: lavenderDark,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
      home: const LoginPage(),
    );
  }
}
