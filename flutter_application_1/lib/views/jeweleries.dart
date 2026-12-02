import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/jewelerycontroller.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';

Jewelerycontroller jeweleryController = Get.put(Jewelerycontroller());

class Jeweleries extends StatelessWidget {
  const Jeweleries({super.key});

  @override
  Widget build(BuildContext context) {
    jeweleryController.getJeweleries();
    return Obx(
      () => Scaffold(
        body: jeweleryController.isLoading.value
            ? CircularProgressIndicator()
            : ListView.builder(
                itemCount: jeweleryController.Jeweleries.length,
                itemBuilder: (context, index) {
                  return Row(
                    children: [
                      Image.network(
                        "http://localhost/jewelerysales/jeweleryimages/${jeweleryController.Jeweleries[index]['stock_name']}", // Update with your exact filename
                      ),
                      Column(
                        children: [
                          Text(
                            jeweleryController
                                    .Jeweleries[index]['stock_name'] ??
                                '',
                          ),
                          Text(
                            jeweleryController
                                    .Jeweleries[index]['stock_price'] ??
                                '',
                          ),
                          Text(
                            jeweleryController
                                    .Jeweleries[index]['stock_quantity'] ??
                                '',
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}
