import 'package:flutter/material.dart';
import 'package:note_app/pages/note_page.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:google_fonts/google_fonts.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shem Notes',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: const Color(0xFFF9F7F7), // Neutral
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Color(0xFF112D4E)), // Primary
        ),
        colorScheme: const ColorScheme.light().copyWith(
          primary: const Color(0xFF112D4E), // Primary
          secondary: const Color(0xFF3F72AF), // Secondary
          tertiary: const Color(0xFF442500), // Tertiary
          surface: Colors.white,
        ),
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme).copyWith(
          bodyMedium: GoogleFonts.poppins(color: const Color(0xFF112D4E).withOpacity(0.8)),
          titleLarge: GoogleFonts.poppins(color: const Color(0xFF112D4E), fontWeight: FontWeight.bold),
        ),
      ),
      home: const NotePage(),
    );
  }
}
