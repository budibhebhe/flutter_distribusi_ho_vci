import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
//import 'package:vci_001_flutter/SplashScreen.dart';
import 'package:vci_001_flutter/Constants.dart'; 


import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:get/get.dart';
// Sesuaikan path dengan struktur proyek Anda
class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController _usernameController = TextEditingController();
  TextEditingController _passwordController = TextEditingController();
  String notif = '';
  bool _isPasswordVisible = false; 

  late FirebaseMessaging messaging;

  @override
  void initState() {
    super.initState();
   // initFirebase();
  }

 
Future<String?> initFirebase() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  String? fcmToken = await messaging.getToken();
  return fcmToken;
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
  child:Scaffold(
     // backgroundColor: Color(0xFF333333),
       backgroundColor: Colors.transparent,
      body:  SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 100.0), // Adjust vertical padding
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
            TextField(
              controller: _usernameController,
              style: TextStyle(color: Color(0xFF333333)),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Username',
              /*  icon: Icon(Icons.person, color: Color(0xFFf0D27f)),*/
                labelStyle: TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFFf0D27f)),
                ),
              ),
            ),
            SizedBox(height: 16.0),
            TextField(
            controller: _passwordController,
            obscureText: !_isPasswordVisible, // Menyembunyikan atau menampilkan teks
            style: TextStyle(color: Color(0xFF333333)),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              hintText: 'Password',
              labelStyle: TextStyle(color: Colors.grey),
              enabledBorder: OutlineInputBorder(
                 borderSide: BorderSide(color: Colors.grey),
              ),
                focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Color(0xFFf0D27f)), // Warna border saat aktif
              ),
              // Tambahkan ikon mata untuk menampilkan atau menyembunyikan kata sandi
              suffixIcon: GestureDetector(
                onTap: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible; // Toggle mode password terlihat
                  });
                },
                child: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
            SizedBox(height: 32.0),
            ElevatedButton(
              onPressed: () {
                _sendDataToServer(context); // Mengirim context ke fungsi
              },
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(Color(0xFFf0D27f)),
                minimumSize: MaterialStateProperty.all<Size>(Size(300.0, 50.0)),
              ),
              child: Text(
                'Login',
                style: TextStyle(fontSize: 18.0, color: Color(0xFF333333)),
              ),
            ),
            Container(
              margin: EdgeInsets.only(top: 20.0),
              child: Text(
                'powered by IT VICI',
                style: TextStyle(fontSize: 12.0, fontWeight: FontWeight.bold, color: Color(0xFFf0D27f)),
              ),
            ),
          ],
        ),
      ),
    ),);
  }

  // ...

 Future<void> _sendDataToServer(BuildContext context) async {
  final String username = _usernameController.text;
  final String password = _passwordController.text;
  try {
    final response = await http.post(
      Uri.parse(linkLogin),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json'
      },
      body: json.encode({
        'user': username,
        'password': password,
        'vci': token,
        'ntf': await initFirebase(),
        'versi':'VICI 1.0.1'
      }),
    );

    if (response.statusCode == 200) {
     final Map<String, dynamic> jsonResponse = json.decode(response.body);
      _showResponseAlert(context, jsonResponse);

     if (jsonResponse['status'] == 'Berhasil') {
  final prefs = await SharedPreferences.getInstance();
  prefs.setString("user_id", jsonResponse['usid'].toString());
   prefs.setString("username", jsonResponse['nama'].toString());
    prefs.setString("level", jsonResponse['level'].toString());
     prefs.setString("tn", jsonResponse['tn'].toString());
 /* Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (context) => SplashScreen(),
    ),
  );*/
       Get.offAllNamed('/SplashScreen');

}
    } else {
      print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
    }
  } catch (error) {
    print('Error: $error');

  }
}


  void _showResponseAlert(BuildContext context, Map<String, dynamic> jsonResponse) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Response Alert'),
          content: Text(jsonResponse['status']),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
