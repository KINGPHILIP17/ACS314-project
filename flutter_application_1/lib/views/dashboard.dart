import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/jewelerycontroller.dart';
import 'package:get/get.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Jewelerycontroller controller = Get.put(Jewelerycontroller());

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Sales Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF0A0E3F),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => controller.getDashboardStats(),
          ),
        ],
      ),
      body: Obx(() {
        final stats = controller.dashboardStats;
        return RefreshIndicator(
          onRefresh: controller.getDashboardStats,
          child: ListView(
            padding: const EdgeInsets.all(14),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.35,
                children: [
                  _statCard(
                    "Total Revenue",
                    "KES ${stats['total_revenue'] ?? 0}",
                    Icons.payments_outlined,
                    Colors.green,
                  ),
                  _statCard(
                    "Total Orders",
                    "${stats['total_orders'] ?? 0}",
                    Icons.shopping_bag_outlined,
                    Colors.amber.shade800,
                  ),
                  _statCard(
                    "Stock Units",
                    "${stats['total_stock_units'] ?? 0}",
                    Icons.inventory_2_outlined,
                    Colors.blue,
                  ),
                  _statCard(
                    "Low Stock Items",
                    "${stats['low_stock_count'] ?? 0}",
                    Icons.warning_amber_rounded,
                    Colors.red,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                "Recent Orders",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (controller.recentOrders.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text("No recent orders recorded")),
                )
              else
                ...controller.recentOrders.map(
                  (o) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFF0A0E3F),
                        child: Icon(Icons.receipt_long, color: Colors.white),
                      ),
                      title: Text("Order #${o['order_id']}"),
                      subtitle: Text("${o['order_date']} • Sold"),
                      trailing: Text(
                        "KES ${o['total_amount']}",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
