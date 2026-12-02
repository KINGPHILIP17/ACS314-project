import 'package:get/state_manager.dart';

class HomeController extends GetxController {
  var selectedIndex = 0.obs;
  void setSelected(int index) {
    selectedIndex.value = index;
  }
}
