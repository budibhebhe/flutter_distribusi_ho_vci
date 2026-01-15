import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart'; 
//import 'package:vci_001_flutter/faktur/otorisasi_faktur.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vci_001_flutter/SplashScreen.dart';
//import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';


class Tab1 extends StatefulWidget {
  const Tab1({Key? key});
  
  @override
  _Tab1State createState() => _Tab1State();
}

class _Tab1State extends State<Tab1> {
  bool isLoading = true;
  late SharedPreferences prefs; 
  String responseData = ''; 
  late String versi = '0'; 
   // List<String> menu = ['1', '2', '3', '4'];
      List<dynamic> menu = [];
        late FirebaseMessaging messaging;

  @override
  void initState() {
  super.initState();
  myFunction(context);
    _initializePrefs();
  }

  
  Future<String?> initFirebase() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  FirebaseMessaging messaging = FirebaseMessaging.instance;
  String? fcmToken = await messaging.getToken();
  return fcmToken;
}



  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

  Future<String?> getUserName() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("username");
  }

  Future<String?> getUserLevel() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("level");
  }

   Future<String?> getTn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("tn");
  }

   void _initializePrefs() async {
    prefs = await SharedPreferences.getInstance();
  }
  void _handleLogout() {
    prefs.clear();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SplashScreen(),
      ),
    );
  }
  void _showResponseAlert(BuildContext contex) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Response Alert'),
          content: Text('User di gunakan di device lain mohon login ulang'),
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





  Future<void> myFunction(BuildContext context) async {
 //final String flutterDownloadUrl = "https://drive.google.com/file/d/1QJB-m16YOo6TcqlpYfT2vB_5dWqyWTY1/view?usp=sharing";


  try {
    final response = await http.post(
      Uri.parse(linkPermission),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json'
      },
      body: json.encode({
        'user': await getUserId(),
        'platform': 'flutter',
        'token': 'it_vci_bdi_1_001',
        'versi': 'VICI 1.0.9',
        'ntf': await initFirebase(),
        'perubahan': 1,
        'uberprufen': await getTn(),
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
//print(jsonResponse);
      if (jsonResponse['status'] == '1') {
           // setState(() {isLoading = false;});   

            
          setState(() {
            menu.addAll(jsonResponse['permission']);
                  isLoading = false; 
          });
          
      } 
     else if (jsonResponse['status'] == '2') {
            setState(() {
                 menu.addAll(jsonResponse['permission']);
            isLoading = false;
            versi='2';
            
            });
     showDownloadSnackbar(context,jsonResponse['link']);

     //installApk(jsonResponse['link']);
    



        
      }
      else if (jsonResponse['status'] == '3')
     {    _showResponseAlert(context);
        _handleLogout();
        setState(() {isLoading = false;});
      }

      else {
        _handleLogout();
        print('Status: ${jsonResponse['status']}');
        setState(() {isLoading = false;});
      }
    } else {
      print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
     setState(() {isLoading = false;});
    }
  } catch (error) {
    print('Error: $error');
    setState(() {isLoading = false;});
  }
}


 void showDownloadSnackbar(BuildContext context,String value) {
    final snackBar = SnackBar(
      content: Text('click download to update'),
      duration: Duration(seconds: 1000), // Sesuaikan dengan durasi yang diinginkan
      action: SnackBarAction(
        label: 'Download',
        onPressed: () {
          // Tindakan ketika tombol download ditekan
          // Misalnya, arahkan ke tautan download
          // Navigator.pushReplacementNamed(context, '/download');
           // Get.offNamed('/HomePage');

           ScaffoldMessenger.of(context).hideCurrentSnackBar();
         launch(value);
      //    installApk(value);

        },
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }




  @override
  Widget build(BuildContext context) {
    return  Scaffold(
        backgroundColor: Colors.white10,
  body:RefreshIndicator(
        onRefresh: () async {
          setState(() {
            isLoading = true;
            menu = [];
          });
          await myFunction(context);
        },
        child: isLoading
          ? Center(
              child: CircularProgressIndicator(), // Tampilkan loading jika masih memuat data
            )
          :SingleChildScrollView(
      
      child: Column(
        children: <Widget>[
          // Header
          
       Container(
  width: double.infinity,
  padding: const EdgeInsets.all(16.0),
  decoration: BoxDecoration(
    color: Color(0xFF333333),
    borderRadius: BorderRadius.only(
      bottomLeft: Radius.circular(30.0),
      bottomRight: Radius.circular(30.0),
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black26,
        offset: Offset(0, 4),
        blurRadius: 10.0,
      ),
    ],
  ),
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      Container(
        margin: EdgeInsets.only(bottom: 20.0, top: 40.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(75.0),
          child: Image.asset(
            'img/logo.png',
            width: 150.0,
            height: 150.0,
            fit: BoxFit.cover,
          ),
        ),
      ),
      // Teks di bawah logo
      Padding(
        padding: EdgeInsets.only(top: 12.0),
        child: FutureBuilder<String?>(
          future: getUserName(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFf0D27f)),
              );
            } else if (snapshot.hasData) {
              return Text(
                snapshot.data ?? '',
                style: TextStyle(
                  fontSize: 22.0,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFf0D27f),
                ),
              );
            } else {
              return Text(
                'Loading...',
                style: TextStyle(
                  fontSize: 18.0,
                  color: Color(0xFFf0D27f),
                ),
              );
            }
          },
        ),
      ),
    ],
  ),
),

/*
Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Color(0xFF333333),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(30.0),
              bottomRight: Radius.circular(30.0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                offset: Offset(0, 4),
                blurRadius: 10.0,
              ),
            ],
          ),
          child: Column(
            children: <Widget>[
              Container(
                margin: EdgeInsets.only(bottom: 20.0, top: 40.0),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(75.0),
                      child: Image.asset(
                        'img/logo.png',
                        width: 75.0,
                        height: 75.0,
                        fit: BoxFit.cover,
                      ),
                    ),
                    SizedBox(width: 20.0),
                    FutureBuilder<String?>(
                      future: getUserName(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFf0D27f)),
                          );
                        } else if (snapshot.hasData) {
                          return Text(
                            snapshot.data ?? '',
                            style: TextStyle(
                              fontSize: 22.0,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFf0D27f),
                            ),
                          );
                        } else {
                          return Text(
                            'Loading...',
                            style: TextStyle(
                              fontSize: 18.0,
                              color: Color(0xFFf0D27f),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              // Konten lainnya bisa ditambahkan di sini
            ],
          ),
            ),
*/
       // Body
      Container(
  width: double.infinity, 
   //color: Colors.red, 
  child: Card(
            margin: const EdgeInsets.all(16.0),
            elevation: 1,
            shadowColor: Colors.black,
            color: Colors.white, // Sesuaikan warna Card dengan warna Container
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 10.0,
                runSpacing: 10.0,
                children: [ 

                if (menu.contains('1'))
                InkWell(
                    onTap: () {
                    // Navigator.of(context).pushNamed("/NewOtorisasiList");
                    Get.toNamed('/NewOtorisasiList');
                    },
                    child: Container(
                      width: 80.0,
                      padding: EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: Colors.transparent,
                          width: 0.0,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50.0,
                            height: 50.0,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                color: Color.fromARGB(255, 223, 222, 222),
                                width: 1.0,
                              ),
                            ),
                            child: Icon(
                              Icons.approval_outlined,
                              color: Color.fromARGB(255, 4, 135, 235),
                              size: 35.0,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Container(
                            width: double.infinity,
                            child: Text(
                              'New Otorisasi',
                              style: TextStyle(fontSize: 8.0, color: Color(0xFF333333)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),



  if (menu.contains('2'))
                  InkWell(
                    onTap: () {
                    // Navigator.of(context).pushNamed("/otorisasi_faktur");
                       Get.toNamed('/OtorisasiFaktur');
                    },
                    child: Container(
                      width: 80.0,
                      padding: EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: Colors.transparent,
                          width: 0.0,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50.0,
                            height: 50.0,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                 color: Color.fromARGB(255, 223, 222, 222),
                                width: 1.0,
                              ),
                            ),
                            child: Icon(
                              Icons.payment,
                              color: Color.fromARGB(255, 1, 128, 39),
                              size: 35.0,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Container(
                            width: double.infinity,
                            child: Text(
                              'Otorisasi Fakur',
                              style: TextStyle(fontSize: 8.0, color: Color(0xFF333333)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
               
                 if (menu.contains('3'))
                InkWell(
                    onTap: () {
                   //  Navigator.of(context).pushNamed("/history_otorisasi");
                     Get.toNamed('/DashboardChart');
                    },
                    child: Container(
                      width: 80.0,
                      padding: EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: Colors.transparent,
                          width: 0.0,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50.0,
                            height: 50.0,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                 color: Color.fromARGB(255, 223, 222, 222),
                                width: 1.0,
                              ),
                            ),
                            child: Icon(
                              Icons.bar_chart,
                              color: Color.fromARGB(255, 243, 150, 2),
                              size: 35.0,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Container(
                            width: double.infinity,
                            child: Text(
                              'Dashboard',
                              style: TextStyle(fontSize: 8.0, color: Colors.black),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),








  if (menu.contains('4'))
                   InkWell(
                    onTap: () {
                    // Navigator.of(context).pushNamed("/NewOtorisasiList");
                    Get.toNamed('/GoCorp');
                    },
                    child: Container(
                      width: 80.0,
                      padding: EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: Colors.transparent,
                          width: 0.0,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50.0,
                            height: 50.0,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                color: Color.fromARGB(255, 223, 222, 222),
                                width: 1.0,
                              ),
                            ),
                            child: Icon(
                              Icons.car_rental,
                              color: Color.fromARGB(255, 236, 4, 194),
                              size: 35.0,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Container(
                            width: double.infinity,
                            child: Text(
                              'Go Corp',
                              style: TextStyle(fontSize: 8.0, color: Color(0xFF333333)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
               














  if (menu.contains('4'))
                   InkWell(
                    onTap: () {
                    // Navigator.of(context).pushNamed("/NewOtorisasiList");
                    Get.toNamed('/ScanText');
                    },
                    child: Container(
                      width: 80.0,
                      padding: EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: Colors.transparent,
                          width: 0.0,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50.0,
                            height: 50.0,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                color: Color.fromARGB(255, 223, 222, 222),
                                width: 1.0,
                              ),
                            ),
                            child: Icon(
                              Icons.scanner,
                              color: Color.fromARGB(255, 236, 4, 194),
                              size: 35.0,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Container(
                            width: double.infinity,
                            child: Text(
                              'Scan Faktur',
                              style: TextStyle(fontSize: 8.0, color: Color(0xFF333333)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
               





  if (menu.contains('4'))
                   InkWell(
                    onTap: () {
                    // Navigator.of(context).pushNamed("/NewOtorisasiList");
                    Get.toNamed('/ScanBarcode');
                    },
                    child: Container(
                      width: 80.0,
                      padding: EdgeInsets.all(8.0),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(10.0),
                        border: Border.all(
                          color: Colors.transparent,
                          width: 0.0,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 50.0,
                            height: 50.0,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.0),
                              border: Border.all(
                                color: Color.fromARGB(255, 223, 222, 222),
                                width: 1.0,
                              ),
                            ),
                            child: Icon(
                              Icons.barcode_reader,
                              color: Color.fromARGB(255, 13, 11, 13),
                              size: 35.0,
                            ),
                          ),
                          SizedBox(height: 8.0),
                          Container(
                            width: double.infinity,
                            child: Text(
                              'Scan Barcode',
                              style: TextStyle(fontSize: 8.0, color: Color(0xFF333333)),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),



                  // Tambahkan box lain
                ],
             
              ),
              
            ),
            
          ),

),



              Container(
                            width: double.infinity,
                             child: Padding(
              padding: const EdgeInsets.all(10.0),
                            child:versi=='2' ? Text('Update tersedia mohon luangkan waktu untuk update aplikasi',
                              style: TextStyle(fontSize: 13.0, color: Color.fromRGBO(232, 6, 6, 0.78)),
                              textAlign: TextAlign.center,)
          : Text(
                              'VICI 1.0.9',
                              style: TextStyle(fontSize: 8.0, color: Color(0xFF333333)),
                              textAlign: TextAlign.center,
                            ),
                             ),
                          ),
        ],
      ),
       ),
        ),
      
    );
  }
}
