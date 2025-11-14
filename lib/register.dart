import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'login.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  late final TextEditingController _name = TextEditingController();
  late final TextEditingController _email = TextEditingController();
  late final TextEditingController _password = TextEditingController();
  late final TextEditingController _confirmpassword = TextEditingController();
  final fb_auth = FirebaseAuth.instance;

  Future<void> register(String email,String password) async{
   try{
     UserCredential userCredential = await fb_auth.createUserWithEmailAndPassword(email: email, password: password);
     final userId = userCredential.user?.uid;
     await FirebaseFirestore.instance.collection('Users').doc(userId).set({
       'UserId' : userId,
       'Name' : _name.text.trim(),
       'Email' : _email.text.trim(),
       'createdAt': FieldValue.serverTimestamp()
     });
     Navigator.push(context, MaterialPageRoute(builder: (context) => Login(),));
   }on FirebaseAuthException catch(e){
     ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
   }
  }

  Widget text(String text,FontWeight fW,double fS,Color color){
    return Text(text,style:TextStyle(fontWeight: fW,fontSize: fS,color: color),);
  }
  
  Widget _textfield(String hintText,TextEditingController controller){
    return Padding(
      padding: const EdgeInsets.only(left: 15.0,right: 15),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          fillColor: Color(0xff232323),
          filled: true,
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.transparent),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.transparent),
            ),
          hintText: hintText,
          hintStyle: TextStyle(color: Colors.white),
          prefixIcon: Icon(Icons.remove_red_eye_outlined)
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
        leading: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Container(
            decoration: BoxDecoration(border: Border.all(color: Colors.white),borderRadius: BorderRadius.circular(12)), child: Icon(Icons.keyboard_arrow_left_sharp,color: Colors.white,)),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 20,),
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: [
            Image.asset('assets/quickmart.png')
            ],
          ),
          SizedBox(height: 60,),
          text('Get Started', FontWeight.bold, 20,Colors.white),
          SizedBox(height: 10,),
          text('Enter your details below', FontWeight.bold, 12,Color(0xffDBDBDB)),
          SizedBox(height: 40,),
          _textfield('Full Name',_name),
          SizedBox(height: 15,),
          _textfield('Email',_email),
          SizedBox(height: 15,),
          _textfield('Password',_password),
          SizedBox(height: 15,),
          _textfield('Confirm Password',_confirmpassword),
          SizedBox(height: 25,),
          Padding(
            padding: const EdgeInsets.only(left: 15.0,right: 15),
            child: GestureDetector(
              onTap: () async{
                final email = _email.text.trim();
                final password = _password.text.trim();
                final confirmpass = _confirmpassword.text.trim();
                if(email.isEmpty || password.isEmpty || confirmpass.isEmpty){
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fill all fields first')));
                  return;
                }if(password != confirmpass){
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Password Doesn't match")));
                }
                else{
                  register(email, password);
                }
              },
              child: Container(
                width: double.maxFinite,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: Color(0xff21D4B4)
                ),
                child: Center(child: Text('Sign Up',style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),)),
              ),
            ),
          ),
          SizedBox(height: 25,),
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              text("Already have an account?",FontWeight.w100, 15, Colors.grey),
              GestureDetector(onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => Login(),));
              },child: text("Sign In",FontWeight.w100, 15, Colors.white)),
            ],
          )
        ],
      ),
    );
  }
}
