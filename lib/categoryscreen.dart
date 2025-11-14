import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/productscreen.dart';
import 'package:flutter/material.dart';

class Category extends StatefulWidget {
  final String categoryName;
  const Category({super.key, required this.categoryName});

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: Colors.black,
        title: Text(widget.categoryName, style: const TextStyle(color: Colors.white)),
      ),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('Products')
            .doc('Categories')
            .collection('CategoryNames')
            .doc(widget.categoryName)
            .collection('SubCategories')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final subCategories = snapshot.data!.docs;

          return GridView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: subCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 3 / 4,
            ),
            itemBuilder: (context, index) {
              final subCategoryDoc = subCategories[index];
              final subCategoryName = subCategoryDoc.id;

              return FutureBuilder(
                future: FirebaseFirestore.instance
                    .collection('Products')
                    .doc('Categories')
                    .collection('CategoryNames')
                    .doc(widget.categoryName)
                    .collection('SubCategories')
                    .doc(subCategoryName)
                    .collection('SubProducts')
                    .limit(1)
                    .get(),
                builder: (context, subSnapshot) {
                  if (!subSnapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  String imageUrl = '';
                  if (subSnapshot.data!.docs.isNotEmpty) {
                    imageUrl = subSnapshot.data!.docs.first['imageurl'] ?? '';
                  }

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => Productscreen(
                            categoryName: widget.categoryName,
                            subCategoryName: subCategoryName,
                          ),
                        ),
                      );
                    },
                    child: Card(
                      color: Colors.grey[900],
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                              child: imageUrl.isNotEmpty
                                  ? Image.network(
                                imageUrl,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.broken_image, color: Colors.white),
                              )
                                  : Container(
                                color: Colors.grey[800],
                                child: const Icon(Icons.image, color: Colors.white),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8.0),
                            alignment: Alignment.center,
                            child: Text(
                              subCategoryName,
                              style: const TextStyle(color: Colors.white, fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
