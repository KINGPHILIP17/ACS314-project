import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class Logincontroller extends GetxController {
  final store = GetStorage();

  var username = "".obs;

  void saveUsername(String username) {
    this.username.value = username;
    store.write("username", username);
  }

  String readUsername() {
    return store.read("username") ?? "";
  }
}
