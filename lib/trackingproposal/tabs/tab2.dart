import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';

import 'package:get/get.dart';
class Tab2 extends StatefulWidget {
  @override
  _CardListPageState createState() => _CardListPageState();
}

class _CardListPageState extends State<Tab2> {
  List<dynamic> cardData = [];
  int limit = 0; // Jumlah item yang akan dimuat setiap kali "Load More" ditekan
       late SharedPreferences prefs;
  late String user_id;
 bool isLoading = true;
 @override
  void initState() {
    super.initState();
    initializeData();
      myFunction(limit);
  }
void dispose() {
  super.dispose();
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
        Uri.parse(Link_data_faktur),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
            'user': await getUserId(),
          'vci': token,
          'selected': '2',
          'limit': limit,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == '1') {
           if (mounted) {
          setState(() {
            cardData.addAll(jsonResponse['data']);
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
       // print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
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

  void loadMore() {
    // Memuat lebih banyak data dengan menambahkan limit
    limit += 1; // Sesuaikan dengan kebutuhan Anda
    myFunction(limit);
  }

Color getCardColor(int index) {

  if (cardData[index]['FlagOtorisasi'] != 'N' && cardData[index]['Approval'] == user_id) {
    return Color.fromARGB(255, 181, 241, 113); // Replace with the desired color
  } else if (cardData[index]['FlagOtorisasi'] == 'N') {
    return Color.fromARGB(255, 248, 88, 88);
  } else {
   return Color.fromARGB(255, 181, 225, 245); // Replace with the desired color
  }
}



@override
Widget build(BuildContext context) {
  return Scaffold(
    body: RefreshIndicator(
      onRefresh: () async {
        setState(() {
          isLoading = true;
          limit = 0;
          cardData = [];
        });
        await myFunction(0);
      },
      child: isLoading
          ? Center(
              child: CircularProgressIndicator(), // Tampilkan loading jika masih memuat data
            )
          : cardData.isNotEmpty
              ? ListView.builder(
                  itemCount: cardData.length + 1,
                  itemBuilder: (context, index) {
                    if (index < cardData.length) {
                      return buildCard(index);
                    } else {
                      return buildLoadMoreItem();
                    }
                  },
                )
              : Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 250.0,
                        height: 250.0,
                        child: ClipOval(
                          child: Image.asset(
                            'img/empty.jpeg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.0), // Spasi antara gambar dan teks
                      Text(
                        'No Data',
                        style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                    ],
                  ),
                ),
    ),
  );
}


Widget buildCard(int index) {
  return GestureDetector(
   onTap: () {
      // Navigasi ke halaman lain saat kartu diklik
   /*
   Navigator.of(context).pushNamed(
  "/detail_otorisasi",
 arguments: {
  'id': cardData[index]['id'],
  'KdCabang': cardData[index]['KdCabang'],
  'Jenis': cardData[index]['Jenis'],
  'NoTransaksi': cardData[index]['NoTransaksi'],
  'KdOutlet': cardData[index]['KdOutlet'],
  'TglTrans': cardData[index]['TglTrans'],
  'Netto': cardData[index]['Netto'],
  'LimitK': cardData[index]['LimitK'],
  'NilaiPiutang': cardData[index]['NilaiPiutang'],
  'TotalPiutang': cardData[index]['TotalPiutang'],
  'KdDepo': cardData[index]['KdDepo'],
  'Ket': cardData[index]['Ket'],
  'KdSales': cardData[index]['KdSales'],
  'TipeOtorisasi': cardData[index]['TipeOtorisasi'],
  'ip': cardData[index]['ip'],
},
); */

Get.toNamed(
  "/DetailDataOtorisasiFaktur",
  arguments: {
    'id': cardData[index]['id'],
    'KdCabang': cardData[index]['KdCabang'],
    'Jenis': cardData[index]['Jenis'],
    'NoTransaksi': cardData[index]['NoTransaksi'],
    'KdOutlet': cardData[index]['KdOutlet'],
    'TglTrans': cardData[index]['TglTrans'],
    'Netto': cardData[index]['Netto'],
    'LimitK': cardData[index]['LimitK'],
    'NilaiPiutang': cardData[index]['NilaiPiutang'],
    'TotalPiutang': cardData[index]['TotalPiutang'],
    'KdDepo': cardData[index]['KdDepo'],
    'Ket': cardData[index]['Ket'],
    'KdSales': cardData[index]['KdSales'],
    'TipeOtorisasi': cardData[index]['TipeOtorisasi'],
    'ip': cardData[index]['ip'],
  },
);
    },
   /* child: Card(
      elevation: 3,
      margin: EdgeInsets.all(10),
      color: getCardColor(index),
      child: ListTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            buildDataRow('Tipe', '${cardData[index]['TextTipeOtorisasi']}'),
            buildDataRow('Cabang', '${cardData[index]['NamaCabang']}'),
            buildDataRow('Depo', '${cardData[index]['NamaDepo']}'),
            buildDataRow('Outlet', '${cardData[index]['KdOutlet']}-${cardData[index]['Nama']}'),
            buildDataRow('No Faktur', '${cardData[index]['NoTransaksi']}'),
            buildDataRow('Tgl Faktur', '${cardData[index]['TglTrans']}'),
          ],
        ),
      ),
    ),*/

     child:  Card(
  elevation: 3,
  margin: EdgeInsets.all(10),
  color: Color.fromARGB(255, 254, 253, 253),
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8.0), // Sesuaikan dengan border radius Card
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: EdgeInsets.all(5.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),
            buildDataRow('Tipe', '${cardData[index]['TextTipeOtorisasi']}'),
            buildDataRow('Cabang', '${cardData[index]['NamaCabang']}'),
            buildDataRow('Depo', '${cardData[index]['NamaDepo']}'),
            buildDataRow('Outlet', '${cardData[index]['KdOutlet']}-${cardData[index]['Nama']}'),
            buildDataRow('No Faktur', '${cardData[index]['NoTransaksi']}'),
            buildDataRow('Tgl Faktur', '${cardData[index]['TglTrans']}'),
            SizedBox(height: 10), // Spasi di bawah data
          ],
        ),
      ),
      // Container untuk warna latar belakang di bawah Card
      ClipRRect(
        borderRadius: BorderRadius.only(
      bottomLeft: Radius.circular(8.0),
      bottomRight: Radius.circular(8.0),
    ),// Mengikuti border radius Card
        child: Container(
          height: 10, // Tinggi warna latar belakang
          color: getCardColor(index), // Warna latar belakang
        ),
      ),
    ],
  ),
)
  );
}

Widget buildLoadMoreItem() {
  return Container(
    padding: EdgeInsets.all(16.0),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(50.0),
        onTap: () {
          loadMore();
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50.0,
              height: 50.0,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[200],
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.arrow_downward,
                size: 32.0,
                color: Colors.blue,
              ),
            ),
            SizedBox(height: 8.0),
            Container(
              width: double.infinity,
              child: Text(
                'Click to load more',
                style: TextStyle(fontSize: 8.0, color: Colors.black),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
/*
Widget buildDataRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 1.0),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('$label', style: TextStyle(fontWeight: FontWeight.bold)),
        SizedBox(width: 8.0),
        Expanded(
          child: Text(
            '$value',
            textAlign: TextAlign.left,
          ),
        ),
      ],
    ),
  );
}
*/


Widget buildDataRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: Table(
      columnWidths: {
       0: FlexColumnWidth(3),  // Lebar kolom label
        1: FlexColumnWidth(0.2), // Lebar kolom pembatas ":"
        2: FlexColumnWidth(8), // Lebar kolom value
      },
      children: [
      TableRow(
          children: [
            TableCell(
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  '$label',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            TableCell(
              child: Text(
                ':',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            TableCell(
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  '$value',
                  style: TextStyle(),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    
  );
}
}