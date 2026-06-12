import 'package:flutter/material.dart';

const whatsappGreen = Color(0xff25D366);
const whatsappDarkGreen = Color(0xff075E54);
const whatsappLightGreen = Color(0xffE7FCE3); // For filter chips

ThemeData whatsappTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.white,

  colorScheme: ColorScheme.fromSeed(
    seedColor: whatsappGreen,
    primary: whatsappGreen,
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: Colors.white,
    foregroundColor: whatsappGreen,
    elevation: 0,
    scrolledUnderElevation: 0,
    iconTheme: IconThemeData(
      color: Colors.black87,
    ),
    actionsIconTheme: IconThemeData(
      color: Colors.black87,
    ),
    titleTextStyle: TextStyle(
      color: whatsappGreen,
      fontSize: 24,
      fontWeight: FontWeight.bold,
      letterSpacing: -0.5,
    ),
  ),
);