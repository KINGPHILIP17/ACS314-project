import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';
import 'package:get/get.dart';
import 'package:molten_navigationbar_flutter/molten_navigationbar_flutter.dart';
import 'package:flutter_application_1/controllers/homecontroller.dart';

// Import your custom screens here
import 'package:flutter_application_1/views/dashboard.dart';
import 'package:flutter_application_1/views/orders.dart';
import 'package:flutter_application_1/views/jeweleries.dart';
import 'package:flutter_application_1/views/profile.dart';

final HomeController homeController = Get.put(HomeController());

class homescreen extends StatelessWidget {
  homescreen({
    super.key,
  }); // Removed 'const' so we can initialize the list below

  // 1. Create a list of the screens corresponding to your tabs
  final List<Widget> screens = [
    const Dashboard(), // Index 0
    const Orders(), // Index 1
    const Jeweleries(), // Index 2
    const Profile(), // Index 3
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        // 2. Replace the hardcoded Text with the active screen from the list
        body: screens[homeController.selectedIndex.value],

        bottomNavigationBar: MoltenBottomNavigationBar(
          selectedIndex: homeController.selectedIndex.value,

          onTabChange: (clickedIndex) {
            homeController.setSelected(clickedIndex);
          },

          barColor: primaryColor,
          domeCircleColor: Colors.white,

          tabs: [
            MoltenTab(
              icon: Icon(
                Icons.dashboard,
                color: homeController.selectedIndex.value == 0
                    ? primaryColor
                    : Colors.white,
              ),
            ),
            MoltenTab(
              icon: Icon(
                Icons.home,
                color: homeController.selectedIndex.value == 1
                    ? primaryColor
                    : Colors.white,
              ),
            ),
            MoltenTab(
              icon: Icon(
                Icons.category,
                color: homeController.selectedIndex.value == 2
                    ? primaryColor
                    : Colors.white,
              ),
            ),
            MoltenTab(
              icon: Icon(
                Icons.person,
                color: homeController.selectedIndex.value == 3
                    ? primaryColor
                    : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
