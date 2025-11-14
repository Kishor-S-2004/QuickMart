import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/payment/shipping.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'addtocart.dart';

class ProductDetails extends StatefulWidget {
  final String productName;
  final String productImage;
  final double? productPrice;
  final String? productDescription;

  const ProductDetails({
    super.key,
    required this.productName,
    required this.productImage,
    required this.productPrice,
    required this.productDescription,
  });

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  final user = FirebaseAuth.instance.currentUser?.uid;
  int quantity = 1;
  bool isFav = false;
  
  void showTopMessage(BuildContext context, String message) {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 50,
        left: 16,
        right: 16,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.check_circle_outline,color: Color(0xff21D4B4),),
                const SizedBox(width: 8,),
                Text(
                  message,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                TextButton(onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AddToCart(),));
                }, child: Text('See Cart',style: TextStyle(color: Color(0xff21D4B4)),))
              ],
            )
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);
    
    Future.delayed(const Duration(seconds: 4)).then((value) => overlayEntry.remove());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(widget.productName, style: const TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children:[ Container(
                height: 300,
                width: double.infinity,
                color: Colors.grey[900],
                child: widget.productImage.isNotEmpty
                    ? Image.network(widget.productImage, fit: BoxFit.cover)
                    : const Icon(Icons.broken_image, color: Colors.white, size: 80),
                
              ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: IconButton(
                    onPressed: () async{
                        setState(() {
                          isFav = !isFav;
                        });

                        await FirebaseFirestore.instance.collection('Favourites').doc().set(
                            {
                              'ProductName' : widget.productName,
                              'ProductImage' : widget.productImage,
                              'ProductPrice' : widget.productPrice,
                              'userId' : user
                            });
                    },
                    icon: Icon(isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.redAccent : Colors.redAccent,
                      size: 32,
                    ),
                  ),
                ),
              ]
            ),
            const SizedBox(height: 20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                widget.productName,
                style: const TextStyle(
                    color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Price: ₹${widget.productPrice?.toStringAsFixed(2) ?? '0.00'}',
                style: const TextStyle(color: Colors.white70, fontSize: 18),
              ),
            ),
            const SizedBox(height: 20),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                (widget.productDescription != null && widget.productDescription!.isNotEmpty)
                    ? widget.productDescription!
                    : 'No description available',
                style: const TextStyle(color: Colors.white60, fontSize: 16),
              ),
            ),
            const SizedBox(height: 20),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text(
                    'Quantity:',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[900],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (quantity > 1) {
                              setState(() {
                                quantity--;
                              });
                            }
                          },
                          icon: const Icon(Icons.remove, color: Colors.white),
                        ),
                        Text(
                          quantity.toString(),
                          style: const TextStyle(color: Colors.white, fontSize: 18),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              quantity++;
                            });
                          },
                          icon: const Icon(Icons.add, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff111111),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          side: const BorderSide(color: Color(0xff21D4B4), width: 2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async{
                        if (user != null) {
                          await FirebaseFirestore.instance.collection('Pending').doc().set({
                            'name': widget.productName,
                            'imageurl': widget.productImage,
                            'price': widget.productPrice,
                            'quantity': quantity,
                            'userId': user,
                          });

                          Navigator.push(context, MaterialPageRoute(
                            builder: (context) => Shipping(),));
                        }
                      },
                      child: const Text(
                        'Buy Now',
                        style: TextStyle(fontSize: 18, color: Color(0xff21D4B4)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff21D4B4),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        if (user != null) {
                          await FirebaseFirestore.instance.collection('Cart').doc().set({
                            'name': widget.productName,
                            'imageurl': widget.productImage,
                            'price': widget.productPrice,
                            'quantity': quantity,
                            'userId': user,
                          });
                          showTopMessage(context, 'The product has been added to your cart');
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('Add To Cart', style: TextStyle(fontSize: 18, color: Colors.white)),
                          SizedBox(width: 8),
                          Icon(Icons.shopping_cart, color: Colors.white),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
