import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
class AbsenPage extends StatefulWidget {
const AbsenPage({Key? key}) : super(key: key);

  @override
  State<AbsenPage> createState() => _AbsenPageState();
}

class _AbsenPageState extends State<AbsenPage> {
  String? scanResult;
  bool isLoading = false;
  Map<String, dynamic>? pesertaData;

  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

  Future<Position?> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lokasi tidak aktif, harap nyalakan GPS")),
      );
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Izin lokasi ditolak")),
        );
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Izin lokasi ditolak permanen")),
      );
      return null;
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Future<void> scanQRCode() async {
    try {
      String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
        "#ff6666", // warna garis scanner
        "Batal", // tombol batal
        true, // flash on/off
        ScanMode.QR,
      );

      if (barcodeScanRes == "-1") return; // batal

      setState(() {
        scanResult = barcodeScanRes;
        isLoading = true;
      });

      // Ambil lokasi
     /* 
      Position? pos = await _getCurrentLocation();
      if (pos == null) {
        setState(() => isLoading = false);
        return;
      }
      */

    //  await absenPeserta(barcodeScanRes, pos.latitude, pos.longitude);
     await absenPeserta(barcodeScanRes, 0, 0);
    } catch (e) {
      setState(() {
        scanResult = "Gagal scan: $e";
      });
    }
  }

  Future<void> absenPeserta(String kodeBarcode, double lat, double lng) async {
    try {
     //  print(lng);
      var url = Uri.parse("http://ss_sales_mobile.vci.co.id/abg_vci/api/Event/absen");
    /*  var response = await http.post(url, body: {
        "kode_barcode": kodeBarcode,
        "latitude": lat.toString(),
        "longitude": lng.toString(),
      }); ini kalo form data
*/
         var response = await http.post(
      url,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
         'user': await getUserId(),
        "kode_barcode": kodeBarcode,
        "latitude": lat.toString(),
        "longitude":  lng.toString(),
      }),
    );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        setState(() {
          isLoading = false;
          pesertaData = data;
        });

        // tampilkan snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["message"]),
            backgroundColor: data["status"] ? Colors.green : Colors.red,
          ),
        );
      } else {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal koneksi ke server")),
        );
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
     appBar: AppBar(
      title: Text('Absensi Peserta', style: TextStyle(color: Color(0xFFf0D27f))),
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
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
if (isLoading)
  Container(
    alignment: Alignment.center,
    child: const SizedBox(
      width: 60,   // atur ukuran lebar
      height: 60,  // atur ukuran tinggi
      child: CircularProgressIndicator(
        strokeWidth: 6, // tebal garis loading
        valueColor: AlwaysStoppedAnimation<Color>(Colors.blueAccent), // warna loading
      ),
    ),
  ),


if (pesertaData != null && pesertaData!["data"] != null) ...[
  Card(
    color: pesertaData!["status"] == true ? Colors.green[100] : Colors.red[100],
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    elevation: 6,
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Nama: ${pesertaData!["data"]["nama_peserta"]}",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: pesertaData!["status"] == true ? Colors.green[900] : Colors.red[900],
            ),
          ),
          const SizedBox(height: 8),
          Text("Event: ${pesertaData!["data"]["nama_event"]}"),
          Text("Email: ${pesertaData!["data"]["email"]}"),
          Text("No HP: ${pesertaData!["data"]["no_hp"]}"),
          Text("Waktu Hadir: ${pesertaData!["data"]["waktu_hadir"]}"),
        ],
      ),
    ),
  ),
]


          ],
        ),
      ),

      /// Tombol scan melayang di bawah tengah
      floatingActionButton: FloatingActionButton.extended(
        onPressed: scanQRCode,
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.qr_code_scanner, size: 28, color: Colors.white,),
        label: const Text("Scan QR", style: TextStyle(fontSize: 18, color: Colors.white,)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
