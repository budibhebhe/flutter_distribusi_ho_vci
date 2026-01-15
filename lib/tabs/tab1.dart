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
  String informasi = ''; 
  late String versi = '0'; 
   // List<String> menu = ['1', '2', '3', '4'];
List<dynamic> menu = [];
List<dynamic> menuall = [];
  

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

  String getGreeting() {
    int hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Selamat Pagi!';
    } else if (hour < 15) {
      return 'Selamat Siang!';
    } else if (hour < 18) {
      return 'Selamat Sore!';
    } else {
      return 'Selamat Malam!';
    }
  }

  Icon getTimeBasedIcon() {
  int hour = DateTime.now().hour; // Ambil jam saat ini

  if (hour >= 6 && hour < 18) {
    // Pagi - Sore (06:00 - 17:59)
    return Icon(Icons.sunny, color: Color.fromARGB(255, 249, 220, 3), size: 25);
  } else {
    // Malam (18:00 - 05:59)
    return Icon(Icons.nightlight_round, color: Color.fromARGB(255, 249, 220, 3), size: 25);
  }
}


  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

 Future<String> getUserName() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString("username") ?? "Guest"; // Gunakan default jika tidak ada username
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
        'versi': 'VICI 1.0.11',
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
            //    print((jsonResponse['permission']));
          setState(() {
            menu.addAll(jsonResponse['permission']);
             menuall.addAll(jsonResponse['allmenu']);
         informasi = jsonResponse['info']?.toString() ?? '';
                  isLoading = false; 
          });
          
      } 
     else if (jsonResponse['status'] == '2') {

            setState(() {
                 menu.addAll(jsonResponse['permission']);
                  menuall.addAll(jsonResponse['allmenu']);
                  informasi = jsonResponse['info']?.toString() ?? '';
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

  int parseHexColor(String colorString) {
    return int.parse(colorString);
  }
IconData getIconData(String iconName) {
  switch (iconName) {
    case 'pie_chart':
      return Icons.pie_chart;
    case 'bar_chart':
      return Icons.bar_chart;
    case 'list':
      return Icons.list;
    case 'approval_outlined':
      return Icons.approval_outlined;
    case 'settings':
      return Icons.settings;
    case 'payment':
      return Icons.payment;
    case 'car_rental':
      return Icons.car_rental;
    case 'shopping_cart':
      return Icons.shopping_cart;
    case 'point_of_sale':
      return Icons.point_of_sale;
    case 'sell':
      return Icons.sell;
    case 'receipt':
      return Icons.receipt;
    case 'inventory':
      return Icons.inventory;
    case 'request_quote':
      return Icons.request_quote;
    case 'local_shipping':
      return Icons.local_shipping;
    case 'storefront':
      return Icons.storefront;
    case 'attach_money':
      return Icons.attach_money;
    case 'trending_up':
      return Icons.trending_up;
    case 'insights':
      return Icons.insights;
    case 'credit_card':
      return Icons.credit_card;
    case 'account_balance_wallet':
      return Icons.account_balance_wallet;
    case 'leaderboard':
      return Icons.leaderboard;
    case 'inventory_2':
      return Icons.inventory_2;
    case 'add_shopping_cart':
      return Icons.add_shopping_cart;
         case 'file_present_sharp':
      return Icons.file_present_sharp;
       case 'qr_code_scanner':
      return Icons.qr_code_scanner;
      case 'approval_sharp':
        return Icons.approval_sharp;
        case 'note_add_outlined':
         return Icons.note_add_outlined;

    default:
      return Icons.star;
  }
}



Color getColor(String? hexColor) {
  if (hexColor == null) return Colors.grey;
  return Color(int.parse(hexColor));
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
           Container(
      padding: EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
        //  colors: [Color(0xFF008DFF), Color(0xFF4A90E2)],
        colors: [Color(0xFF333333), Color(0xFF4A90E2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Baris atas dengan ikon pesan dan roda gigi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
            // Image.asset('img/logo.png', height: 50), // Logo '  
        
              Row(
                children: [
           //      Icon(Icons.mail_outline, color: Colors.white, size: 28),
                  SizedBox(width: 16),
              //   Icon(Icons.settings, color: Colors.white, size: 28),
                ],
              ),
            ],
          ),
          SizedBox(height: 16),

          // Promo teks
        /* 
          Text(
            "PT Victoria Care Indonesia Tbk",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
           SizedBox(height: 16),
        
          Text(
            "Bonus",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),*/
          SizedBox(height: 16),
          // Kotak Informasi Akun
          
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
                  gradient: LinearGradient(
        //  colors: [Color(0xFF008DFF), Color(0xFF4A90E2)],
        colors: [Color(0xFF333333), Color(0xFF4A90E2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
            //  color: Colors.white,
              borderRadius: BorderRadius.circular(20),
             boxShadow: [
                BoxShadow(
                  color: const Color(0xFFf0D27f),
                  blurRadius: 20,
                  offset: Offset(0, 0),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Nama pengguna
                Row(
                  children: [
                 /*   CircleAvatar(
                      backgroundColor: Colors.grey.shade300,
                      child: Text("BS",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.black)),
                    ),
                    */
                       Image.asset('img/logo.png', height: 60),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
    FutureBuilder<String>(
                    
  future: getUserName(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return Text(
        "Loading...",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: const Color.fromARGB(255, 246, 243, 243)),
      );
    } else if (snapshot.hasError) {
      return Text(
        "Error",
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
      );
    }
    return Text(
      snapshot.data ?? "Guest",
      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color:Color.fromARGB(255, 246, 243, 243))
    );
  },
),
                Row(
                          children: [
                            getTimeBasedIcon(),
                            SizedBox(width: 4),
                            Text(getGreeting(),
                                style: TextStyle(color: Color.fromARGB(255, 253, 251, 251))),
                          ],
                        ),
                      ],
                    ),
                    Spacer(),
                    //' Poin
                    Column(
                      children: [
                        /*
                        Text(
                          "poin",
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF008DFF)),
                        ),
                        Text("416", style: TextStyle(fontWeight: FontWeight.bold)),*/
                     InkWell(
  onTap: () {
                       Get.toNamed('/FavoriteMenuPage');
                    },
  child: Icon(
    Icons.settings,
    color: Colors.white,
    size: 28,
  ),
),
        
                      ],
                    ),
                    
                  ],
                ),
                SizedBox(height: 16),

                // Kotak informasi 
                /*
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("saldo",
                                style: TextStyle(color: Colors.black54)),
                            Row(
                              children: [
                                Text(
                                  "Rp *****",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.visibility_off, color: Colors.blue),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Gambar kartu
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'img/logo.png',
                          height: 40,
                          width: 60,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ],
                  ),
                ),
*/
              ],
            ),
          ),
            SizedBox(height: 16),
        ],
      ),
    ),
 
   const SizedBox(height: 12.0),
    
        Row(
  children: [
     SizedBox(width: 6),
    Icon(Icons.favorite, color: Colors.pinkAccent, size: 22),
    SizedBox(width: 6),
    Text(
      "Favorit",
      style: TextStyle(
       fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(221, 7, 12, 79),
      ),
    ),
  ],
),



