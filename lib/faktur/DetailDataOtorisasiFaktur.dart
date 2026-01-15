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
  final item = cardData[index];
  return Card(
    elevation: 4,
    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         
        Text('Faktur : ${item['NoTransaksi']}', 
  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
),
          SizedBox(height: 10),
          Divider(),
          buildDataRow('Tipe', item['TextTipeOtorisasi']),
          buildDataRow('Cabang', item['NamaCabang']),
          buildDataRow('Depo', item['NamaDepo']),
          buildDataRow('Outlet', "${item['KdOutlet']} ${item['Nama']}"),
          buildDataRow('Tgl Registrasi', item['RegOutlet']),
         // buildDataRow('No Faktur', item['NoTransaksi']),
          buildDataRow('Tgl Transaksi', item['TglTrans']),
          buildDataRow('Nett Faktur', item['Netto']),
          buildDataRow('Limit Kredit', item['LimitK']),
          buildDataRow('Total Piutang', item['TotalPiutang']),
          buildDataRow('Keterangan', item['Ket']),
                buildDataRow("Flag", flag,color: flag == "Approved" ? Colors.green : Colors.red),


          SizedBox(height: 12),

          // Status Approval
          if (item['StatusApproval'] != null) ...[
            Text(
              "Status Approval",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            SizedBox(height: 6),
            ...item['StatusApproval'].map<Widget>((status) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 13,
                  color: status.toLowerCase().contains('sudah')
                      ? Colors.green
                      : Colors.red[700],
                ),
              ),
            )),
            SizedBox(height: 12),
          ],

          // Tombol Aksi
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.toNamed("/DetailOtorisasiFakturPage", arguments: {
                      'Jenis': item['Jenis'],
                      'NoTransaksi': item['NoTransaksi'],
                      'KdCabang': item['KdCabang'],
                      'KdOutlet': item['KdOutlet'],
                    });
                  },
                icon: Icon(Icons.description, color: Colors.white),
label: Text('Detail Faktur', style: TextStyle(color: Colors.white,fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Get.toNamed("/DetailOtorisasiOutletPage", arguments: {
                      'Jenis': item['Jenis'],
                      'NoTransaksi': item['NoTransaksi'],
                      'KdCabang': item['KdCabang'],
                      'KdOutlet': item['KdOutlet'],
                    });
                  },
                  icon: Icon(Icons.description, color: Colors.white),
label: Text('History Piutang', style: TextStyle(color: Colors.white,fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 16),

          // Catatan & tombol approve/reject
          if (approval_status == 2) ...[
            TextField(
              controller: _noteController,
              style: TextStyle(color: Colors.black87),
              maxLines: null,
              decoration: InputDecoration(
                labelText: 'Catatan',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => showConfirmationDialog(context, 'N'),
                     child: Text('Reject',style: TextStyle(color: Colors.white),),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => showConfirmationDialog(context, 'Y'),
                    child:  Text('Approve',style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            )
          ]
        ],
      ),
    ),
  );
}
Widget buildDataRow(String title, String? value, {Color? color}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: Text("$title", style: TextStyle(fontWeight: FontWeight.w600))),
        Expanded(
          flex: 5,
          child: Text(value ?? "-", style: TextStyle(color: color ?? Colors.black87)),
        ),
      ],
    ),
  );
}
}