import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
//import 'package:vci_001_flutter/LoginPage.dart';

import 'package:get/get.dart';

class LogoutPage {
  static FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  static Future<void> logout(BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.clear(); // Hapus semua data di SharedPreferences

    try {
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _firebaseMessaging.deleteToken(); // Hapus token FCM
        print('Token FCM berhasil dihapus');
      }
    } catch (error) {
      print('Gagal menghapus token FCM: $error');
    }

    // Arahkan pengguna ke halaman login
   /* Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => LoginPage(),
      ),
    );
    */
     Get.offNamed('/LoginPage');
  }
}

// Contoh penggunaan di dalam widget
class SomeWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Some Widget'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            // Panggil fungsi logout saat tombol ditekan
            await LogoutPage.logout(context);
          },
          child: Text('Logout'),
        ),
      ),
    );
  }
}
