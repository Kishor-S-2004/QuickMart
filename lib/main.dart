import 'package:ecommercee/bottomnavigation.dart';
import 'package:ecommercee/homescreen.dart';
import 'package:ecommercee/payment/payment.dart';
import 'package:ecommercee/payment/shipping.dart';
import 'package:ecommercee/register.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyDOPB7O_dLTeKtCCNXWXL8X73atCyP2UE0",
      appId: '1:546930507923:android:2d4ac6793a519649410d66',
      messagingSenderId: '546930507923',
      projectId: "mynotes-7382231",
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: Login(), debugShowCheckedModeBanner: false);
  }
}
