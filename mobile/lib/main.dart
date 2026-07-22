import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'services/api_service.dart';

void main() {
  runApp(const SecureCicdApp());
}

class SecureCicdApp extends StatelessWidget {
  const SecureCicdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Démo CI/CD sécurisé',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: HomeScreen(apiService: ApiService()),
    );
  }
}
