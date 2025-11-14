import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/productdetails.dart';
import 'package:flutter/material.dart';

class Productscreen extends StatefulWidget {
  final String categoryName;
  final String subCategoryName;

  const Productscreen({
    super.key,
    required this.categoryName,
    required this.subCategoryName,
  });

  @override
  State<Productscreen> createState() => _ProductscreenState();
}

class _ProductscreenState extends State<Productscreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          widget.subCategoryName,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Products')
            .doc('Categories')
            .collection('CategoryNames')
            .doc(widget.categoryName)
            .collection('SubCategories')
            .doc(widget.subCategoryName)
            .collection('SubProducts')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data!.docs;

          if (products.isEmpty) {
            return const Center(
              child: Text('No products found', style: TextStyle(color: Colors.white)),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: products.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2 / 3,
            ),
            itemBuilder: (context, index) {
              final productData = products[index].data() as Map<String, dynamic>;
              final productName = productData['name'] ?? 'Unnamed';
              final productImage = productData['imageurl'] ?? '';
              final productPrice = productData['price'] ?? 0;
              final productDescription = productData['description'] ?? '';

              return GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => ProductDetails(productName: productName, productImage: productImage,productDescription: productDescription,productPrice: productPrice,),));
                },
                child: Card(
                  color: Colors.grey[900],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          child: productImage.isNotEmpty
                              ? Image.network(productImage, fit: BoxFit.cover)
                              : const Icon(Icons.broken_image, color: Colors.white),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(productName,
                                style: const TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                          Text('Price: ₹${productPrice.toString()}',
                          style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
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
