import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';

import 'package:get/get.dart';

class Tab3 extends StatefulWidget {
  @override
  _CardListPageState createState() => _CardListPageState();
}

class _CardListPageState extends State<Tab3> {
  List<dynamic> cardData = [];
  TextEditingController _cari = TextEditingController();
  late SharedPreferences prefs;
  late String user_id;

  @override
  void initState() {
    super.initState();
    initializeData();
   // myFunction();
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


  Future<void> myFunction() async {
    final String cari_data = _cari.text;
    try {
      final response = await http.post(
        Uri.parse(Link_search_faktur),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user': user_id,
          'vci': token,
          'search': cari_data,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == '1') {
          setState(() {
            cardData.addAll(jsonResponse['data']);
          });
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

  Color getCardColor(int index) {
    if (cardData[index]['FlagOtorisasi'] != 'N' &&
        cardData[index]['Approval'] == user_id) {
      return Color.fromARGB(255, 181, 241, 113); // Replace with the desired color
    } else if (cardData[index]['FlagOtorisasi'] == 'N') {
      return Color.fromARGB(255, 248, 88, 88);
    } else {
      return Colors.white; // Replace with the desired color
    }
  }

  void search() {
    setState(() {
      cardData = []; // Reset cardData before fetching new data
      myFunction();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              itemCount: cardData.length,
              itemBuilder: (context, index) {
                return buildCard(index);
              },
            ),
          ),
        ],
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
      child: Card(
        elevation: 3,
        margin: EdgeInsets.all(10),
        color: getCardColor(index),
        child: ListTile(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 10),
              buildDataRow('Tipe:', '${cardData[index]['TextTipeOtorisasi']}'),
              buildDataRow('Cabang:', '${cardData[index]['NamaCabang']}'),
              buildDataRow('Depo:', '${cardData[index]['NamaDepo']}'),
              buildDataRow('Outlet:', '${cardData[index]['KdOutlet']}-${cardData[index]['Nama']}'),
              buildDataRow('No Faktur:', '${cardData[index]['NoTransaksi']}'),
              buildDataRow('Tgl Faktur:', '${cardData[index]['TglTrans']}'),
            ],
          ),
        ),
      ),
    );
  }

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
}
