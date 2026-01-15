import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:syncfusion_flutter_charts/charts.dart';

class MyAppFitur extends StatefulWidget {
  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyAppFitur> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text('Syncfusion Line Chart'),
        ),
        body: Center(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: fetchData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return CircularProgressIndicator();
              } else if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Text('No data available');
              } else {
                return LineChart(snapshot.data!);
              }
            },
          ),
        ),
      ),
    );
  }
}

class LineChart extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  LineChart(this.data);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        width: MediaQuery.of(context).size.width * 1.5, // Adjust width as needed
        child: SfCartesianChart(
          title: ChartTitle(text: 'Branch-wise Data'),
          primaryXAxis: CategoryAxis(
            title: AxisTitle(text: 'Date'),
          ),
          primaryYAxis: NumericAxis(
            title: AxisTitle(text: 'Value'),
          ),
          series: <LineSeries<Map<String, dynamic>, String>>[
            LineSeries<Map<String, dynamic>, String>(
              dataSource: data,
              xValueMapper: (Map<String, dynamic> sales, _) => sales['tanggal'],
              yValueMapper: (Map<String, dynamic> sales, _) => int.parse(sales['Jumlah1']),
              name: 'Branch 1',
              dataLabelSettings: DataLabelSettings(
              isVisible: true,
             
                // Customize label as needed
               
              ),
            ),
            LineSeries<Map<String, dynamic>, String>(
              dataSource: data,
              xValueMapper: (Map<String, dynamic> sales, _) => sales['tanggal'],
              yValueMapper: (Map<String, dynamic> sales, _) => int.parse(sales['Jumlah2']),
              name: 'Branch 2',
              dataLabelSettings: DataLabelSettings(
                isVisible: true,
             
                // Customize label as needed
             
            ),
            ),
            LineSeries<Map<String, dynamic>, String>(
              dataSource: data,
              xValueMapper: (Map<String, dynamic> sales, _) => sales['tanggal'],
              yValueMapper: (Map<String, dynamic> sales, _) => int.parse(sales['Jumlah3']),
              name: 'Branch 3',
              dataLabelSettings: DataLabelSettings(
                isVisible: true,
              
                // Customize label as needed
                
              ),
            ),
          ],
        ),
      ),
    );
  }
}




Future<List<Map<String, dynamic>>> fetchData() async {
  // Simulasi data JSON
  String jsonData = '''
  {
    "data": [
      {"Cabang1": "Cabang1", "Jumlah1": "100000", "Cabang2": "Cabang2", "Jumlah2": "80000", "Cabang3": "Cabang3", "Jumlah3": "10000", "tanggal": "01-01-2024"},
      {"Cabang1": "Cabang1", "Jumlah1": "10000", "Cabang2": "Cabang2", "Jumlah2": "30000", "Cabang3": "Cabang3", "Jumlah3": "80000", "tanggal": "02-01-2024"},
      {"Cabang1": "Cabang1", "Jumlah1": "40000", "Cabang2": "Cabang2", "Jumlah2": "70000", "Cabang3": "Cabang3", "Jumlah3": "100000", "tanggal": "03-01-2024"}
    ]
  }
  ''';

  // Parsing JSON
  return List<Map<String, dynamic>>.from(json.decode(jsonData)['data']);
}
