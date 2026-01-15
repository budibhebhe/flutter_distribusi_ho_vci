import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:vci_001_flutter/monitoring_stock_audit/DetailMonitoringStock.dart';
class ListMonitoringStock extends StatefulWidget {
  @override
  _ListMonitoringStock createState() => _ListMonitoringStock();
}

class _ListMonitoringStock extends State<ListMonitoringStock> {
  final NumberFormat currencyFormat = NumberFormat('#,###', 'id_ID');

  @override
  void initState() {
    super.initState();
  }

  List<Map<String, dynamic>> pettyCashData = List.generate(10, (index) => {
    'pengaju': 'Nama Pengaju $index',
    'tanggal': DateFormat('d/M/y').format(DateTime(2025, 3, index + 1)),
    'jumlah': (index + 1) * 100000,
    'digunakan': (index + 1) * 50000,
    'status': (index % 3 == 0) ? 'Approved' : (index % 3 == 1) ? 'Pending' : 'Rejected',
  });
  bool isLoading = false;

  void loadMore() {
    setState(() {
      isLoading = true;
    });
    Future.delayed(Duration(seconds: 2), () {
      setState(() {
        pettyCashData.addAll(List.generate(5, (index) => {
          'pengaju': 'Nama Pengaju ${pettyCashData.length + index}',
          'tanggal': DateFormat('d/M/y').format(DateTime(2025, 3, pettyCashData.length + index + 1)),
          'jumlah': (pettyCashData.length + index + 1) * 100000,
          'digunakan': (pettyCashData.length + index + 1) * 50000,
          'status': ((pettyCashData.length + index) % 3 == 0) ? 'Approved' : ((pettyCashData.length + index) % 3 == 1) ? 'Pending' : 'Rejected',
        }));
        isLoading = false;
      });
    });
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void navigateToDetail(Map<String, dynamic> item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailMonitoringStock(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Monitoring Stock",
          style: TextStyle(color: Color(0xFFF0D27F)),
        ),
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
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: pettyCashData.length,
              itemBuilder: (context, index) {
                final item = pettyCashData[index];
                return GestureDetector(
                  onTap: () => navigateToDetail(item),
                  child: Card(
                    margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    elevation: 2,
                    shadowColor: Colors.black26,
                    color: Colors.white, 
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${item['pengaju'] ?? ''}",
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 8),
                              Text("Tanggal: ${item['tanggal'] ?? ''}", style: TextStyle(fontSize: 14, color: Colors.grey)),
                              SizedBox(height: 8),
                              Text("Jumlah: Rp ${currencyFormat.format(item['jumlah'] ?? 0)}", style: TextStyle(fontSize: 16)),
                              Text("Digunakan: Rp ${currencyFormat.format(item['digunakan'] ?? 0)}", style: TextStyle(fontSize: 16, color: Colors.red)),
                              Text("Sisa: Rp ${currencyFormat.format((item['jumlah'] ?? 0) - (item['digunakan'] ?? 0))}", style: TextStyle(fontSize: 16, color: Colors.green)),
                            ],
                          ),
                        ),
                        Container(
                          height: 5,
                          decoration: BoxDecoration(
                            color: getStatusColor(item['status'] ?? ''),
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(12),
                              bottomRight: Radius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (pettyCashData.length >= 10)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: ElevatedButton(
                onPressed: isLoading ? null : loadMore,
                child: isLoading ? CircularProgressIndicator() : Text("Load More"),
              ),
            ),
        ],
      ),
    );
  }
}

class DetailScreen extends StatelessWidget {
  final Map<String, dynamic> item;
  DetailScreen({required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Detail Pengajuan")),
      body: Center(
        child: Text("Detail untuk ${item['pengaju']}")
      ),
    );
  }
}
