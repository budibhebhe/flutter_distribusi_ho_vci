import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(ListMonitoringStock());
}

class ListMonitoringStock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.amber),
      home: StockReportScreen(),
    );
  }
}

class StockReportScreen extends StatefulWidget {
  @override
  _StockReportScreenState createState() => _StockReportScreenState();
}

class _StockReportScreenState extends State<StockReportScreen> {
  DateTime? startDate;
  DateTime? endDate;
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Laporan Stok Barang"),
        backgroundColor: Colors.black,
        foregroundColor: Colors.amber,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildFilterSection(),
            SizedBox(height: 10),
            _buildStockList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.shade300, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Cabang: VCI JK1", style: TextStyle(fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Row(
            children: [
              _buildDatePicker("Tanggal Awal", startDate, (date) => setState(() => startDate = date)),
              SizedBox(width: 8),
              _buildDatePicker("Tanggal Akhir", endDate, (date) => setState(() => endDate = date)),
            ],
          ),
          SizedBox(height: 8),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: "Kode Barang",
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.qr_code),
            ),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: Text("Reset"),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: Text("Preview"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(String label, DateTime? selectedDate, Function(DateTime) onDatePicked) {
    return Expanded(
      child: InkWell(
        onTap: () async {
          DateTime? picked = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (picked != null) onDatePicked(picked);
        },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            border: OutlineInputBorder(),
            suffixIcon: Icon(Icons.calendar_today),
          ),
          child: Text(
            selectedDate != null ? DateFormat('dd-MM-yyyy').format(selectedDate) : "Pilih Tanggal",
            style: TextStyle(color: Colors.black),
          ),
        ),
      ),
    );
  }

  Widget _buildStockList() {
    final stockData = [
      {"name": "Sisir Anti Kusut - Miranda", "brand": "MIRANDA", "saldo": 0},
      {"name": "Tas Serut 2024 - NUFACE", "brand": "NUFACE", "saldo": 250},
    ];
    return Expanded(
      child: ListView.builder(
        itemCount: stockData.length,
        itemBuilder: (context, index) {
          var item = stockData[index];
          return Card(
            elevation: 3,
            margin: EdgeInsets.symmetric(vertical: 6),
            child: ListTile(
              title: Text('ok', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text("Brand: ''dd''"),
              trailing: Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: item["saldo"] == 0 ? Colors.red : Colors.green,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  "Saldo: ${item["saldo"]}",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
