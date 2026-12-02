import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart'; // Imports your primaryColor and secondaryColor
import 'package:get/get.dart';

class Orders extends StatelessWidget {
  const Orders({super.key});

  // Combined list of current and past orders
  static const List allOrders = [
    // Current / Active Orders
    {
      "orderId": "#ORD-1092",
      "item": "Gold Luxury Watch",
      "price": "\$250.00",
      "status": "In Progress",
      "date": "Today, 2:30 PM",
    },
    {
      "orderId": "#ORD-1091",
      "item": "Diamond Ring",
      "price": "\$450.00",
      "status": "Out for Delivery",
      "date": "Yesterday, 10:15 AM",
    },
    // Past / Completed Orders
    {
      "orderId": "#ORD-1085",
      "item": "Silver Bracelet",
      "price": "\$120.00",
      "status": "Delivered",
      "date": "Oct 12, 2026",
    },
    {
      "orderId": "#ORD-1070",
      "item": "Pearl Necklace",
      "price": "\$180.00",
      "status": "Delivered",
      "date": "Sep 28, 2026",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Orders"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading:
            false, // Prevents back button on bottom navigation
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12.0),
        itemCount: allOrders.length,
        itemBuilder: (context, index) {
          final order = allOrders[index];
          final bool isDelivered = order["status"] == "Delivered";

          return Card(
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side: Order Info
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order["orderId"]!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order["item"]!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order["date"]!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),

                  // Right side: Price & Status Badge
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        order["price"]!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: secondaryColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          // Turns green if delivered, orange/amber if still active
                          color: isDelivered
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          order["status"]!,
                          style: TextStyle(
                            color: isDelivered
                                ? Colors.green
                                : Colors.orange[800],
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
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
    );
  }
}
