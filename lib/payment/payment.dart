import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/payment/review.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Payment extends StatefulWidget {
  const Payment({super.key});

  @override
  State<Payment> createState() => _PaymentState();
}

class _PaymentState extends State<Payment> {
  final TextEditingController _chname = TextEditingController();
  final TextEditingController _cardNumber = TextEditingController();
  final TextEditingController _expiryDate = TextEditingController();
  final TextEditingController _cvv = TextEditingController();
  final fb_auth = FirebaseAuth.instance.currentUser;

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 25.0, top: 20, bottom: 5),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            const TextSpan(
              text: ' *',
              style: TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _textField(TextEditingController controller, String hintText) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
              hintText: hintText,
              hintStyle: const TextStyle(color: Colors.white38),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13)
              )
          )
      ),
    );
  }

  Widget _container(String image){
    return Padding(
      padding: const EdgeInsets.only(left: 14.0),
      child: Container(
        width: 180,height: 70,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Color(0xff212322)
        ),
        child: Image.asset(image),
      ),
    );
  }

  Widget _saveButton() {
    return GestureDetector(
      onTap: () async {
        if(_chname.text.isEmpty || _cardNumber.text.isEmpty || _expiryDate.text.isEmpty || _cvv.text.isEmpty){
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please fill all fields')));
        }
        await FirebaseFirestore.instance.collection('Payment').add(
            {
              'userId':fb_auth?.uid,
              'CardHolderName' : _chname.text.trim(),
              'CardNumber' : _cardNumber.text.trim()
            });
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => Review(),));
      },
      child: Container(
        width: MediaQuery.of(context).size.width * 0.85,
        height: 50,
        margin: const EdgeInsets.symmetric(vertical: 30),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xff21D4B4), Color(0xff1AB29E)],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: const Color(0xff21D4B4).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'Save',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text('Payment Details',style: TextStyle(color: Colors.white),),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 30,),
          Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _container('assets/paypal.png'),
              _container('assets/gpay.png'),
            ],
          ),
          SizedBox(height: 30,),

          _label('Card Holder Name'),
          _textField(_chname, 'Enter Card Holder Name'),

          _label('Card Number'),
          _textField(_cardNumber, 'Enter Card Number'),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Expiration'),
                    _textField(_expiryDate, 'MM/YY'),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('CVV'),
                    _textField(_cvv, 'CVV'),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 40,),
          Center(child: _saveButton())
        ],
      ),
    );
  }
}
