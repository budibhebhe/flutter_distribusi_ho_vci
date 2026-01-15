import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';

class DetailOtorisasiOutletPage extends StatefulWidget {
  @override
  _DetailOtorisasiOutletPageState createState() => _DetailOtorisasiOutletPageState();
}


class _DetailOtorisasiOutletPageState extends State<DetailOtorisasiOutletPage> {
  
  late String jenis;
  late String noTransaksi;
  late String kdCabang;
  late String kdOutlet;
 bool isLoading = true;
  List<Map<String, dynamic>> Datafaktur = [];
  late String total_piutang_faktur ='';
   late String total_bayar_faktur ='';
    late String total_sisa_faktur ='';


    List<Map<String, dynamic>> Dataretur = [];
  late String total_piutang_retur ='';
   late String total_bayar_retur ='';
    late String total_sisa_retur ='';


     List<Map<String, dynamic>> Datagiro = [];
  late String total_giro ='';

  List<Map<String, dynamic>> Datapembayaran = [];
late String total_pembayaran ='';


  late String total_all ='';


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
        Uri.parse(Link_detail_history_piutang),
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
          'outlet': kdOutlet,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == '1') {
          setState(() {
            //faktur
            Datafaktur = List<Map<String, dynamic>>.from(jsonResponse['faktur']);
            total_piutang_faktur=(jsonResponse['Total_Piutang_f']);
            total_bayar_faktur=(jsonResponse['Total_Bayar_f']);
            total_sisa_faktur=(jsonResponse['Sisa_f']);

            //faktur
            Dataretur = List<Map<String, dynamic>>.from(jsonResponse['retur']);
            total_piutang_retur=(jsonResponse['Total_Piutang_r']);
            total_bayar_retur=(jsonResponse['Total_Bayar_r']);
            total_sisa_retur=(jsonResponse['Sisa_r']);

            //faktur
            Datagiro = List<Map<String, dynamic>>.from(jsonResponse['giro']);
            total_giro=(jsonResponse['Total_giro']);


             Datapembayaran = List<Map<String, dynamic>>.from(jsonResponse['pembayaran']);
            total_pembayaran=(jsonResponse['Total_pembayaran']);
           


             total_all=(jsonResponse['Total_all']);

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
      title: Text('History Piutang', style: TextStyle(color: Color(0xFFf0D27f))),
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
          Container( margin: EdgeInsets.only(left: 10.0),child: Text("Faktur",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14.0,),
                textAlign: TextAlign.left,),),
          Container(
            margin: EdgeInsets.all(5),
            child: Table(
             border: TableBorder.all(),
              children: [
                if (Datafaktur.isNotEmpty) buildHeaderRowfaktur(), // Baris header tabel
                ...buildBodyRowfaktur(),buildFooterRowfaktur(), // Baris body tabel
              ],
            ),
          ),

           Container( margin: EdgeInsets.only(left: 10.0),child: Text("Retur",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14.0,),
                textAlign: TextAlign.left,),),
          Container(
            margin: EdgeInsets.all(5),
            child: Table(
             border: TableBorder.all(),
              children: [
                if (Dataretur.isNotEmpty) buildHeaderRowretur(), // Baris header tabel
                ...buildBodyRowretur(),buildFooterRowretur(), // Baris body tabel
              ],
            ),
          ),

           Container( margin: EdgeInsets.only(left: 10.0),child: Text("Giro",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14.0,),
                textAlign: TextAlign.left,),),
          Container(
            margin: EdgeInsets.all(5),
            child: Table(
             border: TableBorder.all(),
              children: [
                if (Datagiro.isNotEmpty) buildHeaderRowgiro(), // Baris header tabel
                ...buildBodyRowgiro(),buildFooterRowgiro(), // Baris body tabel
              ],
            ),
          ),
  Container(
            margin: EdgeInsets.all(5),
            padding: EdgeInsets.all(5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 10),
                infoall()
              ],
            ),
          ),
         Container( margin: EdgeInsets.only(left: 10.0),child: Text("Pembayaran 2 Bulan Terakhir",style: TextStyle(fontWeight: FontWeight.bold,fontSize: 14.0,),
                textAlign: TextAlign.left,),),
          Container(
            margin: EdgeInsets.all(5),
            child: Table(
            border: TableBorder.all(),
            children: [
                if (Datapembayaran.isNotEmpty) buildHeaderRowpembayaran(), // Baris header tabel
                ...buildBodyRowpembayaran(),buildFooterRowpembayaran(), // Baris body tabel
              ],
            ),
          ),

          
      
        ],
      ),
    ),
  );
}


  TableRow buildHeaderRowfaktur() {
    // Mengambil nama kolom dari keys di map pertama dalam Datafaktur
    List<String> columnNames = Datafaktur[0].keys.toList();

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

List<TableRow> buildBodyRowfaktur() {
  return Datafaktur.map((data) {
    return TableRow(
      children: data.values.toList().asMap().entries.map((entry) {
        final index = entry.key;
        final value = entry.value;

        return TableCell(
          child: Align(
            alignment: (index >= 3 && index <= 5) ? Alignment.centerRight: Alignment.centerLeft,
             child: Container(
              padding: EdgeInsets.all(5),
            child: Text(
              value.toString(),
              style: TextStyle(fontSize: 8.0),
            ),
          ),
          ),
        );
      }).toList(),
    );
  }).toList();
}
TableRow buildFooterRowfaktur() {
  List<String> footerValues = ['Total', '', '', total_piutang_faktur, total_bayar_faktur, total_sisa_faktur];

  return TableRow(
    children: List.generate(6, (index) {
        return TableCell(
          child: Align(
             alignment: (index >= 3 && index <= 5) ? Alignment.centerRight: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.all(3),
              child: Text(
                footerValues[index],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 8.0,
                ),
            
              ),
            ),
          ),
        );
      
    }),
  );
}



