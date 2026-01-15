import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

class StockReportPage extends StatefulWidget {
  @override
  _StockReportPageState createState() => _StockReportPageState();
}

class _StockReportPageState extends State<StockReportPage> {
  bool isLoading = true;
  TextEditingController dateControllerStart = TextEditingController();
  TextEditingController dateControllerEnd = TextEditingController();

  TextEditingController proposalController = TextEditingController();
  TextEditingController kodeController = TextEditingController();
  String? selectedJenis;
  final TextEditingController jenisController = TextEditingController();

 
List<Map<String, dynamic>> stockData = [];
  /*List<Map<String, String>> stockData = [
    { "pcode": "0133012",
            "Qty_Masuk": "40",
            "Qty_Keluar": "30",
            "Saldo_Akhir": "10",
            "PCode": "0133012",
            "NamaBarang": "SAMPLE MIRANDA KERATIN CONDI 30ml",
            "NamaKategori": "PRODUK",
            "NamaBrand": "MIRANDA",
            "NamaSubBrand": null,
            "Project": null,
            "JmlQtyHoKeluar": "40",
            "TglDokumen": "2025-03-11",
            "KdGudang": "11"} ];
*/
String? selectedBranch;
List<Map<String, dynamic>> branches = [];

String? selectedCode;
 List<Map<String, dynamic>> Codes = [];
  int start = 0; 
  int limit = 10; 
  bool hasMoreData = true;
  ScrollController _scrollController = ScrollController(); // Scroll controller
  bool isLoadingCode = false; 

