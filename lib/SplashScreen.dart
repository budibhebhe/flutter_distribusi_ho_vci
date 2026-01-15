// ignore_for_file: prefer_const_constructors, file_names
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
//import 'package:vci_001_flutter/HomePage.dart';
//import 'package:vci_001_flutter/LoginPage.dart';
//import 'package:get/get.dart';


//void main() => runApp(MyApp());
// ignore: use_key_in_widget_constructors
class SplashScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _SplashScreen();
  }
}

class _SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}
class _SplashScreenState extends State<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Tunggu 2 detik dan periksa user_id
    Timer(
      Duration(seconds: 3),
      () async {
        String? userId = await getUserId();
       /* Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => userId != null ? HomePage() : LoginPage(),
          ),
        );*/
      
          Get.offNamed(userId != null ? '/HomePage' : '/LoginPage');

      },
    );
  }

  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

  @override
  Widget build(BuildContext context) {
    return Container(
  decoration: BoxDecoration(
    gradient: LinearGradient(
      colors: [Color(0xFF333333), Color(0xFF4A90E2)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
  ),
  child: Scaffold(
      backgroundColor: Colors.transparent,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
           Container(
              margin: EdgeInsets.only(bottom: 20.0),  
              child: Image.asset(
                'img/logo.png', // Sesuaikan path gambar Anda
                width: 150.0, // Sesuaikan lebar gambar
                height: 150.0, // Sesuaikan tinggi gambar
              ),
            ),
            SizedBox(height: 16.0),
            Container(
              margin: EdgeInsets.only(bottom: 30.0),
              child: Text(
                'PT Victoria Care Indonesia Tbk.',
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold, color: Color(0xFFf0D27f)),
              ),
            ),
            CircularProgressIndicator( color: Color(0xFFf0D27f)),
          ],
        ),
      ),
    ),);
  }
}
