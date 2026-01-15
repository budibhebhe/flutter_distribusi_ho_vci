import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'dart:async';
import 'package:get/get.dart';

final fakeApiResponse = StreamController.broadcast();

class ListNamaOtorsisasi extends StatefulWidget {
  @override
  _ListNamaOtorsisasiState createState() =>
      _ListNamaOtorsisasiState();
}

class _ListNamaOtorsisasiState extends State<ListNamaOtorsisasi> {
  bool isLoading = true; 
  List<dynamic> cardData = [];
  int limit = 0; // Jumlah item yang akan dimuat setiap kali "Load More" ditekan
  late SharedPreferences prefs;
  late String user_id;
 @override
  void initState() {
    super.initState();
    initializeData();
      myFunction(limit);
      print('refresh');
      
  }
void dispose() {
super.dispose();
}
   void didChangeDependencies() {
    super.didChangeDependencies();
    myFunction(0);
  }
  Future<void> initializeData() async {
    prefs = await SharedPreferences.getInstance();
    user_id = prefs.getString("user_id") ?? ""; // Provide a default value if user_id is null
    // Now you can use prefs and user_id in the rest of your code
  }

Future<String?> getUserId() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  
  return prefs.getString("user_id");
}




Future<void> myFunction(int limit) async {
    try {
      final response = await http.post(
        Uri.parse(Link_list_nama_otorisasi),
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
            cardData = List<Map<String, dynamic>>.from(jsonResponse['data']);
            //print(jsonResponse['data']);
            isLoading = false; 
          });
           }
      
        } else {
         print('Status: ${jsonResponse['message']}');
          if (mounted) {
             setState(() {
                  isLoading = false; 
          });
          }
        }
      } else {
       print('Gagal mengirim data ke server');
        if (mounted) {
                setState(() {
                  isLoading = false; 
          });
        }
      }
    } catch (error) {
     // print('Error: $error');
      if (mounted) {
           setState(() {
                  isLoading = false; 
          });
      }
    }
  }





  @override

  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('List Otorisasi', style: TextStyle(color: Color(0xFFf0D27f))),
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
          actions: [
 /*   IconButton(
      icon: Icon(Icons.add),
      onPressed: () {
      },
    ),*/
    IconButton(
      icon: Icon(Icons.search),
      onPressed: () {
          Get.toNamed('/HistoryOtorisasiNew');
      },
    ),
  ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            isLoading = true;
          });
          await myFunction(limit);
        },
        child: isLoading
            ? Center(
                child: CircularProgressIndicator(),
              )
            : Container(
          color: Colors.white10, // Warna latar belakang
          padding: EdgeInsets.all(3.0), // Padding
          child: ListView.builder(
                itemCount: cardData.length,
                itemBuilder: (context, index) {
                  return buildCard(index);
                },
              ),
              ),
      ),
    );
  }




Widget buildCard(int index) {
  return GestureDetector(
    onTap: () async {
      // Navigasi ke halaman lain saat kartu diklik
   /*await Navigator.of(context).pushNamed(
              "/ListDataOtorisasiState",
              arguments: {
               'id': cardData[index]['id'],
               'NamaTransaksi': cardData[index]['NamaTransaksi'],
              },
            ).then((value) => setState(() {}));*/
            Get.toNamed(
  "/ListDataOtorisasi",
  arguments: {
    'id': cardData[index]['id'],
    'NamaTransaksi': cardData[index]['NamaTransaksi'],
  },
);


    },
    child: Card(
      elevation: 3,
      margin: EdgeInsets.all(3),
      color: Color(0xFF333333),
      child: ListTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //SizedBox(height: 10),
             buildDataRow('${cardData[index]['NamaTransaksi']}', '${cardData[index]['ntf']}'),
          ],
        ),
      ),
    ),
  );
}

Widget buildDataRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: .0),
    child: Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Expanded(
      child: Text(
        '$label', // Nama item
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Color.fromARGB(255, 248, 247, 245), // Warna teks nama item
        ),
        textAlign: TextAlign.left,
      ),
    ),
    Visibility(
  visible: value !='null' && value != '0', // Hanya tampilkan jika value bukan null atau 0
  child: Stack(
    alignment: Alignment.center,
    children: [
      Container(
        width: 35.0, // Sesuaikan ukuran lingkaran sesuai kebutuhan
        height: 35.0,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.red, // Warna lingkaran merah
          //color : Color(0xFFf0D27f)
        ),
      ),
      Text(
        '$value', // Jumlah item
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Colors.white,
          fontSize:12 // Warna teks jumlah item
        ),
      ),
    ],
  ),
)

  ],
),

  );
}

 }

