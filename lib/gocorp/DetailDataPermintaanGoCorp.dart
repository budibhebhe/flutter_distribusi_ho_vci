import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
//import 'package:get/get.dart';

class DetailDataPermintaanGoCorp extends StatefulWidget {
  @override
  _DetailDataPermintaanGoCorp createState() => _DetailDataPermintaanGoCorp();
  
}
class _DetailDataPermintaanGoCorp extends State<DetailDataPermintaanGoCorp> {

   final _formKey = GlobalKey<FormState>();
TextEditingController _noteController = TextEditingController();
  TextEditingController tanggalPenggunaanControllerAdd = TextEditingController();
  TextEditingController dariControllerAdd = TextEditingController();
  TextEditingController keControllerAdd = TextEditingController();

    TextEditingController _keaddController = TextEditingController();
    TextEditingController _dariaddController = TextEditingController();
    TextEditingController _tanggaladdController = TextEditingController();
     
final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  String? userId;
 bool isLoading = true;
  List<dynamic> cardData = [];
  List<Map<String, dynamic>> itemData = [];
  late String itemId;
  late String approval_status;
  
 


   

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Dapatkan nilai itemId dari argumen
   // itemId = ModalRoute.of(context)!.settings.arguments as String;
      Map<String, dynamic> arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    //if (arguments != null) {
      itemId = arguments['id'] ?? '';  
    //}
    _loadUserId();
    myFunction();
  }

  Future<String?> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString("user_id");
  }

    Future<void> _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? id = prefs.getString("user_id");
    setState(() {
      userId = id;
    });
  }

 Future<void> myFunction() async {
 // print(itemId);

  try {
    final response = await http.post(
      Uri.parse(link_detail_request_voucher),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'user': await getUserId(),
        'vci': token,
        'id': itemId,
      }),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);


      if (jsonResponse['status'] == '1') {
        setState(() {
          cardData = List<Map<String, dynamic>>.from(jsonResponse['data']);
          itemData = List<Map<String, dynamic>>.from(jsonResponse['detail']);
           approval_status = jsonResponse['Approval'];
          isLoading = false;
        });
      } else {
        print('Gagal mendapatkan data. Status: ${jsonResponse['message']}');
        setState(() {
          isLoading = false;
        });
      }

      // Tambahkan kondisi berhenti untuk menghentikan rekursi ketika isLoading sudah false
      if (isLoading) {
        myFunction();
      }
    } else {
      print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
      setState(() {
        isLoading = false;
      });
    }
  } catch (error) {
    print('Error: $error');
    
    // Tambahkan kondisi berhenti untuk menghentikan rekursi ketika isLoading sudah false
    if (isLoading) {
      myFunction();
    }
  }
}
Color getCardColor() {
  final statusNumber =approval_status;// cardData[index]['status_number'];

  if (statusNumber == '1') {
    return Color.fromARGB(255, 213, 215, 213); // Belum mengajukan approval
  } else if (statusNumber == '2') {
    return Color.fromARGB(255, 235, 198, 11); // Menunggu approval atasan
  } else if (statusNumber == '3') {
     return Color.fromARGB(255, 181, 225, 245);  // Menunggu approval HRD
  } else if (statusNumber == '4') {
    return Color.fromARGB(255, 181, 241, 113); // Approval sudah lengkap
  } else {
    //return Colors.grey; 
     return Color.fromARGB(255, 248, 88, 88);// Status tidak dikenali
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
               myFunction();
            },
            child: Text('OK'),
          ),
        ],
      );
    },
  );
}





