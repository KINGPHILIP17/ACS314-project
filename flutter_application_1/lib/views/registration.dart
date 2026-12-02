import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:get/get.dart';

TextEditingController nameController = TextEditingController();
TextEditingController emailController = TextEditingController();
TextEditingController phoneController = TextEditingController();
TextEditingController passwordController = TextEditingController();
TextEditingController confirmpasswordController = TextEditingController();

class RegistrationScreen extends StatelessWidget {
  const RegistrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Registration Page"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 0, 0),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(0, 0, 20, 100),
          children: [
            SizedBox(height: 55),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Image.asset("Frog.png", height: 100)],
            ),
            SizedBox(height: 25),
            Text(
              "Your Name",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                hint: Text("Enter Your Name"),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Your Email",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hint: Text("Enter Your email"),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Your Phone Number",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                hint: Text("Enter Your Phone No."),
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Your Password",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(
                hint: Text("Enter Your Password"),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
                suffixIcon: Icon(Icons.visibility),
              ),
            ),
            SizedBox(height: 25),
            Text(
              "Confirm Password",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            TextField(
              controller: confirmpasswordController,
              decoration: InputDecoration(
                hint: Text("Confirm your Password"),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
                suffixIcon: Icon(Icons.visibility),
              ),
            ),
            SizedBox(height: 25),
            MaterialButton(
              onPressed: () {
                if (nameController.text.isEmpty &&
                    emailController.text.isEmpty &&
                    phoneController.text.isEmpty &&
                    passwordController.text.isEmpty &&
                    confirmpasswordController.text.isEmpty) {
                  Get.snackbar(
                    "Invalid",
                    "Kindly fill in all entries correctly",
                    snackPosition: SnackPosition.BOTTOM,
                  );
                } else {
                  Get.snackbar(
                    "Successful",
                    "Account Registered",
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              },
              color: secondaryColor,
              height: 50,
              minWidth: double.infinity,
              child: Text(
                "Sign Up",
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
                Text("Already have an account?"),
                SizedBox(height: 5),
                GestureDetector(
                  child: Text(
                    "Sign in",
                    style: TextStyle(color: Colors.pinkAccent),
                  ),
                  onTap: () {
                    Get.offAllNamed("/");
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
