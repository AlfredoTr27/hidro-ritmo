import 'package:flutter/material.dart';
import 'pages/login_page.dart';

void main() => runApp(const HydroritmoApp());

class HydroritmoApp extends StatelessWidget {
  const HydroritmoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hydroritmo',
      debugShowCheckedModeBanner: false,
      home: const LoginPage(),
    );
  }
}
