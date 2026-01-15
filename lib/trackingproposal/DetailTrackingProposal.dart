import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
//import 'package:get/get.dart';

class DetailTrackingProposal extends StatefulWidget {
  @override
  _DetailTrackingProposal createState() => _DetailTrackingProposal();
  
}
class _DetailTrackingProposal extends State<DetailTrackingProposal> {
bool canApprove = false;
  final TextEditingController _noteController = TextEditingController();
  TextEditingController tanggalPenggunaanControllerAdd = TextEditingController();
  TextEditingController dariControllerAdd = TextEditingController();
  TextEditingController keControllerAdd = TextEditingController();


     
final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? userId;
 bool isLoading = true;
  List<dynamic> proposalData = [];
  List<Map<String, dynamic>> detailList = [];
   List<Map<String, dynamic>> approvalList = [];
   List<Map<String, dynamic>> pendingApprovalList = [];

  late String itemId;
  late String noProposal;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      itemId = arguments['id'] ?? '';  
    _loadUserId();
    myFunction();
  }

  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

    Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString("user_id");
    setState(() {
      userId = id;
    });
  }
/*
 Future<void> myFunction() async {
setState(() {
  isLoading = true;
  canApprove = false;
});

 
  try {
    final response = await http.post(
      Uri.parse(tracking_proposal_approval_detail),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'noproposal': itemId,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      if (jsonResponse['status'] == 'success') {
        setState(() {
        
          proposalData = [jsonResponse['data']];
detailList = List<Map<String, dynamic>>.from(jsonResponse['data']['detail_proposal']);
approvalList = List<Map<String, dynamic>>.from(jsonResponse['data']['pending_approval']);
pendingApprovalList = List<Map<String, dynamic>>.from(jsonResponse['data']['pending_approval']);


  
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
  
    if (isLoading) {
      myFunction();
    }
  }
}


*/



Future<void> myFunction() async {
  setState(() {
    isLoading = true;
    canApprove = false; // Reset di awal
  });

  try {
    final response = await http.post(
      Uri.parse(tracking_proposal_approval_detail),
      headers: {
        'Accept':'application/json',
        'Content-Type':'application/json',
      },
      body: json.encode({'noproposal': itemId}),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body) as Map<String, dynamic>;
      if (jsonResponse['status'] == 'success') {
        final data = jsonResponse['data'] as Map<String, dynamic>;
        final newApprovalList = List<Map<String, dynamic>>.from(data['pending_approval']);

        setState(() {
          detailList = List<Map<String, dynamic>>.from(data['detail_proposal']);
          approvalList = newApprovalList;
          pendingApprovalList = newApprovalList;
          // Opsi: aktifkan tombol jika masih ada pending approval dan cocok user
          canApprove = newApprovalList.any((a) =>
             a['username'] == userId && a['status_approval'] == "Belum Approve"
          );
          isLoading = false;
        });
      } else {
        print('Gagal: ${jsonResponse['message']}');
        setState(() {
          isLoading = false;
        });
      }
    } else {
      print('Server error: ${response.statusCode}');
      setState(() {
        isLoading = false;
      });
    }
  } catch (e) {
    print('Error: $e');
    setState(() {
      isLoading = false;
    });
  }
}











Future<void> Update(String value, BuildContext context) async {
  final String note = _noteController.text;
  


  if (value == 'N' && note.isEmpty) {
    return alert(context, 'Jika reject note tidak boleh kosong');
  }

  try {
    final response = await http.post(
      Uri.parse(tracking_proposal_approval),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'username': 'herlany1208',
        'noproposal': itemId,
        'status_approval': value == 'Y' ? 'approve' : 'notapprove',
        'reason': note,
      }),
    );
  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    if (jsonResponse['success'] == true) {
      //   
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
           content: Text('Berhasil'),
          backgroundColor: Colors.green,
        ),
      );
       myFunction(); 
      print('berhasil');
    } else {
        // myFunction();
      ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text('Gagal approval'),
          backgroundColor: Colors.red,
        ),
      );
       myFunction();
      print('gagal');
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





