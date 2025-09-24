import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:cyberfood/screens/home/home.dart';
import 'package:cyberfood/screens/profile/profile.dart';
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
    ProfileScreen(),
  ];
  int _selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: ConvexAppBar(
        items: [
          TabItem(icon: Icons.home, title : "Home"),
          TabItem(icon: Icons.food_bank_outlined, title : "Order"),
          TabItem(icon: Icons.list_alt, title : "History"),
          TabItem(icon: Icons.people_sharp, title : "User"),
        ],
        initialActiveIndex: 0,
        onTap: (int i) => setState(() => _selectedIndex = i),
      ),      
      body: pages[_selectedIndex],
    );

  }
}