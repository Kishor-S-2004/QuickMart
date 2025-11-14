import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/addtocart.dart';
import 'package:ecommercee/categoryscreen.dart';
import 'package:ecommercee/productdetails.dart';
import 'package:ecommercee/productscreen.dart';
import 'package:ecommercee/slide/homeslide.dart';
import 'package:flutter/material.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final Map<String, String> categoryImage = {
    'Electronics': 'assets/electronics.png',
    'Fashion': 'assets/fashion.png',
    'Groceries': 'assets/homedecor.png',
    'Sports': 'assets/health.png',
  };

  TextEditingController _searchController = TextEditingController();
  String _searchText = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
        title: Image.asset('assets/quickmart.png', scale: 2.5),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search products...',
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: Colors.grey[900],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchText = value.toLowerCase();
                });
              },
            ),
          ),
        ),
        actions: [Padding(
          padding: const EdgeInsets.only(right: 18.0),
          child: GestureDetector(onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (context) => AddToCart(),));
          },child: Icon(Icons.shopping_cart,color: Colors.white,)),
        )],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Products')
            .doc('Categories')
            .collection('CategoryNames')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final categories = snapshot.data!.docs;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                const HomeSlider(),
                const SizedBox(height: 20),

                // 🔹 Categories
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Categories',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('See All', style: TextStyle(color: Color(0xff21D4B4))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                GridView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.85,
                  ),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final categoryDoc = categories[index];
                    final categoryName = categoryDoc.id;
                    final imagePath = categoryImage[categoryName] ?? 'assets/default.png';

                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Category(categoryName: categoryName),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          border: Border.all(color: Colors.white24),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(imagePath, height: 35, width: 35, fit: BoxFit.contain),
                            const SizedBox(height: 10),
                            Text(categoryName, style: const TextStyle(color: Colors.white, fontSize: 12)),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),
                const Padding(
                  padding: EdgeInsets.only(left: 18.0),
                  child: Text(
                    'Latest Products',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
                  ),
                ),
                const SizedBox(height: 10),

                FutureBuilder<List<DocumentSnapshot>>(
                  key: ValueKey(_searchText),
                  future: _fetchAllProducts(categories),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                    final products = snapshot.data!;
                    if (products.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('No Products Found', style: TextStyle(color: Colors.white)),
                      );
                    }

                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(8),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 3 / 2,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];
                        final imageUrl = product['imageurl'] ?? '';
                        final productName = product['name'] ?? '';
                        final productDescription = product['description'] ?? '';
                        final productPrice = product['price'] ?? 0;

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductDetails(
                                  productName: productName,
                                  productImage: imageUrl,
                                  productDescription: productDescription,
                                  productPrice: productPrice,
                                ),
                              ),
                            );
                          },
                          child: GridTile(
                            footer: Container(
                              color: Colors.black54,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.all(5),
                              child: Text(
                                productName,
                                style: const TextStyle(color: Colors.white),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.grey[900],
                                borderRadius: BorderRadius.circular(12),
                                image: imageUrl.isNotEmpty
                                    ? DecorationImage(
                                  image: NetworkImage(imageUrl),
                                  fit: BoxFit.cover,
                                )
                                    : null,
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<List<DocumentSnapshot>> _fetchAllProducts(List<DocumentSnapshot> categories) async {
    List<DocumentSnapshot> allProducts = [];

    for (var category in categories) {
      final categoryName = category.id;

      final subCategoriesSnapshot = await FirebaseFirestore.instance
          .collection('Products')
          .doc('Categories')
          .collection('CategoryNames')
          .doc(categoryName)
          .collection('SubCategories')
          .get();

      for (var subCategoryDoc in subCategoriesSnapshot.docs) {
        final subCategoryName = subCategoryDoc.id;

        final productsSnapshot = await FirebaseFirestore.instance
            .collection('Products')
            .doc('Categories')
            .collection('CategoryNames')
            .doc(categoryName)
            .collection('SubCategories')
            .doc(subCategoryName)
            .collection('SubProducts')
            .get();

        allProducts.addAll(productsSnapshot.docs);
      }
    }

    if (_searchText.isNotEmpty) {
      allProducts = allProducts.where((product) {
        final name = product['name']?.toString().toLowerCase() ?? '';
        return name.contains(_searchText);
      }).toList();
    }

    return allProducts;
  }
}
