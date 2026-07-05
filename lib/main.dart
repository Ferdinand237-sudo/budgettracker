import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'screens/login_screen.dart';

Future<void> main() async {
  // Nécessaire car on effectue un travail asynchrone (initialisation des
  // locales) avant runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Le package intl exige que les données d'une locale soient initialisées
  // avant tout usage de DateFormat avec cette locale. Sans cet appel,
  // formatDate()/formatMontant() (utils/formatters.dart) lèvent une
  // LocaleDataException dès le premier affichage d'une transaction.
  await initializeDateFormatting('fr_FR', null);

  // sqflite ne fonctionne nativement que sur Android et iOS. Sur desktop
  // (Windows, macOS, Linux), il faut passer par sqflite_common_ffi, qui
  // s'appuie sur une librairie SQLite native au lieu d'un plugin mobile.
  // Sans cette initialisation, toute requête à la base lève une exception,
  // ce qui provoquait le message "Une erreur est survenue" à la connexion.
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(const BudgetTrackerApp());
}

class BudgetTrackerApp extends StatelessWidget {
  const BudgetTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1A56DB);

    return MaterialApp(
      title: 'BudgetTracker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: primaryColor, width: 1.6),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
        navigationBarTheme: NavigationBarThemeData(
          indicatorColor: primaryColor.withOpacity(0.12),
          backgroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
