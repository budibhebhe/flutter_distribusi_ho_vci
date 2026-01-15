import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'dart:convert';
class FavoriteMenuPage extends StatefulWidget {
  @override
  _FavoriteMenuPageState createState() => _FavoriteMenuPageState();
}
class _FavoriteMenuPageState extends State<FavoriteMenuPage> {
  final _formKey = GlobalKey<FormState>();
  String? selectedMenuId;
    late SharedPreferences prefs;
      late String user_id;
    bool isLoading = true;
    List<dynamic> allMenus = [];
      List<dynamic> userFavorites = [];

 @override
  void initState() {
    super.initState();
    initializeData();
      myFunction();
  }
void dispose() {
  super.dispose();
}
  Future<void> initializeData() async {
    prefs = await SharedPreferences.getInstance();
    user_id = prefs.getString("user_id") ?? ""; 
   
  }
  Future<String?> getUserId() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString("user_id");
}
  Future<void> myFunction() async {
  try {
    final response = await http.post(
        Uri.parse(mymenu),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        
      },
      body: json.encode({
        'user': await getUserId(),
        'token': token
      }),
    );

    if (response.statusCode == 200) {
      if (response.body.isNotEmpty) {
        try {
          final Map<String, dynamic> jsonResponse = json.decode(response.body);

          if (jsonResponse['status'] == '1') {
            if (mounted) {
              setState(() {
                allMenus = List<Map<String, dynamic>>.from(jsonResponse['permission'] ?? []);
                userFavorites = List<Map<String, dynamic>>.from(jsonResponse['faforite'] ?? []);
                isLoading = false;
              });
        //      print(jsonResponse);
            }
          } else {
            if (mounted) {
              setState(() {
                isLoading = false;
              });
            }
          }
        } catch (e) {
          print('Gagal decode JSON: $e');
          if (mounted) {
            setState(() {
              isLoading = false;
            });
          }
        }
      } else {
        print('Response body kosong.');
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    } else {
      print('Gagal kirim ke server. Status code: ${response.statusCode}');
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  } catch (error) {
    print('Error kirim request: $error');
    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }
}








/*
  final List<Map<String, dynamic>> allMenus = [
    {'id': '1', 'title': 'Report Power BI'},
    {'id': '2', 'title': 'Otorisasi'},
    {'id': '3', 'title': 'Dashboard'},
  ]; 

  List<Map<String, dynamic>> userFavorites = [
    {'id': '1', 'title': 'Report Power BI'},
  ];*/

 
    Future<void> _addFavorite() async {
    if (_formKey.currentState!.validate()) {
     if (userFavorites.any((fav) => fav['menu_id'] == selectedMenuId)) {
       Get.snackbar(
  "Info", 
  "Menu sudah ada di favorit.",
  backgroundColor: Colors.red, 
  colorText: Colors.white,       
  snackPosition: SnackPosition.TOP, 
);

        return;
      }
        try {
  final response = await http.post(
    Uri.parse(mymenuadd),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'token': token,
      'id': selectedMenuId,
    }),
  );
  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
 if (jsonResponse['status'] == '1') {
      Get.snackbar(
  "Info", 
  "Menu sudah ada di favorit.",
  backgroundColor: Colors.green, 
  colorText: Colors.white,       
  snackPosition: SnackPosition.TOP, 
);
    myFunction();
}
 else {
 Get.snackbar("Gagal", "Menu favorit gagal ditambahkan.",
  backgroundColor: Colors.red, 
  colorText: Colors.white,       
  snackPosition: SnackPosition.TOP,);
   myFunction();
        }
  } else {
   Get.snackbar("Gagal", "Menu favorit gagal ditambahkan.",
  backgroundColor: Colors.red, 
  colorText: Colors.white,       
  snackPosition: SnackPosition.TOP,);
     myFunction();
  }
} catch (error) {
  myFunction();
  print('Terjadi kesalahan: $error');
}
    }
  }
/*
  void _removeFavorite(String idMenu) {
    setState(() {
      userFavorites.removeWhere((menu) => menu['id'] == idMenu);
    });

    print("Hapus favorit: {user_id: $user_id, id_menu: $idMenu}");
    Get.snackbar("Dihapus", "Menu favorit dihapus.");
  }
*/





    Future<void> _removeFavorite(String idMenu)  async {
   try {
  final response = await http.post(
    Uri.parse(mymenudelete),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'token': token,
      'id': idMenu,
    }),
  );
  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
 if (jsonResponse['status'] == '1') {
 Get.snackbar("Dihapus", "Menu favorit dihapus.",
  backgroundColor: Colors.green, 
  colorText: Colors.white,       
  snackPosition: SnackPosition.TOP,);
    myFunction();
}
 else {
 Get.snackbar("Gagal", "Menu favorit gagal dihapus.",
  backgroundColor: Colors.red, 
  colorText: Colors.white,       
  snackPosition: SnackPosition.TOP,);
   myFunction();
        }
  } else {
   Get.snackbar("Gagal", "Menu favorit gagal dihapus.",
  backgroundColor: Colors.red, 
  colorText: Colors.white,       
  snackPosition: SnackPosition.TOP,);
     myFunction();
  }
} catch (error) {
  myFunction();
  print('Terjadi kesalahan: $error');
}
    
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

    // Ikon tambahan yang berhubungan dengan penjualan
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
    return Scaffold(
      appBar: AppBar(
        title: Text('Menu Favorit', style: TextStyle(color: Color(0xFFF0D27F))),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF333333), Color(0xFF4A90E2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
         iconTheme: IconThemeData(color: Color(0xFFF0D27F)),
        backgroundColor: Colors.transparent,
        elevation: 0,
   
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            /// Judul Section
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tambah ke Menu Favorit',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 10),

            /// Form Tambah Menu
            Form(
              key: _formKey,
              child: Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: selectedMenuId,
                      hint: Text('Pilih Menu'),
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      items: allMenus.map((menu) {
                        return DropdownMenuItem<String>(
                          value: menu['id'].toString(),
                          child: Text(menu['title']),
                        );
                      }).toList(),
                      onChanged: (value) => setState(() => selectedMenuId = value),
                      validator: (value) =>
                          value == null ? 'Pilih menu dulu' : null,
                    ),
                  ),
                  SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: _addFavorite,
                    icon: Icon(Icons.add,color: Color.fromARGB(255, 249, 220, 3), ),
                    label: Text('Tambah' ,   style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(221, 255, 255, 255),
            ),),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 24, 8, 45),
                      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            /// Judul Section Favorit
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Daftar Menu Favorit',
                style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(height: 8),

            /// List Menu Favorit User
            Expanded(
              child: userFavorites.isEmpty
                  ? Center(child: Text('Belum ada menu favorit'))
                  : ListView.builder(
                      itemCount: userFavorites.length,
                      itemBuilder: (context, index) {
                        final menu = userFavorites[index];
                        return Card(
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 6.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color.fromARGB(255, 244, 243, 245),
                              child: Icon(
                          getIconData(menu['icon']),
                          color: getColor(menu['color']),
                          size: 30.0,
                        ),
                            ),
                            title: Text(menu['title']),
                            trailing: IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeFavorite(menu['id']),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
