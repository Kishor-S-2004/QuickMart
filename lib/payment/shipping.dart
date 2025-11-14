import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/payment/payment.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Shipping extends StatefulWidget {
  const Shipping({super.key});

  @override
  State<Shipping> createState() => _ShippingState();
}

class _ShippingState extends State<Shipping> {
  final TextEditingController _fullname = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _postalCode = TextEditingController();

  final user = FirebaseAuth.instance.currentUser;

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
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)),
        ),
      ),
    );
  }

  Widget _saveButton() {
    return GestureDetector(
      onTap: () async {
        if (user == null) return;
        if (_fullname.text.isEmpty ||
            _phone.text.isEmpty ||
            _address.text.isEmpty ||
            _city.text.isEmpty ||
            _postalCode.text.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please fill all fields'),
              backgroundColor: Colors.redAccent,
            ),
          );
          return;
        }

        await FirebaseFirestore.instance.collection('Shipping').add({
          'userId': user?.uid,
          'FullName': _fullname.text.trim(),
          'PhoneNumber': _phone.text.trim(),
          'Address': _address.text.trim(),
          'City': _city.text.trim(),
          'PostalCode': _postalCode.text.trim(),
          'Timestamp': FieldValue.serverTimestamp(),
        });

        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => Payment()));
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
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Shipping Details',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('Shipping')
            .where('userId', isEqualTo: user?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          // Get the first shipping document for this user
          final shippingDocs = snapshot.data!.docs;
          Map<String, dynamic>? shippingData;
          if (shippingDocs.isNotEmpty) {
            shippingData = shippingDocs.first.data() as Map<String, dynamic>;

            // Prefill the form
            _fullname.text = shippingData['FullName'] ?? '';
            _phone.text = shippingData['PhoneNumber'] ?? '';
            _address.text = shippingData['Address'] ?? '';
            _city.text = shippingData['City'] ?? '';
            _postalCode.text = shippingData['PostalCode'] ?? '';
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 30, top: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _label('Full Name'),
                _textField(_fullname, 'Enter your full name'),
                _label('Phone Number'),
                _textField(_phone, 'Enter your phone number'),
                _label('Address'),
                _textField(_address, 'Enter your address'),
                _label('City'),
                _textField(_city, 'Enter your city'),
                _label('Postal Code'),
                _textField(_postalCode, 'Enter your postal code'),
                Center(child: _saveButton()),

                // --- Container showing shipping details dynamically ---
                if (shippingData != null) ...[
                  SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xff1A1A1A),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Shipping Summary:',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Full Name: ${shippingData['FullName'] ?? ''}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          'Phone: ${shippingData['PhoneNumber'] ?? ''}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          'Address: ${shippingData['Address'] ?? ''}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          'City: ${shippingData['City'] ?? ''}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        Text(
                          'Postal Code: ${shippingData['PostalCode'] ?? ''}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
