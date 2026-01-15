import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'package:get/get.dart';

class PowerbiList extends StatefulWidget {
  @override
  _PowerbiListState createState() => _PowerbiListState();
}

class _PowerbiListState extends State<PowerbiList> {
  bool isLoading = true;
  List<Map<String, dynamic>> cardData = [];
  late SharedPreferences prefs;
  late String userId;

  @override
  void initState() {
    super.initState();
    initializeData();
  }

  Future<void> initializeData() async {
    prefs = await SharedPreferences.getInstance();
    userId = prefs.getString("user_id") ?? "";
    await myFunction();
  }

  Future<void> myFunction() async {
    try {
      final response = await http.post(
        Uri.parse(link_powerbi),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'user': userId,
          'vci': token,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        if (jsonResponse['status'] == '1') {
          if (mounted) {
            setState(() {
              cardData = List<Map<String, dynamic>>.from(jsonResponse['data']);
              isLoading = false;
            });
          }
        } else {
          print('Status: ${jsonResponse['message']}');
          if (mounted) {
            setState(() {
              isLoading = false;
            });
          }
        }
      } else {
        print('Gagal mengirim data ke server');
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
        title: Text('Report PowerBI', style: TextStyle(color: Color(0xFFF0D27F))),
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
        },
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : Container(
                color: Colors.white10,
                padding: EdgeInsets.all(10.0),
                child: ListView.builder(
                  itemCount: cardData.length,
                  itemBuilder: (context, index) {
                    return buildCard(index);
                  },
                ),
              ),
      ),
    );
  }

  Widget buildCard(int index) {
    return GestureDetector(
      onTap: () async {
        Get.toNamed(
          "/PowerBIPage",
          arguments: {
            'Regional': cardData[index]['Regional'],
            'Link': cardData[index]['Link'],
          },
        );
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 5, horizontal: 5),
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Color.fromARGB(255, 1, 24, 32),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.pie_chart, color: Colors.white),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cardData[index]['Regional'] ?? "Unknown",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    "klik untuk melihat report",
                    style: TextStyle(color: Colors.grey[400]),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 20),
          ],
        ),
      ),
    );
  }
}
