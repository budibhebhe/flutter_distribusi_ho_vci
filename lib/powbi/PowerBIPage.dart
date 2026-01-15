import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/services.dart'; // Untuk mengatur orientasi layar

class PowerBIPage extends StatefulWidget {
  @override
  _PowerBIPageState createState() => _PowerBIPageState();
}

class _PowerBIPageState extends State<PowerBIPage> {
  WebViewController? controller;
  String Regional = "Power BI Report";
  String Link_powbi = "";
  bool isLandscape = false; // Menyimpan status orientasi saat ini

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      setState(() {
        Regional = args['Regional'] ?? "Power BI Report";
        Link_powbi = args['Link'] ?? "";
      });

      if (Link_powbi.isNotEmpty) {
        Future.delayed(Duration(milliseconds: 100), () {
          controller?.loadRequest(Uri.parse(Link_powbi));
        });
      }
    }
  }

  // Fungsi untuk mengganti orientasi layar
  void toggleOrientation() {
    setState(() {
      isLandscape = !isLandscape;
    });

    if (isLandscape) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }
  }

  @override
  void dispose() {
    // Kembalikan orientasi ke portrait saat keluar dari halaman
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(Regional, style: TextStyle(color: Color(0xFFf0D27f),fontSize: 16)),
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
      body: Link_powbi.isNotEmpty
          ? WebViewWidget(controller: controller!)
          : Center(child: Text('Report tidak bisa di akses', style: TextStyle(color: Color(0xFFf0D27f)))), 

     //Tombol untuk mengganti orientasi
      floatingActionButton: FloatingActionButton(
        onPressed: toggleOrientation,
        backgroundColor: Color(0xFFF0D27F),
        child: Icon(isLandscape ? Icons.screen_lock_portrait : Icons.screen_lock_landscape),
      ),
    );
  }
}
