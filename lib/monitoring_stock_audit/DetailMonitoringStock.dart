import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DetailMonitoringStock extends StatefulWidget {
  @override
  _DetailMonitoringStock createState() => _DetailMonitoringStock();
}

class _DetailMonitoringStock extends State<DetailMonitoringStock> {
  final NumberFormat currencyFormat = NumberFormat('#,###', 'id_ID');

  final List<Map<String, String>> pengajuan = [
    {
      'pengaju': 'Nama Pengaju',
      'tanggal': DateFormat('d/M/y').format(DateTime(2025, 3, 1)),
      'jumlah': '100000',
      'digunakan': '50000',
      'status': 'Approved',
    }
  ];

  final List<Map<String, String>> trackingStatus = [

    {'status': 'Disetujui', 'proses': 'Admin', 'keterangan': 'Pengajuan disetujui', 'waktu': '14:00'},
      {'status': 'Diproses', 'proses': 'Manager', 'keterangan': 'Sedang diproses', 'waktu': '12:00'},
          {'status': 'Diajukan', 'proses': 'User 1', 'keterangan': 'Pengajuan dibuat', 'waktu': '10:00'},
  
  ];

  final List<Map<String, dynamic>> pemakaian = [
    {'tanggal': '1/3/2025', 'nominal': 50000, 'keterangan': 'Pembelian ATK'},
    {'tanggal': '2/3/2025', 'nominal': 75000, 'keterangan': 'Biaya perjalanan'},
  ];

  @override
  Widget build(BuildContext context) {
    final data = pengajuan[0];
    final int jumlah = int.parse(data['jumlah']!);
    final int digunakan = int.parse(data['digunakan']!);
    final int sisa = jumlah - digunakan;

    return Scaffold(
      backgroundColor: Colors.white, // Latar belakang putih
      appBar: AppBar(
        title: Text(
          "Detail Pengajuan",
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
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card Detail Pengajuan
              Container(
                width: double.infinity, // Lebar penuh
                child: Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    shadowColor: Colors.black26,
                    color: Colors.white, 
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Pengaju: ${data['pengaju']}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text("Tanggal: ${data['tanggal']}", style: TextStyle(fontSize: 16)),
                        Text("Jumlah: Rp ${currencyFormat.format(jumlah)}", style: TextStyle(fontSize: 16)),
                        Text("Digunakan: Rp ${currencyFormat.format(digunakan)}", style: TextStyle(fontSize: 16, color: Colors.red)),
                        Text("Sisa: Rp ${currencyFormat.format(sisa)}", style: TextStyle(fontSize: 16, color: Colors.green)),
                        Text("Status: ${data['status']}", style: TextStyle(fontSize: 16, color: Colors.blue)),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),








              // // Tracking Status Timeline
 Text("Tracking Status", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Column(
          children: trackingStatus.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, String> status = entry.value;
            bool isFirst = index == 0;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Area untuk lingkaran dan garis
                SizedBox(
                  width: 24, // Lebar area agar garis bisa muncul
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                
                      // Lingkaran Status
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: isFirst ? Colors.green : Colors.grey, // Status terbaru hijau, lainnya abu-abu
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 12),
                // Informasi Status
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(status['status']!, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("${status['proses']} - ${status['keterangan']}", style: TextStyle(fontSize: 14, color: Colors.black54)),
                      Text("Waktu: ${status['waktu']}", style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
                      SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            );
          }).toList(),
        ),
        SizedBox(height: 20),
     
        
        
        
        
        
        
        
              // List Pemakaian
              Text("List Pemakaian", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

              // ListView Pemakaian dengan lebar penuh
              Container(
                width: double.infinity,
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: pemakaian.length,
                  itemBuilder: (context, index) {
                    final item = pemakaian[index];
                    return ListTile(
                      leading: Icon(Icons.balance_rounded, color: Colors.orange),
                      title: Text("Rp ${currencyFormat.format(item['nominal'])}"),
                      subtitle: Text("${item['tanggal']} - ${item['keterangan']}"),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
