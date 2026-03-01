import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension ContextX on BuildContext {
  ThemeData get theme  => Theme.of(this);
  TextTheme  get tt    => Theme.of(this).textTheme;
  ColorScheme get cs   => Theme.of(this).colorScheme;

  void showSnack(String msg, {bool error = false}) {
    ScaffoldMessenger.of(this).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  void hideKeyboard() => FocusScope.of(this).unfocus();
}

extension DateX on DateTime {
  String get display => DateFormat('dd MMM yyyy').format(this);
  String get iso     => toIso8601String();
}

extension StringX on String {
  String get initials {
    final parts = trim().split(' ').where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '\${parts[0][0]}\${parts[1][0]}'.toUpperCase();
  }

  String get capitalize =>
      isEmpty ? this : '\${this[0].toUpperCase()}\${substring(1).toLowerCase()}';
}
