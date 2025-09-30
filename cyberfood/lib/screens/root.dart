import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:cyberfood/screens/home/home.dart';
import 'package:cyberfood/screens/profile/profile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  static const pages = [
    HomeScreen(),
    HomeScreen(),
    HomeScreen(),
    ProfileScreen()
  ];
  
  int _selectedIndex = 0;

  String _token = "";

  Future<void> saveTokenToDatabase(String token) async {
    String? userId = FirebaseAuth.instance.currentUser?.uid;
    await FirebaseFirestore.instance
      .collection('users')
      .doc(userId)
      .set({ 'tokens': FieldValue.arrayUnion([token]) });
  }
  
  Future<void> setupToken() async {
    String? token = await FirebaseMessaging.instance.getToken();
    await saveTokenToDatabase(token!);
    FirebaseMessaging.instance.onTokenRefresh.listen(saveTokenToDatabase);
  }

  _RootScreenState(){
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (user == null) {
        print('111User is currently signed out!');
      } else {
        setupToken();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: ConvexAppBar(
        items: [
          TabItem(icon: Icons.home, title: "Home"),
          TabItem(icon: Icons.food_bank_outlined, title: "Order"),
          TabItem(icon: Icons.list_alt, title: "History"),
          TabItem(icon: Icons.people_sharp, title: "User"),
        ],
        initialActiveIndex: 0,
        onTap: (int i) => setState(() => _selectedIndex = i),
      ),
      body: pages[_selectedIndex],
    );
  }
}
