import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'package:intl/intl.dart';

import 'package:get/get.dart';

class DetailDataOtorisasi extends StatefulWidget {
  @override
  DetailDataOtorisasiState createState() => DetailDataOtorisasiState();
}
class DetailDataOtorisasiState extends State<DetailDataOtorisasi> {
TextEditingController _noteController = TextEditingController();
final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();



 bool isLoading = false;
  List<dynamic> cardData = [];

  late String id;
  late String idtrans;
  

 String catatan = '';
 String notransaksi = '';
 String tgltransaksi = '';
 String keterangan = '';
 String level = '';
 String KdCabang = '';
 String KdGudang = '';
 String NamaTransaksi = '';
 String NamaCabang = '';
 String namagudang = '';
 String total = '';
 String ip = '';
 String kdsales = '';
 String namasales = '';
 String kdoutlet = '';
 String namaoutlet = '';
 String netto = '';
 String jbayar = '';


  
  List<dynamic> list_status = [];

    void initState() {
    super.initState();
      myFunction();
     
      
  }
   

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
      Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      id = arguments['id'] ?? '';
     idtrans = arguments['idtrans'] ?? '';
    
  }

  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

 Future<String?> getTn() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("tn");
  }

 Future<void> myFunction() async {
  try {
    final response = await http.post(
      Uri.parse(Link_detail_data_otorisasi),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'user': await getUserId(),
        'vci': token,
        'id_trans': idtrans,
        'id' : id
      }),
    );

    if (mounted) { // Periksa apakah widget masih terpasang sebelum memanggil setState
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == '1') {
          setState(() {
            cardData.clear(); 
            cardData.addAll(jsonResponse['data']);


             setState(() {
      tgltransaksi = cardData[0]['tgltransaksi'];
      notransaksi = cardData[0]['notransaksi'];;
      level = cardData[0]['level'];
      KdGudang = cardData[0]['KdGudang'];
      KdCabang = cardData[0]['KdCabang'];
      total = cardData[0]['total'];
      ip = cardData[0]['ip'];
      keterangan = cardData[0]['keterangan'];
      NamaTransaksi = cardData[0]['NamaTransaksi'];
      kdsales = cardData[0]['kdsales'];
      namasales = cardData[0]['namasales'];
      kdoutlet = cardData[0]['kdoutlet'];
      namaoutlet = cardData[0]['namaoutlet'];
      netto = cardData[0]['netto'];
      jbayar = cardData[0]['jbayar'];
      });
            isLoading = false; 
          });
        } else {
          setState(() {
            isLoading = false; 
          });
        }
      } else {
        setState(() {
          isLoading = false; 
        });
      }
    }
  } catch (error) {
    if (mounted) { 
      setState(() {
        isLoading = false; 
      });
    }
  }
}



Future<void> showConfirmationDialog(BuildContext context, String value) async {
  String text = '';

  if (value == 'R') {
    text = 'Reject';
  } else if (value == 'Y') {
    text = 'Approve';
  }

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Konfirmasi'),
        content: Text('Apakah Anda yakin ingin melakukan $text?'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await Update(value, context);
            },
            child: Text('Ya'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Tidak'),
          ),
        ],
      );
    },
  );
}














Future<void> Update(String value, BuildContext context) async {
  final String note = _noteController.text;
  if (value == 'R' && note == '') {
    alert(context, 'Jika reject note tidak boleh kosong');
  } else {
  try {
  final response = await http.post(
    Uri.parse(Link_proses_otorisasi),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'id_trans': idtrans,
      'status_app': value,
      'catatan':  note,
      'notransaksi': notransaksi,
      'tgltransaksi': tgltransaksi,
      'keterangan': keterangan,
      'level': level,
      'gudang': KdGudang,  
      'branch': KdCabang,
      'ip': ip,
      'total': total,
      'kdsales' : kdsales,
    'namasales' :namasales,
    'kdoutlet' :kdoutlet,
    'namaoutlet':namaoutlet,
    'netto' :netto,
    'jbayar' :jbayar,
      'uberprufen': await getTn(),

    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    if (jsonResponse['res'] == '1') {
   
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
           content: Text('${jsonResponse['status']}'),
          backgroundColor: Colors.green,
        ),
      );
    
/*
Get.offNamedUntil("/ListDataOtorisasi",
  arguments: {
    'id': idtrans,
    'NamaTransaksi': NamaTransaksi,
  },ModalRoute.withName("/NewOtorisasiList"));
*/
    // print('berhasil');
    } else {
       
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${jsonResponse['status']}'),
          backgroundColor: Colors.red,
        ),
      );
       
  //  print('gagal');
    
    }
       myFunction();
  } else {
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Gagal mengirim data ke server. Status code: ${response.statusCode}'),
        backgroundColor: Colors.red,
      ),
    );
       myFunction(); 
  //  print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
  }
} catch (error) { 
  print('Terjadi kesalahan: $error');
   myFunction(); 
}
Get.offNamedUntil("/ListDataOtorisasi",
  arguments: {
    'id': idtrans,
    'NamaTransaksi': NamaTransaksi,
  },ModalRoute.withName("/NewOtorisasiList"));

  }
}



