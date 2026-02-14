import 'package:flutter/material.dart';

final ThemeData appTheme = ThemeData(
  primarySwatch: Colors.blue,
  textTheme: TextTheme(
    bodyLarge: TextStyle(fontSize: 24),
    bodyMedium: TextStyle(fontSize: 20),
    bodySmall: TextStyle(fontSize: 16),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ButtonStyle(
      minimumSize: MaterialStateProperty.all(Size(200, 60)),
      textStyle: MaterialStateProperty.all(TextStyle(fontSize: 24)),
    ),
  ),
);
