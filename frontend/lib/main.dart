import 'package:flutter/material.dart';
import 'app/app.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('de_DE', null); // oder 'en_US', je nach Locale
  runApp(const App());
}