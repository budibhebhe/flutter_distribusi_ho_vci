import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'package:intl/intl.dart';

class DashboardChart extends StatefulWidget {
  @override
  _CardListPageState createState() => _CardListPageState();
}

class _CardListPageState extends State<DashboardChart> {
  List<dynamic> cardData = [];
  late SharedPreferences prefs;
  late String user_id;
  bool isLoading = true;
  List<Map<String, dynamic>> DataTabel = [];
  List<Map<String, dynamic>> data_type = [];
  List<Map<String, dynamic>> data_type1 = [];
  late String tothasales ='';
   late String tothatarget ='';
    late String totsalesytd ='';
    late String tottargeytd ='';
   late String totpersentase ='';
    late String totpersentase1 ='';
      int? _selectedYear;
  String? _selectedMonth;
  String? _selectedtype1;
  String? _selectedtype;
  
   List<int> _years = List.generate(DateTime.now().year - 2016, (index) => 2017 + index);
  Map<String, int> _monthsMap = {
    'Januari': 1,
    'Februari': 2,
    'Maret': 3,
    'April': 4,
    'Mei': 5,
    'Juni': 6,
    'Juli': 7,
    'Agustus': 8,
    'September': 9,
    'Oktober': 10,
    'November': 11,
    'Desember': 12,
  };
 @override
  void initState() {
    super.initState();
    initializeData();
      myFunction();
  }
void dispose() {
  super.dispose();
}
  Future<void> initializeData() async {
    prefs = await SharedPreferences.getInstance();
    user_id = prefs.getString("user_id") ?? ""; 
   
  }





Future<String?> getUserId() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString("user_id");
}
  
   Future<void> myFunction() async {
cardData.clear();
DataTabel.clear();
    try {
      final response = await http.post(
        Uri.parse(DashboardChartLink),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user': await getUserId(),
          'vci': token,
          'bulan':_selectedMonth,
          'tahun':_selectedYear,
          'tipe':_selectedtype,
          'tipe2':_selectedtype1
        }),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == '1') {
           if (mounted) {
          setState(() {
            cardData.addAll(jsonResponse['data']);
            DataTabel = List<Map<String, dynamic>>.from(jsonResponse['tabel']);
            data_type = List<Map<String, dynamic>>.from(jsonResponse['data_type']);
            data_type1 = List<Map<String, dynamic>>.from(jsonResponse['data_type1']);
            isLoading = false; 
            tothasales =(jsonResponse['tothasales']);
            tothatarget =jsonResponse['tothatarget'];
            totsalesytd =jsonResponse['totsalesytd'];
            tottargeytd =jsonResponse['tottargeytd'];
            totpersentase =jsonResponse['totpersentase'];
            totpersentase1 =jsonResponse['totpersentase1'];
          });
          // print( jsonResponse['tabel']);
           }
      
        } else {
        if (mounted) {
                setState(() {
          isLoading = false; 
          });
        }
        }
      } else {
       print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
        if (mounted) {
                setState(() {
          isLoading = false; 
          });
        }
      }
    } catch (error) {
     print('Error: $error');
       if (mounted) {
                setState(() {
          isLoading = false; 
          });
        }
    }
  }
  
  Widget _buildDropdown<T>({
  required String hint,
  required T? value,
  required List<DropdownMenuItem<T>> items,
  required void Function(T?) onChanged,
}) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.grey[100],
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: Colors.grey.shade300),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        isExpanded: true,
        hint: Text(hint, style: TextStyle(color: Colors.grey[700])),
        value: value,
        onChanged: onChanged,
        items: items,
        style: TextStyle(color: Colors.black, fontSize: 16),
        dropdownColor: Colors.white,
        elevation: 4,
        icon: Icon(Icons.arrow_drop_down, color: Colors.blueAccent),
      ),
    ),
  );
}

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar:AppBar(
  title: Text(
    'Dashboard',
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

    body : RefreshIndicator(
        onRefresh: () async {
          setState(() {
            isLoading = true;
          });
          await myFunction();
        },
    child : isLoading
        ? Center(
            child: CircularProgressIndicator(),
          )
           : Container(
             decoration: BoxDecoration(
            gradient: LinearGradient(
        //  colors: [Color(0xFF008DFF), Color(0xFF4A90E2)],
        colors: [Color(0xFF333333), Color(0xFF4A90E2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),),
           child:SingleChildScrollView(
      scrollDirection: Axis.vertical,
     // child: SingleChildScrollView(
      //  scrollDirection: Axis.horizontal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
    

Container(
padding: EdgeInsets.all(16),
  margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),

  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 1,
        spreadRadius: 2,
        offset: Offset(0, 1),
      ),
    ],
  ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDropdown<int>(
                        hint: 'Pilih Tahun',
                        value: _selectedYear,
                        items: _years.map((int value) {
                          return DropdownMenuItem<int>(
                            value: value,
                            child: Text(value.toString()),
                          );
                        }).toList(),
                        onChanged: (int? newValue) {
                          setState(() {
                            _selectedYear = newValue;
                          });
                        },
                      ),
                      SizedBox(height: 12),
                      _buildDropdown<String>(
                        hint: 'Pilih Bulan',
                        value: _selectedMonth,
                        items: _monthsMap.keys.map((String key) {
                          return DropdownMenuItem<String>(
                            value: key,
                            child: Text(key),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedMonth = newValue;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDropdown<String>(
                        hint: 'ALL',
                        value: _selectedtype,
                        items: data_type.map((item) {
                          final nama = item['nama'] as String?;
                          return DropdownMenuItem<String>(
                            value: nama,
                            child: Text(nama ?? ''),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedtype = newValue;
                          });
                        },
                      ),
                      SizedBox(height: 12),
                      _buildDropdown<String>(
                        hint: 'ALL',
                        value: _selectedtype1,
                        items: data_type1.map((item) {
                          final nama = item['nama'] as String?;
                          return DropdownMenuItem<String>(
                            value: nama,
                            child: Text(nama ?? ''),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedtype1 = newValue;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  padding: EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 5,
                ),
                onPressed: isLoading ? null : () async {
                  setState(() {
                    isLoading = true;
                  });
                  await myFunction();
                },
                child: isLoading
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Cek',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
      
    






DataTabel.isNotEmpty ? 
Container(
  padding: EdgeInsets.all(16),
  margin: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: Colors.black12,
        blurRadius: 1,
        spreadRadius: 2,
        offset: Offset(0, 1),
      ),
    ],
  ),
  height: 650,
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Grafik Chart
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: 1150, // Atur lebar agar sesuai dengan layar
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: SfCartesianChart(
                primaryXAxis: CategoryAxis(),
                primaryYAxis: NumericAxis(
                  numberFormat: NumberFormat('#,##0', 'id_ID'),
                ),
                legend: Legend(isVisible: true),
                series: <CartesianSeries>[
                  ColumnSeries<SalesData, String>(
                    dataSource: cardData.map((data) => SalesData.fromJson(data)).toList(),
                    xValueMapper: (SalesData sales, _) => sales.cabang,
                    yValueMapper: (SalesData sales, _) => sales.total1,
                    name: 'Sales',
                    color: Color(0xFF00E5FF),
                    dataLabelMapper: (SalesData sales, _) => sales.persen,
                    dataLabelSettings: DataLabelSettings(
                      isVisible: true,
                      textStyle: TextStyle(fontSize: 10),
                    ),
                  ),
                  ColumnSeries<SalesData, String>(
                    dataSource: cardData.map((data) => SalesData.fromJson(data)).toList(),
                    xValueMapper: (SalesData sales, _) => sales.cabang,
                    yValueMapper: (SalesData sales, _) => sales.target1,
                    name: 'Target',
                    color: Colors.green,
                  ),
                  ColumnSeries<SalesData, String>(
                    dataSource: cardData.map((data) => SalesData.fromJson(data)).toList(),
                    xValueMapper: (SalesData sales, _) => sales.cabang,
                    yValueMapper: (SalesData sales, _) => sales.total2,
                    name: 'SalesYTD',
                    color: Color(0xFFFC9834),
                    dataLabelMapper: (SalesData sales, _) => sales.persenytd,
                    dataLabelSettings: DataLabelSettings(
                      isVisible: true,
                      textStyle: TextStyle(fontSize: 10),
                    ),
                  ),
                  ColumnSeries<SalesData, String>(
                    dataSource: cardData.map((data) => SalesData.fromJson(data)).toList(),
                    xValueMapper: (SalesData sales, _) => sales.cabang,
                    yValueMapper: (SalesData sales, _) => sales.target2,
                    name: 'TargetYTD',
                    color: Colors.red,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      SizedBox(height: 16), 
      
      
      // Jarak antara grafik dan tabel

      // Tabel Data
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            columnWidths: {
              for (int i = 0; i < DataTabel[0].keys.length; i++)
                i: FixedColumnWidth(100.0), // Sesuaikan lebar kolom
            },
            border: TableBorder.all(),
            children: [
              if (DataTabel.isNotEmpty) buildHeaderRow(), // Baris header tabel
              ...buildBodyRow(), // Baris isi tabel
              buildFooterRow(), // Baris footer tabel
            ],
          ),
        ),
      ),
    ],
  ),
)

: Container(
  //margin: EdgeInsets.only(bottom: 10.0, top: 30.0),
  child: Center(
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






        //   SizedBox(height: 40),
        /*   
           Container(
  margin: EdgeInsets.all(10),
  child: SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: DataTabel.isNotEmpty
        ? Table(
            columnWidths: {
              for (int i = 0; i < DataTabel[0].keys.length; i++)
                i: FixedColumnWidth(100.0), // Ganti lebar kolom sesuai kebutuhan
            },
            border: TableBorder.all(),
            children: [
              if (DataTabel.isNotEmpty) buildHeaderRow(), // Baris header tabel
              ...buildBodyRow(),
              buildFooterRow(),
              // Baris body tabel
            ],
          )
        : Center(
            child: Text(
              '',
              style: TextStyle(fontSize: 12.0, color: Colors.black),
              textAlign: TextAlign.center,
            ),
          ),
  ),
),
*/
            Container( margin: EdgeInsets.only(top: 20),),
          ],
          
        ),
     // ),
    ),
      ),
      ),        
  );
}


  TableRow buildHeaderRow() {
    // Mengambil nama kolom dari keys di map pertama dalam Datafaktur
    List<String> columnNames = DataTabel[0].keys.toList();

    return TableRow(
      children: columnNames.map((columnName) {
        return TableCell(
          child: Center(
             child: Container(
              padding: EdgeInsets.all(3),
            child: Text(
              columnName,
              style: TextStyle(fontWeight: FontWeight.bold,fontSize: 10.0),
            ),
          ),
            ),
        );
      }).toList(),
    );
  }







List<TableRow> buildBodyRow() {
  final numberFormat = NumberFormat('#,##0', 'id_ID');


  return DataTabel.map((data) {
    return TableRow(
      children: data.values.toList().asMap().entries.map((entry) {
        final value = entry.value;
         final index = entry.key;
        final isNumberString = double.tryParse(value) != null;

        return TableCell(
          child: Align(
           // alignment: isNumberString ? Alignment.centerRight : Alignment.centerLeft,
            alignment: (index != 0) ? Alignment.centerRight: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.all(5),
              child: Text(
                isNumberString
                    ? numberFormat.format(double.parse(value))
                    : value,
                style: TextStyle(fontSize: 10.0),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }).toList();
}


TableRow buildFooterRow() {
  List<String> footerValues = ['Total', tothasales, tothatarget, totpersentase,totsalesytd ,tottargeytd,totpersentase1];
final numberFormat = NumberFormat('#,##0', 'id_ID');
  return TableRow(
    children: List.generate(7, (index) {
      final isNumberString = double.tryParse(footerValues[index]) != null;
        return TableCell(
          child: Align(
             alignment: (index != 0) ? Alignment.centerRight: Alignment.centerLeft,
            child: Container(
              padding: EdgeInsets.all(3),
              child: Text(
                 isNumberString
                    ? numberFormat.format(double.parse(footerValues[index]))
                    : footerValues[index],
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 10.0,
                ),
            
              ),
            ),
          ),
        );
      
    }),
  );
}


}

// Class model untuk data penjualan
class SalesData {
  final String cabang;
  final double total1;
  final double target1;
  final double total2;
  final double target2;
  final String persen;
  final String persenytd;

  SalesData(
      {required this.cabang,
      required this.total1,
      required this.target1,
      required this.total2,
      required this.target2,
      required this.persen,
      required this.persenytd,
      
      });

  factory SalesData.fromJson(Map<String, dynamic> json) {
    return SalesData(
      cabang: json['initial'],
      total1: json['total'].toDouble(),
      target1: json['target'].toDouble(),
      total2: json['totalytd'].toDouble(),
      target2: json['targetytd'].toDouble(),
       persen: json['persentase'],
        persenytd: json['persentaseytd'],
    );
  }





}
