import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/bottomnavigation.dart';
import 'package:ecommercee/itemsordered.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Review extends StatefulWidget {
  const Review({super.key});

  @override
  State<Review> createState() => _ReviewState();
}

class _ReviewState extends State<Review> {
  final fbAuth = FirebaseAuth.instance.currentUser;
  final shippingCost = 50.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          'Review',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('Shipping')
            .where('userId', isEqualTo: fbAuth?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No shipping details found.',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          final shippingData =
          snapshot.data!.docs.first.data();

          final fullName = shippingData['FullName'] ?? 'N/A';
          final phoneNumber = shippingData['PhoneNumber'] ?? 'N/A';
          final address = shippingData['Address'] ?? 'N/A';
          final city = shippingData['City'] ?? 'N/A';
          final postalCode = shippingData['PostalCode'] ?? 'N/A';

          return StreamBuilder(
            stream: FirebaseFirestore.instance
                .collection('Pending')
                .where('userId', isEqualTo: fbAuth!.uid)
                .snapshots(),
            builder: (context, cartSnapshot) {
              if (!cartSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final cartDocs = cartSnapshot.data!.docs;
              double subtotal = 0.0;

              for (var doc in cartDocs) {
                final data = doc.data();
                double price = (data['price'] ?? 0).toDouble();
                int quantity = (data['quantity'] ?? 1).toInt();
                subtotal += price * quantity;
              }

              double total = subtotal + shippingCost;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Shipping Details',
                      style: TextStyle(
                        color: Colors.tealAccent,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: Colors.grey[900],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRow('Full Name:', fullName),
                            _buildRow('Phone Number:', phoneNumber),
                            _buildRow('Address:', address),
                            _buildRow('City:', city),
                            _buildRow('Postal Code:', postalCode),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      'Order Info',
                      style: TextStyle(
                        color: Colors.tealAccent,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Card(
                      color: Colors.grey[900],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildRow('Subtotal:', '₹${subtotal.toStringAsFixed(2)}'),
                            _buildRow('Shipping Cost:', '₹${shippingCost.toStringAsFixed(2)}'),
                            const Divider(color: Colors.white54),
                            _buildRow('Total:', '₹${total.toStringAsFixed(2)}', bold: true),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const ItemsOrdered()),
                        );
                      },
                      child: Card(
                        color: Colors.grey[900],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Items', style: TextStyle(color: Colors.white)),
                              Icon(Icons.arrow_forward_ios_rounded, color: Colors.white),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.tealAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () async {
                          final userId = fbAuth!.uid;
                          final pendingItems = await FirebaseFirestore.instance
                              .collection('Pending')
                              .where('userId', isEqualTo: userId)
                              .get();

                          for (var item in pendingItems.docs) {
                            final data = item.data();
                            await FirebaseFirestore.instance.collection('Orders').add({
                              'UserId': userId,
                              'ProductName': data['name'],
                              'Price': data['price'],
                              'Quantity': data['quantity'],
                              'ImageUrl': data['imageurl'],
                              'OrderDate': DateTime.now(),
                              'ShippingRef': FirebaseFirestore.instance.collection('Shipping').doc(userId).path,
                              'PaymentRef': FirebaseFirestore.instance.collection('Payment').doc(userId).path,
                            });

                            await item.reference.delete();
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Order placed successfully!')),
                          );

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => const Bottomnavigation()),
                          );
                        },
                        child: const Text(
                          'Place Order',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              fontSize: 16,
            ),
          ),
          const Spacer(),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white,
                fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
