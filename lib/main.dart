import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'helper/database/database_helper.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper().database;
  await initializeDateFormatting('id_ID', null);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Spending Management',
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}
