import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
//import 'package:intl/intl.dart';
import 'package:get/get.dart';

class FormRequestGoCorp extends StatefulWidget {
  @override
  _FormRequestGoCorpState createState() => _FormRequestGoCorpState();
}

class _FormRequestGoCorpState extends State<FormRequestGoCorp> {
  final _formKey = GlobalKey<FormState>();
   late String user_id;
     late SharedPreferences prefs;
  List<Map<String, dynamic>> data_type = [];
  TextEditingController _keteranganController = TextEditingController();
  TextEditingController _dariController = TextEditingController();
  TextEditingController _keController = TextEditingController();
  TextEditingController _tanggalController = TextEditingController();
  String? selectedTypeId;
  bool isLoading = true;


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

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() {
        _tanggalController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }
Future<String?> getUserId() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  return prefs.getString("user_id");
}

  Future<void> myFunction() async {
    try {
      final response = await http.post(
        Uri.parse(link_type_voucher),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user': await getUserId(),
          'vci': token,
  
        }),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
       // print(jsonResponse);
        if (jsonResponse['status'] == '1') {
           if (mounted) {
          setState(() {
            data_type = List<Map<String, dynamic>>.from(jsonResponse['type']);
            isLoading = false; 
          });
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





Future<void> Simpan(BuildContext context) async {
final String note = _keteranganController.text;
final String dari = _dariController.text;
final String ke = _keController.text;
final String tgl_penggunaan = _tanggalController.text;
//print('$note, $dari, $ke, $tgl_penggunaan, $selectedTypeId');
if (selectedTypeId==null || dari.isEmpty || ke.isEmpty || tgl_penggunaan.isEmpty) {
  _showResponseAlert(context,"Jenis harus di pilih");
} else {
     
  try {
  final response = await http.post(
    Uri.parse(link_request_gocorp),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'keterangan': note,
      'tgl_penggunaan': tgl_penggunaan,
      'dari': dari,
      'ke': ke,
      'jenis': selectedTypeId,
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
 if (jsonResponse['status'] == '1') {
  _keteranganController.clear();
_dariController.clear();
_keController.clear();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('${jsonResponse['msg']}'),
      backgroundColor: Colors.green,
    ),
  );
  Get.toNamed(
    "/DetailDataPermintaanGoCorp",
    arguments: {
      'id': jsonResponse['id'], 
    },
  );
  // myFunction();
  // print('berhasil');
}
 else {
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





void _showResponseAlert(BuildContext context, String message) {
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





 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Request GoCorp', style: TextStyle(color: Color(0xFFf0D27f))),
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
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            isLoading = true;
          });
          await myFunction();
          setState(() {
            isLoading = false;
          });
        },
        child: isLoading
            ? Center(
                child: CircularProgressIndicator(),
              )
            : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                       
DropdownButtonFormField<String>(
  isExpanded: true,
  hint: Text('Pilih Jenis'),
  items: data_type.map<DropdownMenuItem<String>>((item) {
    final id = item['id'] as String; 
    final nama = item['nama'] as String;
    return DropdownMenuItem<String>(
      value: id,
      child: Text(
        nama,
        style: TextStyle(color: Colors.black),
      ),
    );
  }).toList(),
  style: TextStyle(color: Colors.black),
  dropdownColor: Colors.white,
  elevation: 4,
  icon: Icon(Icons.arrow_drop_down),
  decoration: InputDecoration(
    enabledBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: Color(0xFF333333)),
    ),
    focusedBorder: UnderlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFf0D27f)),
    ),
  ),
  onChanged: (value) {
    setState(() {
      selectedTypeId = value; // Simpan nilai ID yang dipilih
    });
  },
),
                        SizedBox(height: 16.0),
                        TextFormField(
                          controller: _keteranganController,
                          decoration: InputDecoration(
                            labelText: 'Keterangan',
                            labelStyle: TextStyle(color: Color(0xFF333333)),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF333333)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFf0D27f)),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Keterangan tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16.0),
                        TextFormField(
                          controller: _dariController,
                          decoration: InputDecoration(
                            labelText: 'Dari',
                            labelStyle: TextStyle(color: Color(0xFF333333)),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF333333)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFf0D27f)),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                               return 'Dari dari boleh kosong';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16.0),
                        TextFormField(
                          controller: _keController,
                          decoration: InputDecoration(
                            labelText: 'Ke',
                            labelStyle: TextStyle(color: Color(0xFF333333)),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF333333)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFf0D27f)),
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                               return 'Tujuan tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 16.0),
                        TextFormField(
                          controller: _tanggalController,
                          decoration: InputDecoration(
                            labelText: 'Tanggal Penggunaan',
                            labelStyle: TextStyle(color: Color(0xFF333333)),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFF333333)),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(color: Color(0xFFf0D27f)),
                            ),
                          ),
                          readOnly: true,
                          onTap: () => _selectDate(context),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                               return 'Tanggal belum di pilih';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 32.0),
                   Center(
  child: Container(
    width: 200, // Tentukan lebar tombol di sini
    margin: EdgeInsets.symmetric(horizontal: 16), // Tambahkan margin jika diperlukan
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Color.fromARGB(255, 3, 90, 160),
        foregroundColor: Color.fromARGB(255, 247, 245, 245),
      ),
      onPressed: () {
        if (_formKey.currentState?.validate() == true) {
          // Process data
          Simpan(context);
        }
      },
      child: Text('Simpan'),
    ),
  ),
),

                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
/*
void main() {
  runApp(MaterialApp(
    home: FormRequestGoCorp(),
  ));
}
*/