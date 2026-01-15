import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
//import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:vci_001_flutter/Constants.dart';
 
class Tab1 extends StatefulWidget {
  @override
  _CardListPageState createState() => _CardListPageState();
}
class _CardListPageState extends State<Tab1> {
  bool isLoading = true;

  List<Map<String, dynamic>> stockData = [];

  String? userId;
  int start = 0; 
  int currentPage = 0;
  final int limit = 10; // atau berapa item per page
  bool isMoreDataAvailable = true;
  bool hasMoreData = true;
 // ScrollController _scrollController = ScrollController(); // Scroll controller
  bool isLoadingCode = false; 

 @override
  void initState() {
      super.initState();
     fetchCek(isLoadMore: false);
  _loadUserId();
      _scrollControllertop.addListener(() {
    if (_scrollControllertop.position.pixels ==
        _scrollControllertop.position.maxScrollExtent &&
        !isLoading &&
        isMoreDataAvailable) {
      fetchCek(isLoadMore: true);
    }
  });
  }
  @override
void dispose() {
  _scrollControllertop.dispose();
  super.dispose();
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
void _showAlert(String title, String message) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Tutup alert
            },
            child: Text("OK"),
          ),
        ],
      );
    },
  );
}



String formatCurrency(String? number) {
  if (number == null) return "-";
//  final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
final formatter = 'Rp ' + number;
  return formatter;

}


Widget _buildRow(String label, dynamic value) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: TextStyle(fontSize: 12)),
      Expanded(
        child: Text(
          "${value ?? 'N/A'}", // Jika value null, tampilkan "N/A"
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
        ),
      ),
    ],
  );
}
Future<void> fetchCek({bool isLoadMore = false}) async {
  if (!isLoadMore) {
    if (!mounted) return;
    setState(() {
      currentPage = 1;
      stockData.clear();
      isMoreDataAvailable = true;
      isLoading = true;
    });
  }

  try {
    final response = await http.post(
      Uri.parse(tracking_proposal_list),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'username': 'cicilia2310',
        "page": currentPage,
        "limit": limit.toString(),
      }),
    );

    if (!mounted) return; // <- CEK SEBELUM PENGOLAHAN

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (jsonResponse.containsKey('data') && jsonResponse['data'] is List) {
        List<Map<String, dynamic>> newData =
            List<Map<String, dynamic>>.from(jsonResponse['data']);

        if (!mounted) return; // <- CEK LAGI SEBELUM setState
        setState(() {
          isLoading = false;
          stockData.addAll(newData);
          isMoreDataAvailable = newData.length == limit;
          if (isMoreDataAvailable) currentPage++;
        });
      } else {
        if (!mounted) return;
        setState(() => isMoreDataAvailable = false);
           setState(() => isLoading = false);
      }
    } else {
      if (mounted) {
        _showAlert("Alert", "Gagal mengambil data. Status: ${response.statusCode}");
      }
    }
  } catch (e) {
    if (mounted) {
      _showAlert("Alert", "Terjadi kesalahan: $e");
    }
  } finally {
    if (mounted) {
      setState(() => isLoading = false);
    }
  }
}


final ScrollController _scrollControllertop = ScrollController(); // Controller untuk scroll
void _scrollToTop() {
    _scrollControllertop.animateTo(
      0.0,
      duration: Duration(milliseconds: 500), // Kecepatan scroll
      curve: Curves.easeInOut, // Animasi scroll
    );
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: 
      RefreshIndicator(
        onRefresh: () async {
            fetchCek(isLoadMore: false);
      
        }, child:isLoading
          ? Center(
              child: CircularProgressIndicator(), // Tampilkan loading jika masih memuat data
            )
          :SingleChildScrollView(
             controller: _scrollControllertop,
  child: Padding(
        padding: EdgeInsets.all(10.0),
        child: Column(
          children: [
          
          Container(
 // height: MediaQuery.of(context).size.height * 0.5, // Sesuaikan tinggi
  child: stockData.isNotEmpty
              ?ListView.builder(
  shrinkWrap: true,
  physics: NeverScrollableScrollPhysics(),
  itemCount: stockData.length + (isMoreDataAvailable ? 1 : 0),
  itemBuilder: (context, index) {
    if (index == stockData.length) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    var item = stockData[index];
       //  print(item['EstimasiBiaya']);
    return Card(
  elevation: 2,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(8.0),
  ),
  margin: EdgeInsets.symmetric(horizontal: 5, vertical: 8),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ListTile(
        onTap: () {
          Navigator.pushNamed(
            context,
            '/DetailTrackingProposal',
            arguments: {
              'id': item['NoProposal'],
            },
          );
        },
        title: Text(
          item['NamaProposal'] ?? "Tidak Ada Nama",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Color.fromARGB(255, 2, 119, 6),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRow("Nama Cabang", item['KdCabang']),
            _buildRow("No Proposal", item['NoProposal']),
            
            _buildRow("Tanggal", item['Tanggal']),
            _buildRow("Nama Project", item['NamaProject']),
            _buildRow("Estimasi Biaya", formatCurrency(item['EstimasiBiaya'])),
      
         //   _buildRow("Status", item['Status']),
            SizedBox(height: 10),
          ],
        ),
      ),
      ClipRRect(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(8.0),
          bottomRight: Radius.circular(8.0),
        ),
        child: Container(
          height: 6,
          color: (item['Status'] == 'Approve')
              ? Colors.green
              : Colors.grey,
        ),
      ),
    ],
  ),
);
  },
              )
 :
  
  Center(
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
    

 SizedBox(height: 65),
          ],
          
        ),
        
      ),

      
    ),
    
    ), floatingActionButton: 
    FloatingActionButton(
    onPressed: _scrollToTop, 
    backgroundColor: Colors.green, 
    child: Icon(Icons.arrow_upward, color: Colors.white),
  ), 
);
    
  }
}
