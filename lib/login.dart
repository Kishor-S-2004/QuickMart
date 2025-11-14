import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/bottomnavigation.dart';
import 'package:ecommercee/homescreen.dart';
import 'package:ecommercee/register.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'forgotpass.dart';
import 'login.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  late final TextEditingController _email = TextEditingController();
  late final TextEditingController _password = TextEditingController();
  final fb_auth = FirebaseAuth.instance;

  Future<void> login(String email,String password) async{
    try{
      await fb_auth.signInWithEmailAndPassword(email: email, password: password);

      Navigator.push(context, MaterialPageRoute(builder: (context) => Bottomnavigation(),));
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
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/quickmart.png')
            ],
          ),
          SizedBox(height: 60,),
          text('Welcome Back!', FontWeight.bold, 20,Colors.white),
          SizedBox(height: 10,),
          text('Enter your details below', FontWeight.bold, 12,Color(0xffDBDBDB)),
          SizedBox(height: 40,),
          _textfield('Email',_email),
          SizedBox(height: 15,),
          _textfield('Password',_password),
          Row(mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () {
                 Navigator.push(context, MaterialPageRoute(builder:(context) =>  ForgotPass(),));
              }, child: Text('Forgot Password?',style: TextStyle(color: Color(0xff21D4B4)),)),
            ],
          ),
          SizedBox(height: 20,),
          Padding(
            padding: const EdgeInsets.only(left: 15.0,right: 15),
            child: GestureDetector(
              onTap: () async{
                final email = _email.text.trim();
                final password = _password.text.trim();
                if(email.isEmpty || password.isEmpty ){
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fill all fields first')));
                  return;
                }
                else{
                  login(email, password);
                }
              },
              child: Container(
                width: double.maxFinite,
                height: 50,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Color(0xff21D4B4)
                ),
                child: Center(child: Text('Sign In',style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16),)),
              ),
            ),
          ),
          SizedBox(height: 25,),
          Row(mainAxisAlignment: MainAxisAlignment.center,
            children: [
              text("Don't have an account?",FontWeight.w100, 15, Colors.grey),
              GestureDetector(onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => Register(),));
              },child: text("Sign Up",FontWeight.w100, 15, Colors.white)),
            ],
          )
        ],
      ),
    );
  }
}