Future<void> Tambah_perjalanan(BuildContext context) async {
final String dari = _dariaddController.text;
final String ke = _keaddController.text;
final String tgl_penggunaan = _tanggaladdController.text;
//print('$dari, $ke, $tgl_penggunaan');


  try {
  final response = await http.post(
    Uri.parse(link_tambah_perjalanan_gocorp),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'id': itemId,
      'tgl_penggunaan': tgl_penggunaan,
      'dari': dari,
      'ke': ke
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
 if (jsonResponse['status'] == '1') {
  _dariaddController.clear();
_keaddController.clear();
_tanggaladdController.clear();
  _showResponseAlert(context,'Berhasil tambah perjalanan');

  myFunction();
 //  print('berhasil');
}
 else {
     _showResponseAlert(context,'Gagal tambah perjalanan');
       myFunction();
     // print('gagal');
    }
  } else {
      // myFunction();
     _showResponseAlert(context,'Gagal mengirim data ke server. Status code: ${response.statusCode}');
     myFunction();
   //print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
  }
} catch (error) {
  myFunction();
  //print('Terjadi kesalahan: $error');
}


}


// proses tambah perjalanan

void _showAddDialogAdd(BuildContext context) {
  showModalBottomSheet(
    isScrollControlled: true,
    context: context,
    builder: (BuildContext context) {
      return Padding(

       padding: EdgeInsets.only(
  top: 16.0, // Padding atas
  bottom: MediaQuery.of(context).viewInsets.bottom, // Padding bawah (dengan mengambil tinggi keyboard)
  left: 8.0, // Padding kiri
  right: 8.0, // Padding kanan
),
        child: Form(
          key: _formKey, // Tambahkan key di sini
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Tambah perjalanan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextFormField(
                controller: _tanggaladdController,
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
              TextFormField(
                controller: _dariaddController,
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
                    return 'Dari tidak boleh kosong';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _keaddController,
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
              SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 234, 65, 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0), // Bentuk sudut tombol
                        ),
                        elevation: 5.0,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Text('Close', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState?.validate() == true) {
                       Tambah_perjalanan(context);
                          Navigator.pop(context);
                          // showConfirmationDialogTambahPerjalanan(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 3, 90, 160),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.0), // Bentuk sudut tombol
                        ),
                        elevation: 5.0,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Text('Simpan', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}







Future<void> Delete_perjalanan(String value, BuildContext context) async {

  try {
  final response = await http.post(
    Uri.parse(link_delete_gocorp),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'id' : value,
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    if (jsonResponse['status'] == '1') {
      //   
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
           content: Text('${jsonResponse['msg']}'),
          backgroundColor: Colors.green,
        ),
      );
       myFunction(); 
     // print('berhasil');
    } else {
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





Future<void> Edit_perjalanan(Map<String, dynamic> data, BuildContext context) async {
  final String dari = data['dari'];
  final String ke = data['ke'];
  final String tgl_penggunaan = data['tanggal_penggunaan'];
  final String id = data['id'];


//print('$dari, $ke, $tgl_penggunaan , $id');


  try {
  final response = await http.post(
    Uri.parse(link_edit_gocorp),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'id': id,
      'tgl_penggunaan': tgl_penggunaan,
      'dari': dari,
      'ke': ke
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
 if (jsonResponse['status'] == '1') {
  _dariaddController.clear();
_keaddController.clear();
_tanggaladdController.clear();
  _showResponseAlert(context,'Berhasil tambah perjalanan');

  myFunction();
 //  print('berhasil');
}
 else {
     _showResponseAlert(context,'Gagal tambah perjalanan');
       myFunction();
     // print('gagal');
    }
  } else {
      // myFunction();
     _showResponseAlert(context,'Gagal mengirim data ke server. Status code: ${response.statusCode}');
     myFunction();
   //print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
  }
} catch (error) {
  myFunction();
  //print('Terjadi kesalahan: $error');
}


}









Future<void> Ajukan_approval( BuildContext context) async {
  try {
  final response = await http.post(
    Uri.parse(link_ajukan_approval_gocorp),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'id': itemId
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
 if (jsonResponse['status'] == '1') {
  _showResponseAlert(context,'Berhasil ajukan approval');
 myFunction();
 //  print('berhasil');
}
 else {
     _showResponseAlert(context,'Gagal ajukan approval');
      myFunction();
     // print('gagal');
    }
  } else {
       myFunction();
     _showResponseAlert(context,'Gagal mengirim data ke server. Status code: ${response.statusCode}');
    // myFunction();
   //print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
  }
} catch (error) {
  myFunction();
  //print('Terjadi kesalahan: $error');
}


}



Future<void> Approval1(String val, BuildContext context) async {
  final String note = _noteController.text;
  //print(val);
   //print(note);
    //  print(itemId);

  if (note == '') {
    alert(context, 'Note tidak boleh kosong');
  } else {

  try {
  final response = await http.post(
    Uri.parse(link_approval1_gocorp),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'note': note,
      'val': val,
      'id': itemId
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
 if (jsonResponse['status'] == '1') {
  _showResponseAlert(context,'Berhasil approve');
 _noteController.clear();
     myFunction();
  //print('berhasil');
}
 else {
     _showResponseAlert(context,'Gagal approve');
      myFunction();
      print('gagal');
    }
  } else {
       myFunction();
     _showResponseAlert(context,'Gagal mengirim data ke server. Status code: ${response.statusCode}');
    // myFunction();
   //print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
  }
} catch (error) {
  myFunction();
  //print('Terjadi kesalahan: $error');
}

  }
  
}






Future<void> Approval2(String val, BuildContext context) async {
  final String note = _noteController.text;
  //print(val);
   //print(note);
    //  print(itemId);

  if (note == '') {
    alert(context, 'Note tidak boleh kosong');
  } else {

  try {
  final response = await http.post(
    Uri.parse(link_approval2_gocorp),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'note': note,
      'val': val,
      'id': itemId
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
 if (jsonResponse['status'] == '1') {
  _showResponseAlert(context,'Berhasil approve');
 _noteController.clear();
     myFunction();
  //print('berhasil');
}
 else {
     _showResponseAlert(context,'Gagal approve');
      myFunction();
    //  print('gagal');
    }
  } else {
       myFunction();
     _showResponseAlert(context,'Gagal mengirim data ke server. Status code: ${response.statusCode}');
    // myFunction();
   //print('Gagal mengirim data ke server. Status code: ${response.statusCode}');
  }
} catch (error) {
  myFunction();
  //print('Terjadi kesalahan: $error');
}

  }
  
}

 
/*
Future<void> showConfirmationDialog(BuildContext context, String value) async {
  String text = '';

  if (value == 'N') {
    text = 'Reject';
  } else if (value == 'Y') {
    text = 'Approve';
  }

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Konfirmasi'),
        content: Text('Apakah anda yakin ingin melakukan $text?'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await Update(value, context);
            },
            child: Text('Ya'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Tidak'),
          ),
        ],
      );
    },
  );
}
*/

Future<void> Update(String value, BuildContext context) async {
  /*final String note = _noteController.text;
  if (value == 'N' && note == '') {
    alert(context, 'Jika reject note tidak boleh kosong');
  } else {
  try {
  final response = await http.post(
    Uri.parse(Link_approval_faktur),
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    },
    body: json.encode({
      'user': await getUserId(),
      'vci': token,
      'id': itemId,
      'note': note,
      'val' : value,
    }),
  );

  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonResponse = json.decode(response.body);
    if (jsonResponse['status'] == '1') {
      //   
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${jsonResponse['msg']}'),
          backgroundColor: Colors.green,
        ),
      );
       myFunction(); 
     // print('berhasil');
    } else {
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
  */
}


void alert(BuildContext context, String message) {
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
       key: _scaffoldKey,
       appBar: AppBar(
        title: Text('Detail pengajuan GoCorp',style: TextStyle(color:Color(0xFFf0D27f))),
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
      body: 
      RefreshIndicator(
        onRefresh: () async {
          setState(() {
            isLoading = true;
            cardData = [];
          });
          await myFunction();
        }, child:isLoading
          ? Center(
              child: CircularProgressIndicator(), // Tampilkan loading jika masih memuat data
            )
          :ListView.builder(
        itemCount: cardData.length,
        itemBuilder: (context, index) {
          return buildCard(index);
        },
      ),
      
       ),
    );
  }

String ubahFormatTanggal(String tanggal) {
  try {
    if (tanggal.isEmpty) return '-'; // Jika kosong, tampilkan '-'

    DateTime parsedDate = DateTime.parse(tanggal); // Parsing string ke DateTime
    return DateFormat('Y/m/d', 'id_ID').format(parsedDate); // Format baru
  } catch (e) {
    return 'Format Salah'; // Jika gagal parsing
  }
}

Widget buildCard(int index) {
  
  return Card(
    elevation: 3,
    margin: EdgeInsets.all(10),
    color: Colors.white,
     child:Padding(
              padding: EdgeInsets.all(5.0),
    child: Column(
     
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          SizedBox(height: 10),
            buildDataRow('No Dokumen', '${cardData[index]['no_dokumen']}'),
            buildDataRow('Pegawai', '${cardData[index]['employee_name']}'),
            buildDataRow('NIK', '${cardData[index]['employee_nik']}'),
            buildDataRow('Departemen', '${cardData[index]['departemen_name']}'),
            buildDataRow('Jabatan', '${cardData[index]['jabatan_name']}'),
            buildDataRow('Cabang', '${cardData[index]['cabang_name']}'),
            buildDataRow('Status', '${cardData[index]['status_approval']}'),
            buildDataRow('Tgl Permintaan', '${cardData[index]['tgl_permintaan']}'),
             buildDataRow('Keterangan', '${cardData[index]['keterangan']}'),
             
        ],
        
      ),
           
        ),

         SizedBox(height: 10),
           if (approval_status == '1')
          Row(
  mainAxisAlignment: MainAxisAlignment.end, // Posisikan ikon di sebelah kanan
  children: [
   Container(
  width: 40, // Lebar kotak
  height: 40, // Tinggi kotak
  decoration: BoxDecoration(
    color: Color(0xFF333333), // Warna latar belakang kotak
    borderRadius: BorderRadius.circular(8), // Bentuk kotak (misalnya, sudut melengkung)
  ),
  child: IconButton(
    icon: Icon(Icons.add, size: 20, color: Color(0xFFf0D27f)),
    onPressed: () {
      _showAddDialogAdd(context);
    },
  ),
)

  ],
),

                   SizedBox(height: 10),  
  Padding(
  padding: EdgeInsets.only(left:16),
  child: Text(
    "Rute perjalanan",
    style: TextStyle(
      color: Colors.blueGrey,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    ),
  ),
),      buildDetailsCard(context),
          SizedBox(height: 10),
       

         SizedBox(height: 10),
   if (approval_status=='3' && cardData[index]['hrd']== userId || approval_status=='2' && cardData[index]['atasan']== userId)
  TextField(
  controller: _noteController,
  style: TextStyle(color: Color(0xFF333333)),
  maxLines: null, // Set to null for unlimited lines, or a specific number for a limited number of lines
  decoration: InputDecoration(
    filled: true,
    fillColor: Colors.white,
    hintText: 'Note',
    labelStyle: TextStyle(color: Colors.grey),
    border: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFf0D27f)),
    ),
  ),
),

 SizedBox(height: 10),


         if (approval_status=='3' && cardData[index]['hrd']== userId)
           Row(
          children: [
            Expanded(
             child: ElevatedButton(
  onPressed: () {
    showConfirmationDialogRHrd(context,'N');
  },
  style: ElevatedButton.styleFrom(
  backgroundColor: Color.fromARGB(255, 234, 65, 13), // Ubah warna tombol sesuai keinginan Anda
  ),
  child: Text('Reject GA',style: TextStyle(color: Colors.white),),
),

            ),
          //  SizedBox(width: 8),
          ],
        ),





  if (approval_status=='3' && cardData[index]['hrd']== userId)
           Row(
          children: [
             SizedBox(height: 10),
            Expanded(
             child: ElevatedButton(
   onPressed: () {
    showConfirmationDialogRHrd(context,'Y');
  },
  style: ElevatedButton.styleFrom(
  backgroundColor: Color.fromARGB(255, 53, 241, 84), // Ubah warna tombol sesuai keinginan Anda
  ),
  child: Text('Approval GA',style: TextStyle(color: Colors.white),),
),

            ),
           // SizedBox(width: 8),
          ],
        ),





if (approval_status=='2' && cardData[index]['atasan']==userId)
           Row(
          children: [
             SizedBox(height: 10),
            Expanded(
             child: ElevatedButton(
  onPressed: () {
    showConfirmationDialogRAtasan(context,'N');
  },
  style: ElevatedButton.styleFrom(
  backgroundColor: Color.fromARGB(255, 234, 65, 13), // Ubah warna tombol sesuai keinginan Anda
  ),
  child: Text('Reject Atasan',style: TextStyle(color: Colors.white),),
),

            ),
          //  SizedBox(width: 8),
          ],
        ),

 
  if (approval_status=='2' && cardData[index]['atasan']== userId)
           Row(
          children: [
             SizedBox(height: 10),
            Expanded(
             child: ElevatedButton(
   onPressed: () {
     showConfirmationDialogRAtasan(context,'Y');
  },
  style: ElevatedButton.styleFrom(
  backgroundColor: Color.fromARGB(255, 53, 241, 84), // Ubah warna tombol sesuai keinginan Anda
  ),
  child: Text('Approval Atasan',style: TextStyle(color: Colors.white),),
),

            ),
         //   SizedBox(width: 8),
          ],
        ),



  if (approval_status=='1')
  //SizedBox(height: 10),
           Row(
            
          children: [
            Expanded(
             child: ElevatedButton(
   onPressed: () {
    showConfirmationDialogPapproval(context);
  },
  style: ElevatedButton.styleFrom(
  backgroundColor: Color.fromARGB(255, 3, 90, 160),// Ubah warna tombol sesuai keinginan Anda
  ),
  child: Text('Ajukan Approval',style: TextStyle(color: Colors.white),),
),

            ),
         //   SizedBox(width: 8),
          ],
        ),


  SizedBox(height: 10),

      ],
       ),
    ),
      
  );
  
}


