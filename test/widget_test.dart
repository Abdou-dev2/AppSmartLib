// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:bibliosmart/core/constants/app_constants.dart';

class ConnectionTest extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Test Connexion')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                try {
                  // Test simple avec Dio direct
                  final response = await Dio().get(
                      '${AppConstants.baseUrl}/api/test/'  // Créez ce endpoint
                  );
                  print('✅ SUCCÈS: ${response.data}');
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Connecté à Django !'))
                  );
                } catch (e) {
                  print('❌ ÉCHEC: $e');
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red)
                  );
                }
              },
              child: Text('Tester connexion'),
            ),
          ],
        ),
      ),
    );
  }
}
