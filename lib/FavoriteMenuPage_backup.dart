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
        Uri.parse(DashboardChartLink),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user': await getUserId(),
          'vci': token,
         
        }),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == '1') {
           if (mounted) {
          setState(() {
     
            allMenus = List<Map<String, dynamic>>.from(jsonResponse['tabel']);
         
            isLoading = false; 
       
          });
          // print( jsonResponse['tabel']);
           }
      
        } else {
        if (mounted) {
                setState(() {
          isLoading = false; 
          });
        }
        }
      } else {
       print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
        if (mounted) {
                setState(() {
          isLoading = false; 
          });
        }
      }
    } catch (error) {
     print('Error: $error');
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
  ]; */

  List<Map<String, dynamic>> userFavorites = [
    {'id': '1', 'title': 'Report Power BI'},
  ];

  void _addFavorite() {
    if (_formKey.currentState!.validate()) {
      final selectedMenu = allMenus.firstWhere((menu) => menu['id'] == selectedMenuId);

      if (userFavorites.any((fav) => fav['id'] == selectedMenuId)) {
        Get.snackbar("Info", "Menu sudah ada di favorit.");
        return;
      }

      setState(() {
        userFavorites.add(selectedMenu);
      });

      print("Tambah favorit: {user_id: $user_id, id_menu: $selectedMenuId}");
      Get.snackbar("Sukses", "Menu favorit ditambahkan.");
    }
  }

  void _removeFavorite(String idMenu) {
    setState(() {
      userFavorites.removeWhere((menu) => menu['id'] == idMenu);
    });

    print("Hapus favorit: {user_id: $user_id, id_menu: $idMenu}");
    Get.snackbar("Dihapus", "Menu favorit dihapus.");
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
                              backgroundColor: Colors.deepPurple,
                              child: Icon(Icons.star, color: Colors.white),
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
