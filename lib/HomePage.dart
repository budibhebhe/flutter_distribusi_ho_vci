import 'package:flutter/material.dart';
import 'package:vci_001_flutter/tabs/tab1.dart';
import 'package:vci_001_flutter/tabs/tab3.dart';
import 'package:vci_001_flutter/SplashScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late SharedPreferences prefs; // Deklarasikan prefs di dalam class

  @override
  void initState() {
    super.initState();
    _initializePrefs(); // Panggil fungsi untuk inisialisasi SharedPreferences
  }

  // Fungsi untuk inisialisasi SharedPreferences
  void _initializePrefs() async {
    prefs = await SharedPreferences.getInstance();
  }

  int _currentIndex = 0;
  final List<Widget> _tabs = [
    Tab1(),
    Tab3(),
    Tab3(),
  ];

  // Fungsi untuk refresh data
  Future<void> _refreshData() async {
    setState(() {
         Get.offAllNamed('/SplashScreen');
      print('Data refreshed');
    });
  }

  @override
 Widget build(BuildContext context) {
  return Scaffold(
    body: _tabs[_currentIndex],
    bottomNavigationBar: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
           colors: [Color(0xFF333333), Color(0xFF4A90E2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed, // Mencegah perubahan warna otomatis
        backgroundColor: Colors.transparent, // Wajib transparan agar gradient terlihat
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });

          if (index == 2) {
            _handleLogout();
          } else if (index == 1) {
            _refreshData();
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_filled, size: 28.0),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.refresh, size: 28.0),
            label: 'Refresh',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout_outlined, size: 28.0),
            label: 'Logout',
          ),
        ],
        selectedItemColor: Colors.white, // Warna ikon & teks saat aktif
        unselectedItemColor: Colors.white70, // Warna ikon & teks saat tidak aktif
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.bold), // Bold teks aktif
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w400), // Normal teks tidak aktif
      ),
    ),
  );
}


  void _handleLogout() {
    prefs.clear();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SplashScreen(),
      ),
    );
  }
}
