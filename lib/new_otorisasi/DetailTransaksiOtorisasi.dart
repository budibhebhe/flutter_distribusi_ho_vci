import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'package:intl/intl.dart';


class DetailTransaksiOtorisasi extends StatefulWidget {
  @override
  _DetailTransaksiOtorisasiState createState() => _DetailTransaksiOtorisasiState();
}


class _DetailTransaksiOtorisasiState extends State<DetailTransaksiOtorisasi> {
  
  late String id_trans;
  late String notransaksi;
  late String KdCabang;
   late String tanggal;
    late String total;

    late String keterangan;
     final numberFormat = NumberFormat('#,##0', 'id_ID');

  late String totalNumber;
  bool isLoading = true;
     List<Map<String, dynamic>> DataTabel = [];

 @override
    void didChangeDependencies() {
    super.didChangeDependencies();
    final arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    id_trans = arguments['id_trans'];
    notransaksi = arguments['notransaksi'];
    KdCabang = arguments['KdCabang'];
    tanggal = arguments['tanggal'];
    total = arguments['total'];
    keterangan = arguments['keterangan'];
    myFunction();
  }





  Future<void> myFunction() async {
    try {
      final response = await http.post(
        Uri.parse(Link_detail_transaksi),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user': await getUserId(),
          'vci': token,
          'id_trans': id_trans,
          'notransaksi': notransaksi,
          'branch': KdCabang,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == '1') {
          setState(() {
            //faktur
            DataTabel = List<Map<String, dynamic>>.from(jsonResponse['data']);
        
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
    totalNumber = numberFormat.format(double.parse(total));
  return Scaffold(
    appBar: AppBar(
      title: Text('Detail Transaksi Header', style: TextStyle(color: Color(0xFFf0D27f))),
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
    
    body:  isLoading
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
                infoHeader('Nomor Dokumen', '$notransaksi'),
                infoHeader('Tanggal', '$tanggal'),
                infoHeader('Keterangan', '$keterangan'),
                infoHeader('Total', '$totalNumber'),
              ],
            ),
          ),
SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Column(
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Column(
          children: [
            Container(
              margin: EdgeInsets.all(5),
              child: Table(
               columnWidths: DataTabel.isNotEmpty
      ? {
          for (int i = 0; i < DataTabel[0].keys.length; i++)
            i: FixedColumnWidth(100.0), // Ganti lebar kolom sesuai kebutuhan
        }
      : {},
                border: TableBorder.all(),
                children: [
                  if (DataTabel.isNotEmpty) buildHeaderRow(), // Baris header tabel
                  ...buildBodyRow(), // Baris body tabel
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  ),
),

          

         
        
        ],
      ),
    ),
  );
}


  TableRow buildHeaderRow() {
    // Mengambil nama kolom dari keys di map pertama dalam Datafaktur
    List<String> columnNames = DataTabel[0].keys.toList();

    return TableRow(
      children: columnNames.map((columnName) {
        return TableCell(
          child: Center(
             child: Container(
              padding: EdgeInsets.all(3),
            child: Text(
              columnName,
              style: TextStyle(fontWeight: FontWeight.bold,fontSize: 8.0),
            ),
          ),
            ),
        );
      }).toList(),
    );
  }




List<TableRow> buildBodyRow() {
  final numberFormat = NumberFormat('#,##0', 'id_ID');


  return DataTabel.map((data) {
    return TableRow(
      children: data.values.toList().asMap().entries.map((entry) {
        final value = entry.value;
        final isNumberString = double.tryParse(value) != null;

        return TableCell(
          child: Align(
            alignment: isNumberString ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.all(5),
              child: Text(
                isNumberString
                    ? numberFormat.format(double.parse(value))
                    : value,
                style: TextStyle(fontSize: 8.0),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }).toList();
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





}