Future<void> showConfirmationDialogRHrd(BuildContext context, String value) async {
   String text = '';
   String val = '0';

  if (value == 'N') {
    text = 'Reject';
    val = '2';
  } else if (value == 'Y') {
     val = '1';
  } 

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Konfirmasi'),
        content: Text('Apakah anda yakin ingin melakukan $text permintaan ?'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await Approval2(val, context);
            },
            child: Text('Ya'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Tidak'),
          ),
        ],
      );
    },
  );
}





Future<void> showConfirmationDialogRAtasan(BuildContext context, String value) async {
   String text = '';
String val = '0';
  if (value == 'N') {
    text = 'Reject';
    val = '2';
  } else if (value == 'Y') {
     val = '1';
  } 

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Konfirmasi'),
        content: Text('Apakah anda yakin ingin melakukan $text permintaan ?'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
            await Approval1(val, context);
            },
            child: Text('Ya'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Tidak'),
          ),
        ],
      );
    },
  );
}




Future<void> showConfirmationDialogPapproval(BuildContext context) async {
 // String text = '';

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Konfirmasi'),
        content: Text('Apakah anda yakin ingin mengajukan approval  ?'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
            Ajukan_approval(context);
            },
            child: Text('Ya'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Tidak'),
          ),
        ],
      );
    },
  );
}




