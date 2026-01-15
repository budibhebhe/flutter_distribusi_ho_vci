import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';

class FormRequestGoCorpEdit extends StatefulWidget {
  @override
  _FormRequestGoCorpEdit createState() => _FormRequestGoCorpEdit();
}

class _FormRequestGoCorpEdit extends State<FormRequestGoCorpEdit> {
  final _formKey = GlobalKey<FormState>();
  late String user_id;
  late SharedPreferences prefs;
  List<Map<String, dynamic>> data_type = [];
  String? selectedType;
  TextEditingController _keteranganController = TextEditingController();
  TextEditingController _dariController = TextEditingController();
  TextEditingController _keController = TextEditingController();
  TextEditingController _tanggalController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    initializeData();
    myFunction();
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    _dariController.dispose();
    _keController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  Future<void> initializeData() async {
    prefs = await SharedPreferences.getInstance();
    user_id = prefs.getString("user_id") ?? "";

    // Fetch existing data
    final existingData = await fetchExistingData(user_id);
    if (existingData != null) {
      setState(() {
        _keteranganController.text = existingData['keterangan'] ?? '';
        _dariController.text = existingData['dari'] ?? '';
        _keController.text = existingData['ke'] ?? '';
        _tanggalController.text = existingData['tanggal_penggunaan'] ?? '';
        selectedType = existingData['type'];
      });
    }
  }

  Future<Map<String, dynamic>?> fetchExistingData(String userId) async {
    // Replace with your API call
    final response = await http.post(
      Uri.parse(link_edit_gocorp_data),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'user_id': userId,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      return jsonResponse['data'];
    } else {
      print('Failed to fetch existing data. Status code: ${response.statusCode}');
      return null;
    }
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
                          value: selectedType,
                          hint: Text('Pilih Type'),
                          items: data_type.map<DropdownMenuItem<String>>((item) {
                            final nama = item['nama'] as String?;
                            return DropdownMenuItem<String>(
                              value: nama,
                              child: Text(
                                nama ?? '',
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
                              selectedType = value;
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
                              return 'Please enter a description';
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
                              return 'Please enter the starting point';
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
                              return 'Please enter the destination';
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
                              return 'Please select a date';
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 32.0),
                        Center(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFFf0D27f),
                              foregroundColor: Color(0xFF333333),
                            ),
                            onPressed: () {
                              if (_formKey.currentState?.validate() == true) {
                                // Process data
                              }
                            },
                            child: Text('Submit'),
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

void main() {
  runApp(MaterialApp(
    home: FormRequestGoCorpEdit(),
  ));
}
