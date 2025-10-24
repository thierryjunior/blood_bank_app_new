import 'package:flutter/material.dart';

final Color primaryRed = Colors.red.shade700;

final ThemeData appTheme = ThemeData(
  // Correction: 'late final' n'est pas nécessaire ici et la syntaxe a été simplifiée
  primarySwatch: Colors.red,
  primaryColor: primaryRed,
  hintColor: Colors.grey,

  appBarTheme: AppBarTheme(
    backgroundColor: primaryRed,
    foregroundColor: Colors.white,
    elevation: 4,
    centerTitle: true,
    titleTextStyle: const TextStyle(
      color: Colors.white,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryRed,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: primaryRed,
      side: BorderSide(color: primaryRed, width: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: primaryRed, width: 2),
      borderRadius: BorderRadius.circular(10),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
      borderRadius: BorderRadius.circular(10),
    ),
    errorBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.red, width: 2),
      borderRadius: BorderRadius.circular(10),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.red.shade900, width: 2),
    ),
    filled: true,
    fillColor: Colors.white,
    labelStyle: TextStyle(color: Colors.grey.shade700),
    hintStyle: TextStyle(color: Colors.grey.shade500),
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
  ),

  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    selectedItemColor: primaryRed,
    unselectedItemColor: Colors.grey.shade600,
    showUnselectedLabels: true,
    type: BottomNavigationBarType.fixed,
  ),

  // Correction ici : Utilisation de CardThemeData et correction complète de la syntaxe
  cardTheme: CardThemeData(
    elevation: 5,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
  ),

  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: primaryRed,
    foregroundColor: Colors.white,
  ),
);
