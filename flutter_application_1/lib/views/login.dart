import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:http/http.dart' as http;

TextEditingController usernameController = TextEditingController();
TextEditingController passwordController = TextEditingController();
Logincontroller loginController = Get.put(Logincontroller());

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    usernameController.text = loginController.readUsername();
    return Scaffold(
      appBar: AppBar(
        title: Text(("My App")),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
        child: Column(
          // mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 55),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Image.asset("frog.png", height: 100)],
            ),
            SizedBox(height: 25),
            Text(
              "Enter Username:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextField(
              controller: usernameController,
              decoration: InputDecoration(
                hint: Text("Your email or phone number"),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Enter Password:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(
                hint: Text("Your password"),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
                suffixIcon: Icon(Icons.visibility),
              ),
            ),
            SizedBox(height: 25),
            MaterialButton(
              onPressed: () async {
                loginController.saveUsername(usernameController.text);
                loginController.login(
                  usernameController.text,
                  passwordController.text,
                );
                if (usernameController.text.isEmpty) {
                  Get.snackbar(
                    "Invalid",
                    "Kindly enter valid username",
                    snackPosition: SnackPosition.BOTTOM,
                  );
                } else if (passwordController.text.isEmpty) {
                  Get.snackbar(
                    "Invalid",
                    "Kindly enter valid password",
                    snackPosition: SnackPosition.BOTTOM,
                  );
                } else {
                  final response = await http.post(
                    Uri.parse(
                      "http://localhost/jewelerysales/login.php?email=${usernameController.text}&password=${passwordController}",
                    ),
                  );

                  if (response.statusCode == 200) {
                    final serverData = jsonDecode(response.body);
                    if (serverData['success'] == true) {
                      String email = serverData["user"][0]["email"];
                      print(email); //stored in shared preferences
                      Get.toNamed('/home');
                    } else {
                      Get.snackbar("Wrong Credentials", serverData["message"]);
                    }
                  } else {
                    Get.snackbar(
                      "Server Error",
                      "Error occured while logging in",
                    );
                  }

                  // Get.offAndToNamed("/home");
                }
              },
              color: secondaryColor,
              height: 50,
              minWidth: double.infinity,
              child: Text(
                "Login",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Text("No Account?"),
                SizedBox(width: 5),
                GestureDetector(
                  child: Text(
                    "Register",
                    style: TextStyle(color: Colors.pinkAccent),
                  ),
                  onTap: () {
                    Get.toNamed("/register");
                  },
                ),
                Spacer(),
                Text("Forgot Passward?"),
                SizedBox(width: 5),
                Text("Recover", style: TextStyle(color: Colors.pinkAccent)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
