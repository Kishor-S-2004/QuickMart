import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/payment/shipping.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AddToCart extends StatefulWidget {
  const AddToCart({super.key});

  @override
  State<AddToCart> createState() => _AddToCartState();
}

class _AddToCartState extends State<AddToCart> {
  final user = FirebaseAuth.instance.currentUser;
  final Map<String, bool> selectedItems = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Cart', style: TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('Cart')
            .where('userId', isEqualTo: user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final products = snapshot.data!.docs;

          if (products.isEmpty) {
            return const Center(
              child: Text(
                'Your cart is empty',
                style: TextStyle(color: Colors.white70, fontSize: 18),
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final productId = product.id;
                    final productName = product['name'];
                    final productImage = product['imageurl'];
                    final productPrice = product['price'] ?? 0.0;
                    final productQuantity = product['quantity'];

                    if (!selectedItems.containsKey(productId)) {
                      selectedItems[productId] = false;
                    }

                    return Card(
                      color: Colors.grey[900],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Checkbox(
                              value: selectedItems[productId],
                              onChanged: (value) {
                                setState(() {
                                  selectedItems[productId] = value ?? false;
                                });
                              },
                              activeColor: Colors.tealAccent,
                              checkColor: Colors.black,
                            ),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                productImage,
                                width: 70,
                                height: 70,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    productName,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '\$${productPrice.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 16),
                                  ),
                                  Text(
                                    'Quantity: $productQuantity',
                                    style: const TextStyle(
                                        color: Colors.white70, fontSize: 16),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete,
                                  color: Colors.redAccent),
                              onPressed: () async {
                                await FirebaseFirestore.instance
                                    .collection('Cart')
                                    .doc(productId)
                                    .delete();
                                setState(() {
                                  selectedItems.remove(productId);
                                });
                              },
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.tealAccent,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () async {
                    final selectedDocs = products.where(
                            (product) => selectedItems[product.id] == true);

                    if (selectedDocs.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Please select items to buy!'),
                        ),
                      );
                      return;
                    }

                    for (var product in selectedDocs) {
                      await FirebaseFirestore.instance
                          .collection('Pending')
                          .add({
                        'name': product['name'],
                        'price': product['price'],
                        'quantity': product['quantity'],
                        'userId': user?.uid,
                        'imageurl': product['imageurl'],
                        'timestamp': FieldValue.serverTimestamp(),
                      });

                      await product.reference.delete();
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const Shipping()),
                    );

                  },
                  child: const Text(
                    'Buy Selected Items',
                    style: TextStyle(color: Colors.black, fontSize: 18),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
