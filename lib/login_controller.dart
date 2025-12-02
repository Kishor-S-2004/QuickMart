import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ecommercee/homescreen.dart';
import 'package:ecommercee/login.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

import 'bottomnavigation.dart';

class loginController extends GetxController{
  late final TextEditingController emails = TextEditingController();
  late final TextEditingController passwords = TextEditingController();
  late final TextEditingController name = TextEditingController();
  late final TextEditingController confirmpass = TextEditingController();

  final fb_auth = FirebaseAuth.instance;

  Future<void> login(String email,String password) async{
    try{
      await fb_auth.signInWithEmailAndPassword(email: email, password: password);
      Get.off(() => Bottomnavigation());

    }on FirebaseAuthException catch(e){
     Get.snackbar('', '$e');
    }
  }

  Future<void> register(String email,String password) async{
    try{
      UserCredential userCredential = await fb_auth.createUserWithEmailAndPassword(email: email, password: password);
      final userId = userCredential.user?.uid;
      await FirebaseFirestore.instance.collection('Users').doc(userId).set({
        'UserId' : userId,
        'Name' : name.text.trim(),
        'Email' : emails.text.trim(),
        'createdAt': FieldValue.serverTimestamp()
      });
      Get.off(()=>Login());
    }on FirebaseAuthException catch(e){
      Get.snackbar('', '${e.message}');
    }
  }
}