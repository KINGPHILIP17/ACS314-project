import 'dart:convert';

import 'package:get/state_manager.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart' as http;

class Jewelerycontroller extends GetxController {
  var Jeweleries = [].obs;
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  Future<void> getJeweleries() async {
    final response = await http.post(
      Uri.parse("http://localhost/jewelerysales/getjewelery.php"),
    );
    print(response.body);
    if (response.statusCode == 200) {
      isLoading.value = false;
      var responseData = jsonDecode(response.body);
      var jeweleriesData = responseData['data'];
      Jeweleries.value = jeweleriesData;
    } else {
      errorMessage.value = "Failed to fetch jeweleries";
      isLoading.value = false;
    }
  }
}
