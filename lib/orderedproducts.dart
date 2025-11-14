import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
class Orderedproducts extends StatefulWidget {
  const Orderedproducts({super.key});

  @override
  State<Orderedproducts> createState() => _OrderedproductsState();
}

class _OrderedproductsState extends State<Orderedproducts> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'My Orders',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('Orders').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final orders = snapshot.data!.docs;

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                'No orders found.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              final productName = order['ProductName'] ?? 'Unknown';
              final imageUrl = order['ImageUrl'] ?? '';
              final price = (order['Price'] ?? 0).toDouble();
              final quantity = order['Quantity'] ?? 1;
              final timestamp = order['OrderDate'] as Timestamp?;
              final orderDate = timestamp != null ? timestamp.toDate() : null;

              return Card(
                color: Colors.grey[900],
                margin:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                      imageUrl,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                    )
                        : const Icon(Icons.image, color: Colors.white),
                  ),
                  title: Text(
                    productName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quantity: $quantity',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        'Price: ₹${price.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text(
                        'Order Date: ${orderDate != null ? "${orderDate.day}-${orderDate.month}-${orderDate.year} ${orderDate.hour}:${orderDate.minute}" : "Unknown"}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