 @override
  void initState() {
    super.initState();
    fetchBranches();
  _loadMoreData(); 
    _scrollController.addListener(_scrollListener);
   
  }

void _scrollListener() {
  if (_scrollController.position.pixels >=
      _scrollController.position.maxScrollExtent - 50) {
    _loadMoreData();
  }
}

 
Future<void> fetchBranches() async {
  setState(() => isLoading = true); // Indikasi loading sebelum fetch data

  try {
    final response = await http.get(Uri.parse(
        'http://marketing.vci.co.id/marketingho/index.php/api/api_get_cabang'));

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (jsonResponse.containsKey('data') && jsonResponse['data'] is List) {
        setState(() {
          branches = List<Map<String, dynamic>>.from(jsonResponse['data']);
          isLoading = false;
        });
      } else {
        print("Error: 'data' tidak ditemukan atau bukan List!");
        setState(() => isLoading = false);
      }
    } else {
      print("Error: Response status ${response.statusCode}");
      setState(() => isLoading = false);
    }
  } catch (e) {
    print("Error: $e");
    setState(() => isLoading = false);
  }
}


 Future<void> _loadMoreData({Function? setStateModal}) async {
  if (!hasMoreData) return;

  setState(() {
    isLoadingCode = true;
  });

  try {
    final response = await http.get(Uri.parse(
        'http://marketing.vci.co.id/marketingho/index.php/api/api_get_barang?start=$start&limit=$limit'));

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final jsonResponse = json.decode(response.body);

      if (jsonResponse.containsKey('data') && jsonResponse['data']['list'] is List) {
        List<Map<String, dynamic>> newCodes =
            List<Map<String, dynamic>>.from(jsonResponse['data']['list']);

        setState(() {
          if (newCodes.length < limit) {
            hasMoreData = false;
          }
          Codes.addAll(newCodes);
          start += limit;
          isLoadingCode = false;
        });

        if (setStateModal != null) {
          setStateModal(() {}); // Memperbarui UI di modal
        }
      } else {
        setState(() {
          hasMoreData = false;
          isLoadingCode = false;
        });
      }
    } else {
      print("Error: Response status ${response.statusCode}");
      setState(() => isLoadingCode = false);
    }
  } catch (e) {
    print("Error: $e");
    setState(() => isLoadingCode = false);
  }
}



  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
       // controller.text = DateFormat('yyyy-MM-dd').format(picked);
       dateControllerStart.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

   Future<void> _selectDate1(BuildContext context, TextEditingController controller) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
       // controller.text = DateFormat('yyyy-MM-dd').format(picked);
       dateControllerEnd.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }
  
  
  
  
  
  void _showDropdown(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.5,
        child: StatefulBuilder(
          builder: (context, setStateModal) {
            _scrollController.addListener(() {
              if (_scrollController.position.pixels >=
                  _scrollController.position.maxScrollExtent - 50) {
                _loadMoreData(setStateModal: setStateModal);
              }
            });

            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: Codes.length + (hasMoreData ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == Codes.length) {
                        return hasMoreData
                            ? Center(child: CircularProgressIndicator())
                            : SizedBox();
                      }
                      final code = Codes[index];
                      return ListTile(
                        title: Text(code['nama'] ?? "No Name"),
                        onTap: () {
                          //setState(() => selectedCode = code['kode']);
                          _dropdown(code['kode']);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}















Future<void> fetchCek() async {
  // Cek apakah ada input yang kosong
if ((selectedBranch ?? "").isEmpty || jenisController.text.isEmpty ||
    dateControllerStart.text.isEmpty || 
    dateControllerEnd.text.isEmpty /*|| 
    (selectedCode ?? "").isEmpty || 
    proposalController.text.isEmpty*/) {
  _showAlert("Peringatan", "Jenis,Cabang,Tgl awal & Tgl akhir tidak boleh kosong");
  return; 
}
  // Kosongkan data sebelum fetch
  print(jenisController.text);
  setState(() {
    stockData.clear();
    isLoading = true;
  });

  try {
    final response = await http.post(
      Uri.parse('https://marketing.vci.co.id/marketingho/index.php/api/api_get_mutasi_barang_cabang'),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json'
      },
      body: json.encode({
        "kdcabang": selectedBranch,
         "tipe": 'detail',
        "startdate": dateControllerStart.text,
        "enddate": dateControllerEnd.text,
        "barangstart": selectedCode,
        "barangend": selectedCode,
        "noproposal": proposalController.text,
         "jenis": jenisController.text
      }),
    );

    if (response.statusCode == 200 && response.body.isNotEmpty) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (jsonResponse.containsKey('data') && jsonResponse['data'] is List) {
        setState(() {
          stockData = List<Map<String, dynamic>>.from(jsonResponse['data']);
          isLoading = false;
        });
      } else {
        _showAlert("Alert", "Data tidak ditemukan atau format tidak sesuai!");
        setState(() => isLoading = false);
      }
    } else {
      _showAlert("Alert", "Gagal mengambil data. Status: ${response.statusCode}");
      setState(() => isLoading = false);
    }
  } catch (e) {
    _showAlert("Alert", "Terjadi kesalahan: $e");
    setState(() => isLoading = false);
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












  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }


Future<void> _dropdown(String val) async {
  setState(() {
    selectedCode = val;
    kodeController.text = val;
  });
}




 Future<void> _scanBarcode() async {
    try {
      final barcode = await FlutterBarcodeScanner.scanBarcode(
        "#ff6666", // Warna garis pemindai (merah)
        "Batal", // Teks tombol batal
        true, // Gunakan flash (true untuk mengaktifkan opsi flash)
        ScanMode.BARCODE, // Mode scan: BARCODE atau QR_CODE
      );

      if (!mounted) return;

      setState(() {
       selectedCode = barcode;
      kodeController.text = barcode; 
      });
    } catch (e) {
      setState(() {
        //scannedCode = "Terjadi kesalahan: $e";
      });
    }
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
void _showDropdownSearch(BuildContext context) {
  bool isNotFound = false;
  TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> searchResults = [];
  bool isLoadingsearch = false;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return Container(
        height: MediaQuery.of(context).size.height * 0.5,
        padding: EdgeInsets.all(10),
        child: StatefulBuilder(
          builder: (context, setStateModal) {
            Future<void> _searchData() async {
              if (searchController.text.trim().isEmpty) return;

              setStateModal(() {
                isLoadingsearch = true;
                isNotFound = false;
                searchResults.clear();
              });

              try {
                await Future.delayed(Duration(seconds: 2));
                print("Mencari: ${searchController.text}");

                final response = await http.post(
                  Uri.parse('http://marketing.vci.co.id/marketingho/index.php/api/api_get_nama_barang'),
                  headers: {
                    'Accept': 'application/json',
                    'Content-Type': 'application/json'
                  },
                  body: json.encode({
                    "namabarang": searchController.text,
                    "kode": searchController.text,
                    "barcode": searchController.text,
                    "kategori": searchController.text,
                    "brand": searchController.text
                  }),
                );

                print("Response body: ${response.body}");

                if (response.statusCode == 200 && response.body.isNotEmpty) {
                  final Map<String, dynamic> jsonResponse = json.decode(response.body);

                  if (jsonResponse.containsKey('data') && jsonResponse['data'].containsKey('list')) {
                    List<Map<String, dynamic>> apiData =
                        List<Map<String, dynamic>>.from(jsonResponse['data']['list']);

                    if (mounted) {
                      setStateModal(() {
                        isLoadingsearch = false;
                        isNotFound = apiData.isEmpty;
                        searchResults.addAll(apiData);
                      });
                    }
                  } else {
                    if (mounted) {
                      setStateModal(() {
                        isLoadingsearch = false;
                        isNotFound = true;
                      });
                    }
                  }
                } else {
                  if (mounted) {
                    setStateModal(() {
                      isLoadingsearch = false;
                      isNotFound = true;
                    });
                  }
                }
              } catch (e) {
                print("Error: $e");
                if (mounted) {
                  setStateModal(() {
                    isLoadingsearch = false;
                    isNotFound = true;
                  });
                }
              }
            }

            return Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: "Masukkan kata kunci...",
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: _searchData,
                      child: Text("Cari"),
                    ),
                  ],
                ),
                SizedBox(height: 10),
                Expanded(
                  child: isLoadingsearch
                      ? Center(child: CircularProgressIndicator())
                      : isNotFound
                          ? Center(child: Text("Data tidak ditemukan"))
                          : ListView.builder(
                              itemCount: searchResults.length,
                              itemBuilder: (context, index) {
                                final code = searchResults[index];
                                return ListTile(
                                  title: Text(code['nama'] ?? "No Name"),
                                  onTap: () {
                                    _dropdown(code['kode']);
                                    Navigator.pop(context);
                                  },
                                );
                              },
                            ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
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
      appBar: AppBar(
        title: Text(
          'Laporan Stok Barang Mkt',style: TextStyle(color: Color(0xFFf0D27f))),
        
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
      ),
      body: 
      RefreshIndicator(
        onRefresh: () async {
          setState(() {
            isLoading = true;
          });
      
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

            DropdownButtonFormField<String>(
              value: selectedJenis,
              items: [
                DropdownMenuItem(
                  value: 'reguler',
                  child: Text('Reguler'),
                ),
                DropdownMenuItem(
                  value: 'gimick',
                  child: Text('Gimick'),
                ),
              ],
              onChanged: (String? value) {
                setState(() {
                  selectedJenis = value;
                  jenisController.text = value ?? '';
                });
              },
              decoration: InputDecoration(
                labelText: 'Jenis',
                contentPadding: EdgeInsets.symmetric(vertical: 6),
             
              ),
            ),
           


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



TextFormField(
  controller: kodeController,
  onChanged: (value) => selectedCode = value, // Simpan input manual
  decoration: InputDecoration(
    labelText: 'Kode Barang',
    suffixIcon: Row(
      mainAxisSize: MainAxisSize.min, // Sesuaikan ukuran ikon
      children: [
        IconButton(
          icon: Icon(Icons.qr_code_scanner), // 🔍 Scan barcode
          onPressed: _scanBarcode,
        ),
        IconButton(
          icon: Icon(Icons.arrow_drop_down), // 🔽 Dropdown tanpa pencarian
          onPressed: () => _showDropdown(context),
        ),
        IconButton(
          icon: Icon(Icons.search), // 🔎 Dropdown dengan pencarian
          onPressed: () => _showDropdownSearch(context),
        ),
      ],
    ),
  ),
),





                    SizedBox(height: 1),
                    
                    TextField(
                      controller: proposalController,
                      decoration: InputDecoration(labelText: 'No Proposal',contentPadding: EdgeInsets.symmetric(vertical: 6)),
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
   
    proposalController.clear();
    kodeController.clear();
    selectedCode = null; 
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
       shrinkWrap: true, // Agar ukurannya mengikuti jumlah item
     physics: NeverScrollableScrollPhysics(), // Matikan scroll ListView
    itemCount: stockData.length,
    itemBuilder: (context, index) {
      var item = stockData[index];
      return Card(
  elevation: 2,
  shadowColor: Colors.black26,
  color: Colors.white, 
  margin: EdgeInsets.symmetric(vertical: 5, horizontal: 5),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
  child: ListTile(
    title: Text(
      item['NamaBarang'] ?? "Tidak Ada Nama",  // Jika null, tampilkan "Tidak Ada Nama"
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 12,
        color: Color.fromARGB(255, 2, 119, 6),
      ),
    ),
    subtitle: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRow("Kode Barang", item['PCode']),
        _buildRow("Brand", item['NamaBrand']),
        _buildRow("SubBrand", item['NamaSubBrand']),
        _buildRow("Kategori", item['NamaKategori']),
        _buildRow("No Proposal", item['Project']),
        _buildRow("Qty Keluar HO", item['JmlQtyHoKeluar']),
        _buildRow("Qty Masuk Cabang", item['Qty_Masuk']),
        _buildRow("Qty Keluar Cabang", item['Qty_Keluar']),
        _buildRow("Saldo Akhir", item['Saldo_Akhir']),
      ],
    ),
  ),
);
    },
    
  ) :
  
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
