import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/colors.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        automaticallyImplyLeading:
            false, // Prevents back button on bottom navigation
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Header
            const Text(
              "Store Overview",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              "Summary of your sales and inventory performance.",
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Metrics Summary Grid (2x2)
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.4,
              children: [
                _buildMetricCard(
                  title: "Total Revenue",
                  value: "\Ksh40,850.00",
                  icon: Icons.attach_money,
                  accentColor: secondaryColor,
                ),
                _buildMetricCard(
                  title: "Total Orders",
                  value: "24",
                  icon: Icons.shopping_bag_outlined,
                  accentColor: primaryColor,
                ),
                _buildMetricCard(
                  title: "Items in Stock",
                  value: "18",
                  icon: Icons.inventory_2_outlined,
                  accentColor: Colors.blueGrey,
                ),
                _buildMetricCard(
                  title: "Pending Shipments",
                  value: "3",
                  icon: Icons.local_shipping_outlined,
                  accentColor: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Sales Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent Sales",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    "View All",
                    style: TextStyle(color: primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Recent Transactions List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              itemBuilder: (context, index) {
                final List recentSales = [
                  {
                    "item": "Gold Luxury Watch",
                    "price": "\$250.00",
                    "time": "2 hours ago",
                  },
                  {
                    "item": "Diamond Ring",
                    "price": "\$450.00",
                    "time": "Yesterday",
                  },
                  {
                    "item": "Silver Bracelet",
                    "price": "\$120.00",
                    "time": "2 days ago",
                  },
                  {
                    "item": "Pearl Necklace",
                    "price": "\$180.00",
                    "time": "3 days ago",
                  },
                ];
                final sale = recentSales[index];

                return Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: primaryColor.withOpacity(0.08),
                      child: Icon(
                        Icons.shopping_cart,
                        color: primaryColor,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      sale["item"]!,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      sale["time"]!,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    trailing: Text(
                      sale["price"]!,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: secondaryColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // Helper widget to keep the metric cards clean and reusable
  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color accentColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: accentColor, size: 22),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
