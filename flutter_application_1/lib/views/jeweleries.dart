import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/jewelerycontroller.dart';
import 'package:get/get.dart';

final Jewelerycontroller jeweleryController = Get.put(Jewelerycontroller());

class Jeweleries extends StatelessWidget {
  const Jeweleries({super.key});

  void _showAddStockDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final qtyController = TextEditingController();
    final imageController = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text("Add New Stock"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Item Name (e.g. Gold Ring)",
                ),
              ),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Price in KES (e.g. 5000)",
                ),
              ),
              TextField(
                controller: qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Quantity (e.g. 10)",
                ),
              ),
              TextField(
                controller: imageController,
                decoration: const InputDecoration(
                  labelText: "Image Filename (e.g. ring.jpg)",
                  helperText: "Place file in jeweleryimages folder",
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Cancel")),
          Obx(
            () => ElevatedButton(
              onPressed: jeweleryController.isAddingStock.value
                  ? null
                  : () {
                      final name = nameController.text.trim();
                      final price =
                          double.tryParse(priceController.text.trim()) ?? 0;
                      final qty = int.tryParse(qtyController.text.trim()) ?? -1;
                      final img = imageController.text.trim();

                      if (name.isEmpty || price <= 0 || qty < 0) {
                        Get.snackbar(
                          "Invalid Input",
                          "Enter valid name, price, and quantity",
                          snackPosition: SnackPosition.BOTTOM,
                        );
                        return;
                      }

                      jeweleryController.addStock(
                        name: name,
                        price: price,
                        quantity: qty,
                        imageFile: img,
                      );
                    },
              child: jeweleryController.isAddingStock.value
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text("Save"),
            ),
          ),
        ],
      ),
    );
  }

  void _showCheckoutSheet(BuildContext context) {
    Get.bottomSheet(
      isScrollControlled: true,
      Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Order Summary",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Divider(),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: jeweleryController.cart.length,
                    itemBuilder: (context, index) {
                      final cartItem = jeweleryController.cart[index];
                      final subtotal =
                          (cartItem['price'] as num).toDouble() *
                          (cartItem['quantity'] as int);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(cartItem['stock_name'].toString()),
                        subtitle: Text(
                          "KES ${cartItem['price']} x ${cartItem['quantity']}",
                        ),
                        trailing: Text(
                          "KES ${subtotal.toStringAsFixed(0)}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      );
                    },
                  ),
                ),
                const Divider(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total Amount:",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "KES ${jeweleryController.totalAmount.toStringAsFixed(0)}",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: jeweleryController.isCheckingOut.value
                        ? null
                        : () => jeweleryController.checkout(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber.shade700,
                      foregroundColor: Colors.black,
                    ),
                    child: jeweleryController.isCheckingOut.value
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            "Confirm & Place Order",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddStockDialog,
          backgroundColor: const Color(0xFF0A0E3F),
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text("Add Stock"),
        ),
        body: jeweleryController.isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                padding: const EdgeInsets.only(bottom: 140),
                itemCount: jeweleryController.Jeweleries.length,
                itemBuilder: (context, index) {
                  final item = jeweleryController.Jeweleries[index];
                  final imageFile = (item['stock_image'] ?? item['image'] ?? '')
                      .toString()
                      .trim();
                  final qtyInCart = jeweleryController.getItemCartQty(item);

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              "http://localhost/jewelerysales/jeweleryimages/$imageFile",
                              width: 75,
                              height: 75,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox(
                                    width: 75,
                                    height: 75,
                                    child: Icon(Icons.broken_image, size: 36),
                                  ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (item['stock_name'] ?? '').toString(),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text("KES ${item['stock_price'] ?? '0'}"),
                                Text(
                                  "In stock: ${item['stock_quantity'] ?? '0'}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          qtyInCart == 0
                              ? ElevatedButton.icon(
                                  onPressed: () =>
                                      jeweleryController.addToCart(item),
                                  icon: const Icon(
                                    Icons.add_shopping_cart,
                                    size: 18,
                                  ),
                                  label: const Text("Add"),
                                )
                              : Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => jeweleryController
                                          .decreaseFromCart(item),
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                      ),
                                    ),
                                    Text(
                                      "$qtyInCart",
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () =>
                                          jeweleryController.addToCart(item),
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                      ),
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),
                  );
                },
              ),
        bottomNavigationBar: jeweleryController.cart.isEmpty
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 8,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${jeweleryController.totalItems} item(s)",
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                        Text(
                          "KES ${jeweleryController.totalAmount.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showCheckoutSheet(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber.shade700,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.shopping_bag_outlined),
                      label: const Text(
                        "Checkout",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