Center(
  child: SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: menu.map((menuItem) {
        return Padding(
          padding: const EdgeInsets.only(right: 12.0),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              var rawArgs = menuItem['arguments'];
              if (rawArgs != null &&
                  rawArgs is String &&
                  rawArgs.trim().isNotEmpty &&
                  rawArgs.trim() != "0") {
                try {
                  final parsedArgs = jsonDecode(rawArgs);
                  Get.toNamed(menuItem['route'], arguments: parsedArgs);
                } catch (e) {
                  print("Gagal parsing arguments: $e");
                  Get.toNamed(menuItem['route']);
                }
              } else {
                Get.toNamed(menuItem['route']);
              }
            },
            child: Container(
              width: 80.0,
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16.0),
              
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 54.0,
                    height: 54.0,
                    decoration: BoxDecoration(
                      color: getColor(menuItem['color']).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    child: Icon(
                      getIconData(menuItem['icon']),
                      color: getColor(menuItem['color']),
                      size: 30.0,
                    ),
                  ),
                  const SizedBox(height: 6.0),
                  SizedBox(
                    width: 70.0,
                    child: Text(
                      menuItem['title'],
                      style: const TextStyle(
                         fontSize: 8.0,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A237E),
                      ),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    ),
  ),
),












    // Body
    Container(
  width: double.infinity,
  child: Card(
    margin: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 14.0),
    elevation: 2,
    shadowColor: Colors.black26,
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16.0),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
          "Menu Utama",
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(221, 7, 12, 79),
            ),
          ),
          const SizedBox(height: 12.0),
     Center(
  child: Wrap(
    alignment: WrapAlignment.center, // Ini sudah betul
    spacing: 10.0,
    runSpacing: 10.0,
    children: menuall.map((menuItemall) {
      return InkWell(
onTap: () {
    Get.toNamed(menuItemall['route']); 
},
        child: Container(
          width: 80.0,
          padding: EdgeInsets.only(top: 4, left: 1, right: 1, bottom: 4),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(10.0),
            border: Border.all(color: Colors.transparent, width: 0.0),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 54.0,
                height: 54.0,
                decoration: BoxDecoration(
                    color: getColor(menuItemall['color']).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10.0),
                  border: Border.all(
                    color: Color.fromARGB(255, 223, 222, 222),
                    width: 1.0,
                  ),
                ),
                child: Icon(
                  getIconData(menuItemall['icon']),
                  color: getColor(menuItemall['color']),
                  size: 36.0,
                ),
              ),
              SizedBox(height: 8.0),
              Container(
                width: double.infinity,
                child: Text(
                  menuItemall['title'],
                  style: TextStyle(
                    fontSize: 8.0,
                    color: Color(0xFF333333),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    }).toList(),
  ),
),
        ],
      ),
    ),
  ),
),


const SizedBox(height: 12.0),

Container(
  width: double.infinity,
  margin: const EdgeInsets.symmetric(horizontal: 14.0),
  padding: const EdgeInsets.all(16.0),
  decoration: BoxDecoration(
    color: Color(0xFFEEF1FF),
    borderRadius: BorderRadius.circular(16.0),
    boxShadow: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
    ],
  ),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.info_outline, color: Color(0xFF3F51B5), size: 24),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Informasi Penting",
              style: TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A237E),
              ),
            ),
            SizedBox(height: 4),
            Text(informasi,
              style: TextStyle(
                fontSize: 12.0,
                color: Color(0xFF333333),
              ),
            ),
          ],
        ),
      ),
    ],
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
                              'VICI 1.0.11',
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
