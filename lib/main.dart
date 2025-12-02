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
      apiKey: "Insert your own API KEY",
      appId: 'Insert your own APP_ID',
      messagingSenderId: 'Insert your own MSG_ID',
      projectId: "Insert your own PROJECT_ID",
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
