import 'package:flutter/material.dart';
import 'package:vci_001_flutter/trackingproposal/tabs/tab1.dart';
//import 'package:vci_001_flutter/trackingproposal/tabs/tab2.dart';
import 'package:vci_001_flutter/trackingproposal/tabs/tab3.dart';
import 'package:vci_001_flutter/SplashScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';


class TrackingProposalRoot extends StatefulWidget {
  @override
  _TrackingProposalRoot createState() => _TrackingProposalRoot();
}

class _TrackingProposalRoot extends State<TrackingProposalRoot> {
  late SharedPreferences prefs; // Deklarasikan prefs di dalam class

  @override
  void initState() {
    super.initState();
    _initializePrefs(); // Panggil fungsi untuk inisialisasi SharedPreferences
  }

  // Fungsi untuk inisialisasi SharedPreferences
  void _initializePrefs() async {
    prefs = await SharedPreferences.getInstance();
  }

  //int _currentIndex = 0;
  final List<Widget> _tabs = [
    Tab1(),
   // Tab2(),
    Tab3(),
  ];

  @override
  Widget build(BuildContext context) {
  return DefaultTabController(
    length: _tabs.length,
    child: Scaffold(
      appBar: AppBar(
        title: Text('Proposal Mkt',style: TextStyle(color:Color(0xFFf0D27f))),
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
         actions: [
    IconButton(
      icon: Icon(Icons.home),
      onPressed: () {
          Get.toNamed('/HomePage');
      },
    ),
  ],
        
        bottom: TabBar(
        /*  onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },*/
          tabs: [
            Tab(text: 'Approval'),
        //    Tab(text: 'Sudah Proses'),
            Tab(text: 'Tracking'),
          ],
          labelColor: Colors.white, 
                    unselectedLabelColor: Color(0xFFf0D27f), // Ganti dengan warna yang diinginkan
        ),
      ),
body: TabBarView(
  physics: NeverScrollableScrollPhysics(), // supaya tab hanya bisa dipilih via TabBar
  children: _tabs,
),

    ),
  );
}


  void _handleLogout() {
    prefs.clear();

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => SplashScreen(),
      ),
    );
  }
}