Widget buildCard(int index) {
  var item = detailList[index];
// Cek apakah user login ada di list pending approval
bool canApprove = approvalList.any((a) =>
    a['username'] == 'herlany1208' && a['status_approval'] == "Belum Approve");

  return Card(
    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item['NamaProposal'] ?? "-", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Divider(),

          _buildRow("Cabang", item['NamaCabang']),
          _buildRow("No Proposal", item['NoProposal']),
          _buildRow("Tanggal", item['Tanggal']),
          _buildRow("Project", item['NamaProject']),
          _buildRow("Estimasi Biaya", formatCurrency(item['EstimasiBiaya'])),
          _buildRow("Periode", "${item['PeriodeProgAwl']} s/d ${item['PeriodeProgAkh']}"),
          _buildRow("Tujuan", item['Tujuan']),
          _buildRow("Sasaran", item['sasaran']),
      //    _buildRow("No PUM", item['noPum']),
          _buildRow("Realisasi Biaya", formatCurrency(item['realisasi_biaya'])),
          _buildRow("Realisasi Tipe", item['realisasi_tipe']),
          _buildRow("Status", item['Status'],  color: item['Status'] == "Approve" ? Colors.green : Colors.red),

          SizedBox(height: 16),
          Text("Pending Approval", style: TextStyle(fontWeight: FontWeight.bold)),
          Divider(),
          ...buildApprovalList(list: approvalList, isPending: true),

          SizedBox(height: 16),
          Text("History Approval", style: TextStyle(fontWeight: FontWeight.bold)),
          Divider(),
          ...buildApprovalList(list: approvalList, isPending: false),

    
             SizedBox(height: 16),

             if (canApprove) ...[

 Text("Action", style: TextStyle(fontWeight: FontWeight.bold)),
 
          Divider(),
TextField(
  controller: _noteController,
  maxLines: 3,
  decoration: InputDecoration(
    labelText: "Catatan (wajib jika Reject)",
    hintText: "Tulis alasan penolakan...",
    labelStyle: TextStyle(color: Colors.grey[800], fontWeight: FontWeight.w500),
    hintStyle: TextStyle(color: Colors.grey[500]),
    filled: true,
    fillColor: Colors.grey[100],
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
  ),
  style: TextStyle(fontSize: 14),
),

SizedBox(height: 20),



Row(
  children: [
    Expanded(
      child: ElevatedButton.icon(
           onPressed: () => showConfirmationDialog(context, 'N'),
        icon: Icon(Icons.cancel, size: 18),
        label: Text("Reject"),
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.redAccent,
          padding: EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
      ),
    ),
    SizedBox(width: 12),
    Expanded(
      child: ElevatedButton.icon(
           onPressed: () => showConfirmationDialog(context, 'Y'),
        icon: Icon(Icons.check_circle, size: 18),
        label: Text("Approve"),
        style: ElevatedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.green,
          padding: EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
      ),
    ),
  ],
),

SizedBox(height: 20),
        ],
        ],
      ),
    ),
  );
}



Widget _buildRow(String title, String? value, {Color? color}) {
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

String formatCurrency(String? number) {
  if (number == null) return "-";
  final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  return formatter.format(int.tryParse(number) ?? 0);
}

List<Widget> buildApprovalList({required List<Map<String, dynamic>> list, required bool isPending}) {
  if (list.isEmpty) {
    return [Text("Tidak ada data.", style: TextStyle(color: Colors.grey))];
  }

  return list.map((approval) {
    if (isPending && approval['status_approval'] != "Belum Approve") return SizedBox.shrink();
    if (!isPending && approval['status_approval'] == "Belum Approve") return SizedBox.shrink();

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        approval['status_approval'] == "Sudah Approve" ? Icons.check_circle : Icons.hourglass_bottom,
        color: approval['status_approval'] == "Sudah Approve" ? Colors.green : Colors.orange,
      ),
      title: Text(approval['user_fullname']),
      subtitle: approval['approve_date'] != null
    ? Text(approval['approve_date'])
    : Text('Tidak ada tanggal approve'),
      trailing: Text(approval['status_approval']),
    );
  }).toList();
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
       key: _scaffoldKey,
       appBar: AppBar(
        title: Text('Detail Tracking Proposal',style: TextStyle(color:Color(0xFFf0D27f))),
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
            detailList = [];
          });
          await myFunction();
        }, child:isLoading
          ? Center(
              child: CircularProgressIndicator(), // Tampilkan loading jika masih memuat data
            )
          :ListView.builder(
        itemCount: detailList.length,
        itemBuilder: (context, index) {
          return buildCard(index);
        },
      ),
      
       ),
    );
  }
}