void alert(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Alert'),
        content: Text(message),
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




/*
    Future<void> Update() async {
       final String note = _noteController.text;
  
  }

*/

  @override
 Widget build(BuildContext context) {
  return Scaffold(
    key: _scaffoldKey,
    appBar: AppBar(
      title: Text('Detail New Otorisasi', style: TextStyle(color: Color(0xFFf0D27f))),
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
    body: isLoading
        ? Center(
            child: CircularProgressIndicator(),
          )
        : SingleChildScrollView(
  child: Column(
    children: List.generate(
      cardData.length,
      (index) => buildCard(index),
    ),
  ),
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
    color: Colors.white,
     child:Padding(
              padding: EdgeInsets.all(5.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              buildDataRow('Jenis Transaksi', '${cardData[index]['NamaTransaksi']}'),
              buildDataRow('No Transaksi', '${cardData[index]['notransaksi']}'),
              buildDataRow('Branch', '${cardData[index]['NamaCabang']}'),
              buildDataRow('Gudang', '${cardData[index]['namagudang']}'),
              buildDataRow('Tanggal', '$formattedDate'),
              buildDataRow('Keterangan', '${cardData[index]['keterangan']}'),
              buildDataRow('Total', '$totalNumber'),
              
            ],
          ),
          
subtitle: cardData[index]['approve_status'] != null
    ? Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Status Approval:', style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: (cardData[index]['approve_status'] as List<dynamic>)
                .map((status) => Text(
                      status.toString(), // Adjust this line based on the actual structure
                      style: TextStyle(fontSize: 12),
                    ))
                .toList(),
          ),
        ],
      )
    : Container(),




        ),
                SizedBox(height: 10),

                
  
TextField(
  controller: _noteController,
  style: TextStyle(color: Color(0xFF333333)),
  maxLines: null, // Set to null for unlimited lines, or a specific number for a limited number of lines
  decoration: InputDecoration(
    filled: true,
    fillColor: Colors.white,
    hintText: 'Note',
    labelStyle: TextStyle(color: Colors.grey),
    border: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFf0D27f)),
    ),
  ),
),

 SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: () {
               /*   Navigator.of(context).pushNamed(
  "/DetailTransaksiOtorisasi",
  arguments: {
    'id_trans': '$idtrans',
    'notransaksi': '$notransaksi',
    'KdCabang': '$KdCabang',
    'total': '$total',
    'tanggal': '$tgltransaksi',
    'keterangan': '$keterangan',
  },
);*/
Get.toNamed(
  "/DetailTransaksiOtorisasi",
  arguments: {
    'id_trans': '$idtrans',
    'notransaksi': '$notransaksi',
    'KdCabang': '$KdCabang',
    'total': '$total',
    'tanggal': '$tgltransaksi',
    'keterangan': '$keterangan',
  },
);
                },
                style: ElevatedButton.styleFrom(
  backgroundColor: Color.fromARGB(255, 3, 90, 160),
  shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0), // Bentuk sudut tombol
              ),
   elevation: 5.0, // Ubah warna tombol 
  ),
   child: Padding(
              padding: const EdgeInsets.all(10.0),
  child: Text('Detail',style: TextStyle(color: Colors.white),),
              ),
              ),
            ),
          ],
        ),
 
 SizedBox(height: 10),(cardData[index]['ceklist'] == 1)
    ? Column(
        children: [
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    showConfirmationDialog(context, 'R');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 234, 65, 13),
                  ),
                  child: Text('Reject', style: TextStyle(color: Colors.white)),
                ),
              ),
          
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    showConfirmationDialog(context, 'Y');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 53, 241, 84),
                  ),
                  child: Text('Approve', style: TextStyle(color: Colors.white)),
                ),
              ),
             
            ],
          ),
        ],
      )
    : Container(),


 SizedBox(height: 10),
  SizedBox(height: 10),

      ],
    ),
      ),
  );
}




Widget buildDataRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: Table(
      columnWidths: {
        0: FlexColumnWidth(4), // Lebar kolom label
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