TableRow buildHeaderRowretur() {
    // Mengambil nama kolom dari keys di map pertama dalam Dataretur
    List<String> columnNames = Dataretur[0].keys.toList();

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

List<TableRow> buildBodyRowretur() {
  return Dataretur.map((data) {
    return TableRow(
      children: data.values.toList().asMap().entries.map((entry) {
        final index = entry.key;
        final value = entry.value;

        return TableCell(
          child: Align(
            alignment: (index >= 3 && index <= 5) ? Alignment.centerRight: Alignment.centerLeft,
             child: Container(
              padding: EdgeInsets.all(5),
            child: Text(
              value.toString(),
              style: TextStyle(fontSize: 8.0),
            ),
          ),
          ),
        );
      }).toList(),
    );
  }).toList();
}

TableRow buildFooterRowretur() {
  List<String> footerValues = ['Total', '', '', total_piutang_retur, total_bayar_retur, total_sisa_retur];

  return TableRow(
    children: List.generate(6, (index) {
        return TableCell(
          child: Align(
             alignment: (index >= 3 && index <= 5) ? Alignment.centerRight: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.all(3),
              child: Text(
                footerValues[index],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 8.0,
                ),
            
              ),
            ),
          ),
        );
      
    }),
  );
}





TableRow buildHeaderRowgiro() {
    // Mengambil nama kolom dari keys di map pertama dalam Dataretur
    List<String> columnNames = Datagiro[0].keys.toList();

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

List<TableRow> buildBodyRowgiro() {
  return Datagiro.map((data) {
    return TableRow(
      children: data.values.toList().asMap().entries.map((entry) {
        final index = entry.key;
        final value = entry.value;

        return TableCell(
          child: Align(
            alignment: (index >= 2 && index <= 3) ? Alignment.centerRight: Alignment.centerLeft,
             child: Container(
              padding: EdgeInsets.all(5),
            child: Text(
              value.toString(),
              style: TextStyle(fontSize: 8.0),
            ),
          ),
          ),
        );
      }).toList(),
    );
  }).toList();
}

TableRow buildFooterRowgiro() {
  List<String> footerValues = ['Total', '', '',total_giro];

  return TableRow(
    children: List.generate(4, (index) {
        return TableCell(
          child: Align(
             alignment: (index >= 2 && index <= 3) ? Alignment.centerRight: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.all(3),
              child: Text(
                footerValues[index],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 8.0,
                ),
            
              ),
            ),
          ),
        );
      
    }),
  );
}





TableRow buildHeaderRowpembayaran() {
    // Mengambil nama kolom dari keys di map pertama dalam Datapembayaran
    List<String> columnNames = Datapembayaran[0].keys.toList();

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

List<TableRow> buildBodyRowpembayaran() {
  return Datapembayaran.map((data) {
    return TableRow(
      children: data.values.toList().asMap().entries.map((entry) {
        final index = entry.key;
        final value = entry.value;

        return TableCell(
          child: Align(
            alignment: (index >= 3 && index <= 5) ? Alignment.centerRight: Alignment.centerLeft,
             child: Container(
              padding: EdgeInsets.all(5),
            child: Text(
              value.toString(),
              style: TextStyle(fontSize: 8.0),
            ),
          ),
          ),
        );
      }).toList(),
    );
  }).toList();
}
TableRow buildFooterRowpembayaran() {
  List<String> footerValues = ['Total', '', '', '','' , total_pembayaran];

  return TableRow(
    children: List.generate(6, (index) {
        return TableCell(
          child: Align(
             alignment: (index >= 3 && index <= 5) ? Alignment.centerRight: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.all(3),
              child: Text(
                footerValues[index],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 8.0,
                ),
            
              ),
            ),
          ),
        );
      
    }),
  );
}




Widget infoall() {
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
                  'Faktur - Retur + Giro',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 8.0),
                ),
              ),
            ),
            TableCell(
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                 child: Align(
                 alignment:  Alignment.centerRight,
                child: Text(
                  total_all,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 8.0),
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




}


