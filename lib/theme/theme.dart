import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MiTheme {
  //  Orange accent
  static const Color miOrange = Color(0xFFFF6900);
  static const Color miOrangeLight = Color(0xFFFF8C42);
  static const Color miOrangeDark = Color(0xFFE55A00);

  static const Color miBackground = Color(0xFFF5F5F5);
  static const Color miSurface = Color(0xFFFFFFFF);
  static const Color miDarkBackground = Color(0xFF121212);
  static const Color miDarkSurface = Color(0xFF1E1E1E);
  static const Color miDarkCard = Color(0xFF2C2C2C);

  static ThemeData get lightTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: miOrange,
          brightness: Brightness.light,
          primary: miOrange,
          secondary: miOrangeLight,
          surface: miSurface,
          background: miBackground,
        ),
        scaffoldBackgroundColor: miBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: miSurface,
          foregroundColor: Color(0xFF1A1A1A),
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 20,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
          ),
          iconTheme: IconThemeData(color: Color(0xFF1A1A1A)),
          actionsIconTheme: IconThemeData(color: Color(0xFF1A1A1A)),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: miSurface,
          selectedItemColor: miOrange,
          unselectedItemColor: Color(0xFF9E9E9E),
          type: BottomNavigationBarType.fixed,
          elevation: 8,
          selectedLabelStyle: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: TextStyle(fontSize: 11),
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: miSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFFF0F0F0),
          selectedColor: miOrange.withOpacity(0.15),
          labelStyle: const TextStyle(fontSize: 13),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1A1A1A)),
        dividerTheme: const DividerThemeData(
          color: Color(0xFFF0F0F0),
          thickness: 1,
        ),
        fontFamily: 'Roboto',
      );

  static ThemeData get darkTheme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: miOrange,
          brightness: Brightness.dark,
          primary: miOrange,
          secondary: miOrangeLight,
          surface: miDarkSurface,
          background: miDarkBackground,
        ),
        scaffoldBackgroundColor: miDarkBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: miDarkBackground,
          foregroundColor: Colors.white,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: miDarkSurface,
          selectedItemColor: miOrange,
          unselectedItemColor: Colors.grey[600],
          type: BottomNavigationBarType.fixed,
          elevation: 8,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: miDarkCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        dividerTheme: DividerThemeData(
          color: Colors.white.withOpacity(0.08),
          thickness: 1,
        ),
        fontFamily: 'Roboto',
      );
}

// style overlay colors
class MiColors {
  static Color overlay(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.black.withOpacity(0.5)
          : Colors.white.withOpacity(0.8);
}
