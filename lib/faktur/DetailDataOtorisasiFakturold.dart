import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'package:get/get.dart';

class DetailDataOtorisasiFaktur extends StatefulWidget {
  @override
  _OtorisasiFakturState createState() => _OtorisasiFakturState();
}
class _OtorisasiFakturState extends State<DetailDataOtorisasiFaktur> {
TextEditingController _noteController = TextEditingController();
final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();



 bool isLoading = true;
  List<dynamic> cardData = [];
  late String itemId;
  late int approval_status;
  late String flag;
  late String angka_level;

  late String KdCabang;
  late String Jenis;
  late String NoTransaksi;
  late String KdOutlet;
  late String TglTrans;
  late String Netto;
  late String LimitK;
  late String NilaiPiutang;
  late String TotalPiutang;
  late String KdDepo;
  late String Ket;
  late String KdSales;
  late String TipeOtorisasi;
  late String ip;
   

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Dapatkan nilai itemId dari argumen
   // itemId = ModalRoute.of(context)!.settings.arguments as String;
      Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    //if (arguments != null) {
      itemId = arguments['id'] ?? '';
      KdCabang = arguments['KdCabang'] ?? '';
      Jenis = arguments['Jenis'] ?? '';
      NoTransaksi = arguments['NoTransaksi'] ?? '';
      KdOutlet = arguments['KdOutlet'] ?? '';
      TglTrans = arguments['TglTrans'] ?? '';
      Netto = arguments['Netto'] ?? '';
      LimitK = arguments['LimitK'] ?? '';
      NilaiPiutang = arguments['NilaiPiutang'] ?? '';
      TotalPiutang = arguments['TotalPiutang'] ?? '';
      KdDepo = arguments['KdDepo'] ?? '';
      Ket = arguments['Ket'] ?? '';
      KdSales = arguments['KdSales'] ?? '';
      TipeOtorisasi = arguments['TipeOtorisasi'] ?? '';
      ip = arguments['ip'] ?? '';
    //}
  

// You can use these values in your widget tree or perform any logic based on them

    myFunction();
  }

  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

 Future<void> myFunction() async {
  try {
    final response = await http.post(
      Uri.parse(Link_detail_otorisasi),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'user': await getUserId(),
        'vci': token,
        'id': itemId,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (jsonResponse['status'] == '1') {
        setState(() {
          cardData = List<Map<String, dynamic>>.from(jsonResponse['data']);
          approval_status = jsonResponse['Approval'];
          flag = jsonResponse['Flag'];
          angka_level = jsonResponse['angka_level'];
          isLoading = false;
        });
      } else {
        print('Gagal mendapatkan data. Status: ${jsonResponse['message']}');
        setState(() {
          isLoading = false;
        });
      }

      // Tambahkan kondisi berhenti untuk menghentikan rekursi ketika isLoading sudah false
      if (isLoading) {
        myFunction();
      }
    } else {
      print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
      setState(() {
        isLoading = false;
      });
    }
  } catch (error) {
    print('Error: $error');
    
    // Tambahkan kondisi berhenti untuk menghentikan rekursi ketika isLoading sudah false
    if (isLoading) {
      myFunction();
    }
  }
}



 


Future<void> showConfirmationDialog(BuildContext context, String value) async {
  String text = '';

  if (value == 'N') {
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
  

  if (value == 'N' && note == '') {
    alert(context, 'Jika reject note tidak boleh kosong');
  } else {
  try {
  final response = await http.post(
    Uri.parse(Link_approval_faktur),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'id': itemId,
      'KdCabang': KdCabang,
      'Jenis': Jenis,
      'NoTransaksi': NoTransaksi,
      'KdOutlet': KdOutlet,
      'TglTrans': TglTrans,
      'Netto': Netto,
      'LimitK': LimitK,
      'NilaiPiutang': NilaiPiutang,
      'TotalPiutang': TotalPiutang,
      'KdDepo': KdDepo,
      'Ket': Ket,
      'KdSales': KdSales,
      'TipeOtorisasi': TipeOtorisasi,
      'ip': ip,
      'note': note,
      'angka_level' : angka_level,
      'val' : value,
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    if (jsonResponse['status'] == '1') {
      //   
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
           content: Text('${jsonResponse['msg']}'),
          backgroundColor: Colors.green,
        ),
      );
       myFunction(); 
     // print('berhasil');
    } else {
        // myFunction();
      ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('${jsonResponse['msg']}'),
          backgroundColor: Colors.red,
        ),
      );
       myFunction();
    //  print('gagal');
    }
  } else {
      // myFunction();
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
  myFunction();
  print('Terjadi kesalahan: $error');
}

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
        title: Text('Detail otorisasi',style: TextStyle(color:Color(0xFFf0D27f))),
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
      body: 
      RefreshIndicator(
        onRefresh: () async {
          setState(() {
            isLoading = true;
            cardData = [];
          });
          await myFunction();
        }, child:isLoading
          ? Center(
              child: CircularProgressIndicator(), // Tampilkan loading jika masih memuat data
            )
          :ListView.builder(
        itemCount: cardData.length,
        itemBuilder: (context, index) {
          return buildCard(index);
        },
      ),
       ),
    );
  }


