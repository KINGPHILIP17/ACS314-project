import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/logincontroller.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class Jewelerycontroller extends GetxController {
  var Jeweleries = [].obs;
  var cart = [].obs;
  var ordersList = [].obs;
  var recentOrders = [].obs;
  var dashboardStats = <String, dynamic>{
    'total_products': 0,
    'total_stock_units': 0,
    'low_stock_count': 0,
    'total_orders': 0,
    'total_revenue': 0.0,
  }.obs;

  var isLoading = true.obs;
  var isOrdersLoading = false.obs;
  var isDashboardLoading = false.obs;
  var isCheckingOut = false.obs;
  var isAddingStock = false.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    getJeweleries();
    getOrders();
    getDashboardStats();
  }

  int get currentUserId {
    return Get.isRegistered<Logincontroller>()
        ? Get.find<Logincontroller>().userId
        : 1;
  }

  Future<void> getJeweleries() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final response = await http.post(
        Uri.parse("http://localhost/jewelerysales/getjewelery.php"),
      );

      if (response.statusCode == 200) {
        var responseData = jsonDecode(response.body);
        if (responseData['success'] == 1) {
          Jeweleries.value = responseData['data'] ?? [];
        } else {
          errorMessage.value = responseData['error'] ?? "Failed to load data";
        }
      } else {
        errorMessage.value =
            "Failed to fetch jeweleries (${response.statusCode})";
      }
    } catch (e) {
      errorMessage.value = "Connection error: $e";
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getOrders() async {
    try {
      isOrdersLoading.value = true;
      final response = await http.post(
        Uri.parse("http://localhost/jewelerysales/getorders.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"userid": currentUserId}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == 1) {
          ordersList.value = data['data'] ?? [];
        }
      }
    } catch (e) {
      print("Error fetching orders: $e");
    } finally {
      isOrdersLoading.value = false;
    }
  }

  Future<void> getDashboardStats() async {
    try {
      isDashboardLoading.value = true;
      final response = await http.get(
        Uri.parse("http://localhost/jewelerysales/getdashboard.php"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == 1) {
          dashboardStats.value = Map<String, dynamic>.from(data['stats'] ?? {});
          recentOrders.value = data['recent_orders'] ?? [];
        }
      }
    } catch (e) {
      print("Error fetching dashboard: $e");
    } finally {
      isDashboardLoading.value = false;
    }
  }

  int _getStockId(dynamic item) {
    return int.tryParse(
          (item['stock_id'] ?? item['stockid'] ?? item['id'] ?? 0).toString(),
        ) ??
        0;
  }

  int getItemCartQty(dynamic item) {
    final id = _getStockId(item);
    final index = cart.indexWhere((c) => c['stock_id'] == id);
    return index == -1 ? 0 : cart[index]['quantity'] as int;
  }

  void addToCart(dynamic item) {
    final id = _getStockId(item);
    final maxStock =
        int.tryParse((item['stock_quantity'] ?? 0).toString()) ?? 0;
    final price = double.tryParse((item['stock_price'] ?? 0).toString()) ?? 0.0;
    final name = (item['stock_name'] ?? 'Item').toString();

    if (maxStock <= 0) {
      Get.snackbar(
        "Out of Stock",
        "$name is currently unavailable",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final index = cart.indexWhere((c) => c['stock_id'] == id);
    if (index != -1) {
      if (cart[index]['quantity'] < maxStock) {
        cart[index]['quantity'] += 1;
        cart.refresh();
      } else {
        Get.snackbar(
          "Stock Limit",
          "Only $maxStock available in stock",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } else {
      cart.add({
        'stock_id': id,
        'stock_name': name,
        'price': price,
        'quantity': 1,
        'max_stock': maxStock,
      });
    }
  }

  void decreaseFromCart(dynamic item) {
    final id = _getStockId(item);
    final index = cart.indexWhere((c) => c['stock_id'] == id);
    if (index == -1) return;

    if (cart[index]['quantity'] > 1) {
      cart[index]['quantity'] -= 1;
      cart.refresh();
    } else {
      cart.removeAt(index);
    }
  }

  double get totalAmount {
    return cart.fold(
      0.0,
      (sum, item) =>
          sum + ((item['price'] as num).toDouble() * (item['quantity'] as int)),
    );
  }

  int get totalItems {
    return cart.fold(0, (sum, item) => sum + (item['quantity'] as int));
  }

  Future<void> checkout() async {
    if (cart.isEmpty) return;

    try {
      isCheckingOut.value = true;

      final response = await http.post(
        Uri.parse("http://localhost/jewelerysales/checkout.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userid": currentUserId,
          "total_amount": totalAmount,
          "items": cart
              .map(
                (c) => {
                  "stock_id": c['stock_id'],
                  "quantity": c['quantity'],
                  "price": c['price'],
                },
              )
              .toList(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == 1) {
        cart.clear();
        if (Get.isBottomSheetOpen ?? false) Get.back();
        Get.snackbar(
          "Order Confirmed",
          data['message'] ?? "Checkout complete",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
        await Future.wait([getJeweleries(), getOrders(), getDashboardStats()]);
      } else {
        Get.snackbar(
          "Checkout Failed",
          data['message'] ?? "Could not complete order",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Could not connect to checkout server: $e",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isCheckingOut.value = false;
    }
  }

  Future<void> addStock({
    required String name,
    required double price,
    required int quantity,
    required String imageFile,
  }) async {
    try {
      isAddingStock.value = true;

      final response = await http.post(
        Uri.parse("http://localhost/jewelerysales/addstock.php"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "stock_name": name,
          "stock_price": price,
          "stock_quantity": quantity,
          "stock_image": imageFile,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == 1) {
        if (Get.isDialogOpen ?? false) Get.back();
        Get.snackbar(
          "Stock Added",
          data['message'] ?? "$name added successfully",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade700,
          colorText: Colors.white,
        );
        await Future.wait([getJeweleries(), getDashboardStats()]);
      } else {
        Get.snackbar(
          "Failed",
          data['message'] ?? "Could not add stock",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Connection error: $e",
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isAddingStock.value = false;
    }
  }
}
