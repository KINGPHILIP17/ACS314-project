import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class Logincontroller extends GetxController {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  int userId = 1; // Add this property near _savedUsername

  String _savedUsername = '';

  // Matches lib/views/login.dart line 18
  String readUsername() {
    return _savedUsername;
  }

  // Matches lib/views/login.dart line 75
  void saveUsername(String username) {
    _savedUsername = username;
  }

  Future<void> login([String? emailInput, String? passwordInput]) async {
    final email = (emailInput ?? emailController.text).trim();
    final password = passwordInput ?? passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Please enter both email and password');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://localhost/jewelerysales/login.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      print('Server response: ${response.body}');
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        userId = int.tryParse(data['user']['userid'].toString()) ?? 1;
        Get.snackbar('Success', data['message'] ?? 'Login successful');
        // Uncomment and update your route name to navigate after login:
        Get.offAllNamed('/home');
      } else {
        Get.snackbar('Login Failed', data['message'] ?? 'Invalid credentials');
      }
    } catch (e) {
      print('Login error: $e');
      Get.snackbar('Connection Error', 'Could not reach server');
    }
  }
}