Widget buildCard(int index) {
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
          SizedBox(height: 10),
          buildDataRow('Tipe', '${cardData[index]['TextTipeOtorisasi']}'),
          buildDataRow('Cabang', '${cardData[index]['NamaCabang']}'),
          buildDataRow('Depo', '${cardData[index]['NamaDepo']}'),
          buildDataRow('Outlet', '${cardData[index]['KdOutlet']} ${cardData[index]['Nama']}'),
          buildDataRow('Tgl Registrasi', '${cardData[index]['RegOutlet']}'),
          buildDataRow('No Faktur', '${cardData[index]['NoTransaksi']}'),
          buildDataRow('Tgl Transaksi', '${cardData[index]['TglTrans']}'),
          buildDataRow('Nett Faktur', '${cardData[index]['Netto']}'),
          buildDataRow('Limit Kredit', '${cardData[index]['LimitK']}'),
          buildDataRow('Total Piutang', '${cardData[index]['TotalPiutang']}'),
          buildDataRow('Keterangan', '${cardData[index]['Ket']}'),
          buildDataRow('Flag', flag),
        ],
      ),
      subtitle: cardData[index]['StatusApproval'] != null
              ? 
              
          
              Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
     SizedBox(height: 8),
      Text("Status Approval ", style: TextStyle(
                        color: Colors.blueGrey,fontSize: 16, fontWeight: FontWeight.bold)),
    SizedBox(height: 8),
    for (String status in cardData[index]['StatusApproval'])
     Text(
    status,
    style: TextStyle(
      fontSize: 12,
      color: status.toLowerCase().contains('sudah') ? Colors.green : Color.fromARGB(255, 176, 2, 2),
    ),
  ),
  ],
) : Container(),
        ),
        SizedBox(height: 10),
       
        Row(
          children: [
            Expanded(
             child: ElevatedButton(
  onPressed: () {
Get.toNamed(
  "/DetailOtorisasiFakturPage",
  arguments: {
    'Jenis': cardData[index]['Jenis'],
    'NoTransaksi': cardData[index]['NoTransaksi'],
    'KdCabang': cardData[index]['KdCabang'],
    'KdOutlet': cardData[index]['KdOutlet'],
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
  child: Text('Detail Faktur',style: TextStyle(color: Colors.white),),
              ),
),

            ),
            SizedBox(width: 8),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
Get.toNamed(
  "/DetailOtorisasiOutletPage",
  arguments: {
    'Jenis': cardData[index]['Jenis'],
    'NoTransaksi': cardData[index]['NoTransaksi'],
    'KdCabang': cardData[index]['KdCabang'],
    'KdOutlet': cardData[index]['KdOutlet'],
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
  child: Text('History Piutang',style: TextStyle(color: Colors.white),),
              ),
              ),
            ),
          ],
        ),
        


         SizedBox(height: 10),
   if (approval_status==2)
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


         if (approval_status==2)
           Row(
          children: [
            Expanded(
             child: ElevatedButton(
  onPressed: () {
    showConfirmationDialog(context, 'N');
  },
  style: ElevatedButton.styleFrom(
  backgroundColor: Color.fromARGB(255, 234, 65, 13), // Ubah warna tombol sesuai keinginan Anda
  ),
  child: Text('Reject',style: TextStyle(color: Colors.white),),
),

            ),
            SizedBox(width: 8),
          ],
        ),
 SizedBox(height: 10),




  if (approval_status==2)
           Row(
          children: [
            Expanded(
             child: ElevatedButton(
   onPressed: () {
    showConfirmationDialog(context, 'Y');
  },
  style: ElevatedButton.styleFrom(
  backgroundColor: Color.fromARGB(255, 53, 241, 84), // Ubah warna tombol sesuai keinginan Anda
  ),
  child: Text('Approve',style: TextStyle(color: Colors.white),),
),

            ),
            SizedBox(width: 8),
          ],
        ),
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
