import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

class ScanBarcode extends StatefulWidget {
  @override
  _ScanBarcodeState createState() => _ScanBarcodeState();
}

class _ScanBarcodeState extends State<ScanBarcode> {
  String scannedCode = "Belum ada data";

  // Fungsi untuk memulai pemindaian barcode
  Future<void> startBarcodeScan() async {
    try {
      final barcode = await FlutterBarcodeScanner.scanBarcode(
        "#ff6666", // Warna garis pemindai (merah)
        "Batal", // Teks tombol batal
        true, // Gunakan flash (true untuk mengaktifkan opsi flash)
        ScanMode.BARCODE, // Mode scan: BARCODE atau QR_CODE
      );

      if (!mounted) return;

      setState(() {
        scannedCode = barcode == '-1' ? "Pemindaian dibatalkan" : barcode;
      });
    } catch (e) {
      setState(() {
        scannedCode = "Terjadi kesalahan: $e";
      });
    }
  }

  // Fungsi untuk menyalin teks ke clipboard
  void copyToClipboard() {
    Clipboard.setData(ClipboardData(text: scannedCode));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Teks berhasil disalin!")),
    );
  }

  // Fungsi untuk membuka URL jika hasil scan berupa tautan
  Future<void> openUrl() async {
    final Uri url = Uri.parse(scannedCode);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("URL tidak valid!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isUrl = Uri.tryParse(scannedCode)?.hasAbsolutePath ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text('Scan Barcode', style: TextStyle(color: Color(0xFFF0D27F))),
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
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Menampilkan hasil scan dengan style yang lebih elegan
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      blurRadius: 10,
                      spreadRadius: 2,
                      offset: Offset(0, 5),
                    )
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Hasil Barcode:',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),
                    SelectableText(
                      scannedCode,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.black87),
                    ),
                    SizedBox(height: 10),
                    // Jika hasil scan berupa URL, tampilkan tombol "Buka Link"
                    if (isUrl)
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: openUrl,
                        icon: Icon(Icons.open_in_browser, color: Colors.white),
                        label: Text("Buka Link", style: TextStyle(color: Colors.white)),
                      )
                    else
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: copyToClipboard,
                        icon: Icon(Icons.copy, color: Colors.white),
                        label: Text("Salin Teks", style: TextStyle(color: Colors.white)),
                      ),
                  ],
                ),
              ),
              SizedBox(height: 30),

              // Tombol untuk memulai scan
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: startBarcodeScan,
                child: Text(
                  'Mulai Scan Barcode',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
