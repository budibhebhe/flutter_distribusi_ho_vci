import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'package:intl/intl.dart';
import 'package:get/get.dart';


class HistoryOtorisasiNew extends StatefulWidget {
  @override
  _CardListPageState createState() => _CardListPageState();
}
class _CardListPageState extends State<HistoryOtorisasiNew> {
  List<dynamic> cardData = [];
  int limit = 0;
  TextEditingController _cari = TextEditingController();
  late SharedPreferences prefs;
  late String user_id;

  @override
  void initState() {
    super.initState();
    initializeData();
   // myFunction(limit);
  }

  Future<void> initializeData() async {
    prefs = await SharedPreferences.getInstance();
    user_id = prefs.getString("user_id") ?? "";
  }


  Future<void> myFunction(int limit) async {
     final String cari_data = _cari.text;
    try {
      final response = await http.post(
        Uri.parse(Link_search_history_new),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user': user_id,
          'vci': token,
          'search': cari_data,
          'limit': limit,
         
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == '1') {
          if (mounted) {
          setState(() {
            cardData.addAll(jsonResponse['data']);
            });
           }
        } else {
          print('Login gagal. Status: ${jsonResponse['message']}');
        }
      } else {
        print(
            'Gagal mengirim data ke server. Status code: ${response.statusCode}');
      }
    } catch (error) {
      print('Error: $error');
    }
  }

  void search() {
    setState(() {
      cardData = []; // Reset cardData before fetching new data
      myFunction(limit);
    });
  }


  void loadMore() {
    // Memuat lebih banyak data dengan menambahkan limit
    limit += 1; // Sesuaikan dengan kebutuhan Anda
    myFunction(limit);
  }
  

Color getCardColor(int index) {

  if (cardData[index]['ceklist'] != 1) {
    return Color.fromARGB(255, 181, 241, 113); // Replace with the desired color
  } else if (cardData[index]['ceklist'] == 'N') {
    return Color.fromARGB(255, 248, 88, 88);
  } else {
    return Colors.white; // Replace with the desired color
  }
}



  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
         appBar: AppBar(
        title: Text('History otorisasi',style: TextStyle(color:Color(0xFFf0D27f))),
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
      
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _cari,
                    decoration: InputDecoration(
                      hintText: 'Search...',
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    search();
                  },
                  child: Text('Search'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
  itemCount: cardData.isNotEmpty ? cardData.length + 1 : 0,
  itemBuilder: (context, index) {
    if (index < cardData.length) {
      return buildCard(index);
    } else {
      return buildLoadMoreItem();
    }
  },
),
          ),
        ],
      ),
    );
  }



Widget buildCard(int index) {
   DateTime date = DateTime.parse(cardData[index]['tgltransaksi']);
   String formattedDate = DateFormat('dd/MM/yyyy').format(date);
   final numberFormat = NumberFormat('#,##0', 'id_ID');
   String totalNumber = numberFormat.format(double.parse(cardData[index]['total']));

  return Card(
    elevation: 3,
    margin: EdgeInsets.all(10),
    color: getCardColor(index),
    child: Column(
      children: [
        ListTile(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              buildDataRow('Jenis Transaksi:', '${cardData[index]['NamaTransaksi']}'),
              buildDataRow('No Transaksi:', '${cardData[index]['notransaksi']}'),
              buildDataRow('Branch:', '${cardData[index]['NamaCabang']}'),
              buildDataRow('Gudang:', '${cardData[index]['namagudang']}'),
              buildDataRow('Tanggal:', '$formattedDate'),
              buildDataRow('Keterangan:', '${cardData[index]['keterangan']}'),
              buildDataRow('Total:', '$totalNumber'),
            ],
          ),
          subtitle: cardData[index]['approve_status'] != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Status Approval:', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    ListView.builder(
                      shrinkWrap: true,
                      itemCount: cardData[index]['approve_status'].length,
                      itemBuilder: (context, approvalIndex) {
                        String status = cardData[index]['approve_status'][approvalIndex];
                        return Text(
                          status,
                          style: TextStyle(fontSize: 12),
                        );
                      },
                    ),
                  ],
                )
              : Container(),
        ),
    cardData[index]['ceklist']== 1 ?
        Container(
  margin: EdgeInsets.all(5), // Tambahkan margin sesuai keinginan
  child:ElevatedButton(
          onPressed: () {
            Get.toNamed(
  "/DetailDataOtorisasi",
  arguments: {
    'id': cardData[index]['id'],
    'idtrans': cardData[index]['idtrans'],
  },
);
          },
   
  style: ElevatedButton.styleFrom(
     backgroundColor: Color.fromARGB(255, 53, 241, 84), 
    minimumSize: Size(double.infinity, 0), // Lebar 100%
    padding: EdgeInsets.symmetric(vertical: 10), 
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(5), 
    ),
  
  ),
  
  child: Text('Proses',style: TextStyle(color: Colors.white),),
          
        ),
         )
         : Container(),
      ],
    ),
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
        0: FlexColumnWidth(5), // Lebar kolom label
        1: FlexColumnWidth(0.2), // Lebar kolom pembatas ":"
        2: FlexColumnWidth(7), // Lebar kolom value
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

