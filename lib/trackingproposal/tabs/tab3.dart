import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:vci_001_flutter/Constants.dart';

class Tab3 extends StatefulWidget {
  @override
  _CardListPageState createState() => _CardListPageState();
}
class _CardListPageState extends State<Tab3> {
  
  bool isLoading = true;
  TextEditingController dateControllerStart = TextEditingController();
  TextEditingController dateControllerEnd = TextEditingController();
  TextEditingController proposalControler1 = TextEditingController();
  TextEditingController proposalControler2 = TextEditingController();
  List<Map<String, dynamic>> stockData = [];
  String? selectedBranch;
  List<Map<String, dynamic>> branches = [];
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
    fetchBranches();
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
  dateControllerStart.dispose();
  dateControllerEnd.dispose();
  proposalControler1.dispose();
  proposalControler2.dispose();
  super.dispose();
}

Future<void> fetchBranches() async {
  if (mounted) {
  setState(() => isLoading = true); 
  }
  try {
    final response = await http.get(Uri.parse(
        'http://marketing.vci.co.id/marketingho/index.php/api/api_get_cabang'));

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (jsonResponse.containsKey('data') && jsonResponse['data'] is List) {
          if (mounted) {
        setState(() {
          branches = List<Map<String, dynamic>>.from(jsonResponse['data']);
          isLoading = false;
        });
          }
      } else {
        print("Error: 'data' tidak ditemukan atau bukan List!");
          if (mounted) {
        setState(() => isLoading = false);
          }
      }
    } else {
      print("Error: Response status ${response.statusCode}");
        if (mounted) {
      setState(() => isLoading = false);
        }
    }
  } catch (e) {
    print("Error: $e");
      if (mounted) {
    setState(() => isLoading = false);
      }
  }
}

  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
      if (!mounted) return;
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
        if(mounted){
 
       // controller.text = DateFormat('yyyy-MM-dd').format(picked);
       dateControllerStart.text = DateFormat('dd-MM-yyyy').format(picked);
    
        }
    }
  }

   Future<void> _selectDate1(BuildContext context, TextEditingController controller) async {
      if (!mounted) return;
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      if(mounted){
       // controller.text = DateFormat('yyyy-MM-dd').format(picked);
       dateControllerEnd.text = DateFormat('dd-MM-yyyy').format(picked);
    
    }
    }
  }
  // Fungsi untuk menampilkan alert dialog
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
  final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
  return formatter.format(int.tryParse(number) ?? 0);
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
    if (!mounted) return;
 /* String noproposal1 = (proposalControler1.text.isEmpty && proposalControler2.text.isEmpty)
      ? ''
      : '${proposalControler1.text},${proposalControler2.text}';*/

  if (!isLoadMore) {
        if (mounted) {
    if ((selectedBranch ?? "").isEmpty ||
        dateControllerStart.text.isEmpty ||
        dateControllerEnd.text.isEmpty) {
      _showAlert("Peringatan", "Jenis, Cabang, Tgl awal & Tgl akhir tidak boleh kosong");
      return;
    }
  if (mounted) {
    setState(() {
      currentPage = 0;
      stockData.clear();
      isMoreDataAvailable = true;
      isLoading = true;
    });
  }
        }
  }

  try {
    final response = await http.post(
      Uri.parse(tracking_proposal_search),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        "kdcabang": selectedBranch,
        "tanggalawal": dateControllerStart.text,
        "tanggalakhir": dateControllerEnd.text,
         "noproposalAwal": proposalControler1.text,
         "noproposalAkhir": proposalControler2.text,
        "namaProposal": "",
        "start": (currentPage * limit).toString(),
        "end": "0", // optional jika tidak digunakan di server
        "limit": limit.toString(),
      }),
    );

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (jsonResponse.containsKey('data') && jsonResponse['data'] is List) {
        List<Map<String, dynamic>> newData =
            List<Map<String, dynamic>>.from(jsonResponse['data']);
  if (mounted) {
        setState(() {
          stockData.addAll(newData);
          isMoreDataAvailable = newData.length == limit;
          if (isMoreDataAvailable) currentPage++;
        });
  }
      } else {
          if (mounted) {
        setState(() => isMoreDataAvailable = false);
          }
      }
    } else {
      _showAlert("Alert", "Gagal mengambil data. Status: ${response.statusCode}");
    }
  } catch (e) {
    _showAlert("Alert", "Terjadi kesalahan: $e");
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
            if (!mounted) return;
            if (!mounted) {
          setState(() {
            isLoading = true;
          });
            }
      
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
          
            Card(
              elevation: 4,
                    shadowColor: Colors.black26,
                    color: Colors.white, 
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: EdgeInsets.all(10),
                child: Column(
                  children: [
                      DropdownButtonFormField(
      value: selectedBranch,
      items: branches.map((branch) {
        return 
        
      DropdownMenuItem(
          value: branch['KdCabang'],
          child: Text(branch['NamaCabang']!),
        );
      }).toList(),
      onChanged: (value) => setState(() => selectedBranch = value.toString()),
      decoration: InputDecoration(
        labelText: 'Cabang',
        contentPadding: EdgeInsets.symmetric(vertical: 6),
      ),
    ),
      SizedBox(height: 8), 
     Padding(
  padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 8),
  child: Row(
    children: [
      Expanded(
        child: TextField(
          controller: dateControllerStart,
          readOnly: true,
          decoration: InputDecoration(
            labelText: 'Tgl Awal',
            contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: IconButton(
              icon: Icon(Icons.calendar_today),
              onPressed: () => _selectDate(context, dateControllerStart),
            ),
          ),
        ),
      ),
      SizedBox(width: 8), // Jarak antar input
      Expanded(
        child: TextField(
          controller: dateControllerEnd,
          readOnly: true,
          decoration: InputDecoration(
            labelText: 'Tgl Akhir',
            contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: IconButton(
              icon: Icon(Icons.calendar_today),
              onPressed: () => _selectDate1(context, dateControllerEnd),
            ),
          ),
        ),
      ),
    ],
  ),
),

TextField(
                      controller: proposalControler1,
                      decoration: InputDecoration(labelText: 'No Proposal Awal',contentPadding: EdgeInsets.symmetric(vertical: 6)),
                    ),
                    SizedBox(height: 1), 
                    TextField(
                      controller: proposalControler2,
                      decoration: InputDecoration(labelText: 'No Proposal Akhir',contentPadding: EdgeInsets.symmetric(vertical: 6)),
                    ),
                    SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
    OutlinedButton(       style: ElevatedButton.styleFrom(backgroundColor: Color.fromARGB(246, 2, 158, 62)),
                      onPressed: () {
  setState(() { 
    dateControllerStart.clear();
    dateControllerEnd.clear();
   
    proposalControler1.clear();
    proposalControler2.clear();
    selectedBranch = null;
    stockData.clear();
  });
},


                           child: Text('Reset', style: TextStyle(color: Colors.white)),
                        ),

                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF4A90E2)),
                          onPressed: () {fetchCek();},
                          child: Text('Preview', style: TextStyle(color: Colors.white)),
                        ),
                    
                      ],
                    )
                  ],
                ),
              ),
            ),
            SizedBox(height: 1),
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
    return Card(
      elevation: 2,
      child: ListTile(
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
            _buildRow("Nama Cabang", item['NamaCabang']),
            _buildRow("No Proposal", item['NoProposal']),
            _buildRow("Tanggal", item['Tanggal']),
            _buildRow("Nama Project", item['NamaProject']),
            _buildRow("Estimasi Biaya", formatCurrency(item['EstimasiBiaya'])),
            _buildRow("Status", item['Status']),
          ],
        ),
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