Future<void> showConfirmationDialogTambahPerjalanan(BuildContext context) async {
 // String text = '';

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Konfirmasi'),
        content: Text('Apakah anda ,enambah perjalanan  ?'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
             // await Update(value, context);
            },
            child: Text('Ya'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text('Tidak'),
          ),
        ],
      );
    },
  );
}









Widget buildDetailsCard(BuildContext context) {
  return Column(
    children: itemData.asMap().entries.map((entry) {
      // int index = entry.key;
      Map<String, dynamic> data = entry.value;

      return Card(
        elevation: 3,
        margin: EdgeInsets.all(10),
        color: Color.fromARGB(255, 240, 248, 250),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: 
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
               //   buildDataRow('Id', '${data['id']}'),
                  buildDataRow('Tgl Penggunaan', '${data['tanggal_penggunaan']}'),
                  buildDataRow('Dari', '${data['dari']}'),
                  buildDataRow('Ke', '${data['ke']}'),
                  if (approval_status == '1')
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 3, 90, 160),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: IconButton(
                              icon: Icon(Icons.edit, size: 15, color: Color.fromARGB(255, 249, 249, 248)),
                              onPressed: () {
                                _showEditDialog(context, data);
                              },
                            ),
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: Color.fromARGB(255, 246, 54, 54),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: IconButton(
                              icon: Icon(Icons.delete, size: 15, color: Color.fromARGB(255, 243, 240, 240)),
                              onPressed: () {
                                showConfirmationDialogHapus(context, data['id']);
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(8.0),
                bottomRight: Radius.circular(8.0),
              ),
              child: Container(
                height: 10,
                color: getCardColor(),
              ),
            ),
          ],
        ),
      );
    }).toList(),
  );
}



