import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/route.dart';
import 'package:flutter_application_1/views/login.dart';
import 'package:flutter_application_1/views/registration.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:flutter_application_1/views/orders.dart';

void main() {
  runApp(KoinApp());
}

class KoinApp extends StatelessWidget {
  const KoinApp({super.key});

  @override
  Widget build(BuildContext context) {
    //most code
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: "/",
      getPages: myRoutes,
    );
  }
}
