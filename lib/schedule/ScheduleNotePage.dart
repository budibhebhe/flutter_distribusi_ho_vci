import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScheduleNotePage extends StatefulWidget {
  const ScheduleNotePage({super.key});

  @override
  State<ScheduleNotePage> createState() => _ScheduleNotePageState();
}

class _ScheduleNotePageState extends State<ScheduleNotePage> {
  // ================= STATE =================
  bool loading = true;
  bool saving = false;

  int activeTab = 0; // 0 = Hari Ini, 1 = Standby

  String? userId;
  Map<String, dynamic>? data;

  bool loadingStandby = false;
  List<dynamic> standbyList = [];

  

  final TextEditingController noteCtrl = TextEditingController();

  final String baseUrl =
      'http://ss_sales_mobile.vci.co.id/abg_vci/api/Schedule';

  // ================= INIT =================
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    userId = await getUserId();

    if (userId == null) {
      setState(() => loading = false);
      _snack('User belum login');
      return;
    }

    await cekData();
  }

  // ================= GET USER ID =================
  Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_id');
  }

  // ================= CEK DATA =================
  Future<void> cekData() async {
    setState(() => loading = true);

    final res = await http.post(
      Uri.parse('$baseUrl/cek_data'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user': userId}),
    );

    if (res.statusCode != 200) {
      setState(() => loading = false);
      _snack('Gagal terhubung ke server');
      return;
    }

    final json = jsonDecode(res.body);

    if (json['status'] == true) {
      data = json['data'];
      noteCtrl.text = data?['shift_note'] ?? '';
    }

    setState(() => loading = false);
  }

  // ================= SIMPAN NOTE =================
  Future<void> simpanNote() async {
    if (noteCtrl.text.trim().isEmpty) {
      _snack('Catatan tidak boleh kosong');
      return;
    }

    if (data == null) return;

    setState(() => saving = true);

    final tgl = data!['tanggal'];
    final tanggal =
        tgl.contains('/') ? tgl.split('/').reversed.join('-') : tgl;

    final res = await http.post(
      Uri.parse('$baseUrl/input_note'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'user': userId,
        'tanggal': tanggal,
        'note': noteCtrl.text,
      }),
    );

    final json = jsonDecode(res.body);

    setState(() => saving = false);
    _snack(json['message']);
    cekData();
  }

  // ================= STANDBY (TAMPILAN SAJA) =================
Future<void> loadStandby() async {
  setState(() => loadingStandby = true);

   final res = await http.post(
    Uri.parse('$baseUrl/stnby'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'user': userId}),
  );

  if (res.statusCode != 200) {
    setState(() => loadingStandby = false);
    _snack('Gagal ambil data standby');
    return;
  }

  final json = jsonDecode(res.body);

  if (json['status'] == true && json['data'] != null) {
    standbyList = List<Map<String, dynamic>>.from(json['data']);
  } else {
    standbyList = [];
  }

  setState(() => loadingStandby = false);
}

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Schedule',
          style: TextStyle(color: Color(0xFFF0D27F)),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF333333), Color(0xFF4A90E2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFF0D27F)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  _topNavigation(),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: () async {
                        if (activeTab == 0) {
                          await cekData();
                        } else {
                          await loadStandby();
                        }
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(16),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        child: activeTab == 0
                            ? (data == null ? _noSchedule() : _form())
                            : _standbyList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // ================= NAVIGASI ATAS =================
  Widget _topNavigation() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6),
        ],
      ),
      child: Row(
        children: [
          _navButton('Hari Ini', 0),
          _navButton('Standby Bulan Ini', 1),
        ],
      ),
    );
  }

  Widget _navButton(String text, int index) {
    final bool active = activeTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => activeTab = index);
          if (index == 1) loadStandby();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: active ? const Color(0xFF4A90E2) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : Colors.black87,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ================= TAB 1 =================
  Widget _noSchedule() {
    return Center(
      child: Text(
        'Hari ini anda tidak memiliki jadwal',
        style: GoogleFonts.poppins(fontSize: 16),
      ),
    );
  }

  Widget _form() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _infoCard(),
        const SizedBox(height: 20),
        Text(
          'Catatan Pekerjaan',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: noteCtrl,
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Tulis hasil pekerjaan hari ini...',
            filled: true,
            fillColor: const Color(0xFFF1F3F6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton(
            onPressed: saving ? null : simpanNote,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A90E2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('SIMPAN CATATAN', style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 239, 241, 239) ,
            )),
          ),
        ),
      ],
    );
  }

  Widget _infoCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _row('Nama', data!['username']),
            _row('Tanggal', data!['tanggal']),
            _row('Shift', data!['shift_name']),
              _row('Shift Aktif', data!['shift_active']),
               _row('Catatan Pekerjaan', data!['shift_note']),

          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
          ),
          const Text(': '),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  // ================= TAB 2 =================
 Widget _standbyList() {
  if (loadingStandby) {
    return const Center(child: CircularProgressIndicator());
  }

  if (standbyList.isEmpty) {
    return Center(
      child: Text(
        'Tidak ada data standby bulan ini',
        style: GoogleFonts.poppins(fontSize: 14),
      ),
    );
  }

 return Column(
  children: standbyList.map((item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _standbyRow('Nama', item['username']),
            _standbyRow('Tanggal', item['tanggal']),
            _standbyRow(
              'Shift',
              item['shift_name'],
              isShift: true, // ⬅️ INI PENTING
            ),
            _standbyRow('Jam', item['shift_active']),
          ],
        ),
      ),
    );
  }).toList(),
);
}
Widget _standbyRow(
  String label,
  String? value, {
  bool isShift = false,
}) {
  Color textColor = Colors.black87;

  if (isShift) {
    if (value == null || value.isEmpty) {
      textColor = Colors.black87; // kosong → putih/default
    } else if (value.toUpperCase() == 'OFF') {
      textColor = Colors.red; // OFF → merah
    } else {
      textColor = Colors.green; // selain OFF → hijau
    }
  }

  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        const Text(': '),
        Expanded(
          child: Text(
            value ?? '-',
            style: GoogleFonts.poppins(
              color: textColor,
              fontWeight: isShift ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    ),
  );
}


  // ================= UTIL =================
  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    noteCtrl.dispose();
    super.dispose();
  }
}