Future<void> showConfirmationDialogHapus(BuildContext context, String value) async {
 // String text = '';

  await showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Konfirmasi'),
        content: Text('Apakah anda yakin ingin melakukan hapus data perjalanan id $value ?'),
        actions: <Widget>[
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await Delete_perjalanan(value, context);
            },
            child: Text('Ya'),
          ),
          TextButton(
            onPressed: () {
             
              Navigator.of(context).pop();
              
            },
            child: Text('Tidak'),
          ),
        ],
      );
    },
  );
}

void _showEditDialog(BuildContext context, Map<String, dynamic> data) {
  TextEditingController tanggalPenggunaanControllerEdit = TextEditingController(text: data['tanggal_penggunaan']);
  TextEditingController dariControllerEdit = TextEditingController(text: data['dari']);
  TextEditingController keControllerEdit = TextEditingController(text: data['ke']);
  TextEditingController idControllerEdit = TextEditingController(text: data['id']);
  
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (BuildContext context) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Edit perjalanan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  // TextField dengan tipe DatePicker untuk tanggal_penggunaan
                  TextField(
                    controller: tanggalPenggunaanControllerEdit,
                    decoration: InputDecoration(labelText: 'Tanggal Penggunaan'),
                    readOnly: true,
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (pickedDate != null) {
                        String formattedDate = "${pickedDate.toLocal()}".split(' ')[0];
                        setState(() {
                          tanggalPenggunaanControllerEdit.text = formattedDate;
                        });
                      }
                    },
                  ),
                  TextField(
                    controller: dariControllerEdit,
                    decoration: InputDecoration(labelText: 'Dari'),
                  ),
                  TextField(
                    controller: keControllerEdit,
                    decoration: InputDecoration(labelText: 'Ke'),
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color.fromARGB(255, 234, 65, 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0), // Bentuk sudut tombol
                            ),
                            elevation: 5.0, // Ubah warna tombol 
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Text('Close', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                             Navigator.pop(context);
                            setState(() {
                              data['tanggal_penggunaan'] = tanggalPenggunaanControllerEdit.text;
                              data['dari'] = dariControllerEdit.text;
                              data['ke'] = keControllerEdit.text;
                              data['id'] = idControllerEdit.text;
                            });
                            await Edit_perjalanan(data, context);
                            
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color.fromARGB(255, 3, 90, 160),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0), // Bentuk sudut tombol
                            ),
                            elevation: 5.0, // Ubah warna tombol 
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Text('Simpan', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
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
        _tanggaladdController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }





















//tambah perjalanan















//row data atas

Widget buildDataRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 2.0),
    child: Table(
      columnWidths: {
        0: FlexColumnWidth(6), // Lebar kolom label
        1: FlexColumnWidth(0.1), // Lebar kolom pembatas ":"
        2: FlexColumnWidth(8), // Lebar kolom value
      },
      children: [
      TableRow(
          children: [
            TableCell(
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  '$label',
                  style: TextStyle(color: const Color.fromARGB(255, 55, 51, 51),fontSize: 14),
                ),
              ),
            ),
            TableCell(
              child: Text(
                '',
                style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black,fontSize: 14),
              ),
            ),
            TableCell(
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Text(
                  '$value',
                     style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black,fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
    
  );
}


}
