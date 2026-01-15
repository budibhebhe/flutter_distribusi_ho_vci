import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';

class DetailOtorisasiFakturPage extends StatefulWidget {
  @override
  _DetailOtorisasiFakturPageState createState() =>
      _DetailOtorisasiFakturPageState();
}

class _DetailOtorisasiFakturPageState
    extends State<DetailOtorisasiFakturPage> {
       bool isLoading = true; 
  List<Map<String, dynamic>> cardData = [];
  late String jenis;
  late String noTransaksi;
  late String kdCabang;
  late String kdOutlet;

  late String tanggal = '';
  late String nopo = '';
  late String salesman = '';
  late String total = '';
  late String cdis = '';
  late String ppn = '';
  late String netto = '';


 @override
   void didChangeDependencies() {
    super.didChangeDependencies();
    final arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    jenis = arguments['Jenis'];
    noTransaksi = arguments['NoTransaksi'];
    kdCabang = arguments['KdCabang'];
    kdOutlet = arguments['KdOutlet'];
    myFunction();
  }





  Future<void> myFunction() async {
    try {
      final response = await http.post(
        Uri.parse(Link_detail_otorisasi_faktur),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user': await getUserId(),
          'vci': token,
          'Jenis': jenis,
          'NoTransaksi': noTransaksi,
          'cabang': kdCabang,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == '1') {
          setState(() {
            cardData = List<Map<String, dynamic>>.from(jsonResponse['data']);
            tanggal = jsonResponse['TglTrans'];
            nopo =jsonResponse['NoPO'];
            salesman =jsonResponse['NamaSls'];
            total =jsonResponse['total'];
            cdis =jsonResponse['cdis'];
            ppn =jsonResponse['ppn'];
            netto =jsonResponse['netto'];
             isLoading = false; 
          });
           
        } else {
          print('Gagal mendapatkan data. Status: ${jsonResponse['message']}');
                 setState(() {
                  isLoading = false; 
          });
        }
      } else {
        print(
            'Gagal mengirim data ke server. Status code: ${response.statusCode}');
                   setState(() {
                  isLoading = false; 
          });
      }
    } catch (error) {
      print('Error: $error');
             setState(() {
                  isLoading = false; 
          });
    }
  }

  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Detail Otorisasi Faktur', style: TextStyle(color: Color(0xFFf0D27f))),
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
              child: CircularProgressIndicator(), // Tampilkan loading jika masih memuat data
            )
          :SingleChildScrollView(
      child: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: EdgeInsets.all(5),
            padding: EdgeInsets.all(5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10),
                infoHeader('No Faktur', '$noTransaksi'),
                infoHeader('Tanggal', '$tanggal'),
                infoHeader('No.PO', '$nopo'),
                infoHeader('Salesman', '$salesman'),
              ],
            ),
          ),
          Container( margin: EdgeInsets.only(left: 10.0),child: Text("Faktur",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14.0,),
              textAlign: TextAlign.left,),),
          Container(
            margin: EdgeInsets.all(8),
            child: Table(
              border: TableBorder.all(),
              children: [
                if (cardData.isNotEmpty) buildHeaderRow(), // Baris header tabel
                ...buildBodyRows(), // Baris body tabel
              ],
            ),
          ),

           Container(
            //margin: EdgeInsets.all(5),
            padding: EdgeInsets.all(5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10),
                infoFooter('Netto', '$total'),
                infoFooter('PPN', '$ppn'),
                infoFooter('Cash Disc', '$cdis'),
                infoFooter('Total', '$netto'),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}


  TableRow buildHeaderRow() {
    // Mengambil nama kolom dari keys di map pertama dalam cardData
    List<String> columnNames = cardData[0].keys.toList();

    return TableRow(
      children: columnNames.map((columnName) {
        return TableCell(
          child: Center(
             child: Container(
              padding: EdgeInsets.all(3),
            child: Text(
              columnName,
              style: TextStyle(fontWeight: FontWeight.bold,fontSize: 10.0),
            ),
          ),
            ),
        );
      }).toList(),
    );
  }

List<TableRow> buildBodyRows() {
  return cardData.map((data) {
    return TableRow(
      children: data.values.toList().asMap().entries.map((entry) {
        final index = entry.key;
        final value = entry.value;

        return TableCell(
          child: Align(
            alignment: (index >= 1 && index <= 3) ? Alignment.centerRight: Alignment.centerLeft,
             child: Container(
              padding: EdgeInsets.all(5),
            child: Text(
              value.toString(),
              style: TextStyle(fontSize: 10.0),
            ),
          ),
          ),
        );
      }).toList(),
    );
  }).toList();
}

}



Widget infoHeader(String label, String value) {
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


Widget infoFooter(String label, String value) {
  return Padding(
    
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: Table(
     border: TableBorder(
      bottom: BorderSide(
        color: Colors.black, // Adjust the color as needed
        width: 1.0, // Adjust the width as needed
        style: BorderStyle.solid,
      ),
    ),
    columnWidths: {
      0: FlexColumnWidth(5), // Lebar kolom label
      1: FlexColumnWidth(5), // Lebar kolom pembatas ":"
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
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                 child: Align(
                 alignment:  Alignment.centerRight,
                child: Text(
                  '$value',
                  style: TextStyle(),
                ),
              ),
               ),
            ),
          ],
        ),
      ],
    ),
  );
}


/*

void main() {
  runApp(MaterialApp(
    home: DetailOtorisasiFakturPage(),
  ));
}
*/