import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApprovalPage extends StatefulWidget {
  const ApprovalPage({Key? key}) : super(key: key);

  @override
  State<ApprovalPage> createState() => _ApprovalPageState();
}

class _ApprovalPageState extends State<ApprovalPage> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, TextEditingController> noteControllers = {};
  List<dynamic> items = [];
  int page = 1;
  bool isLoading = false;
  bool hasMore = true;
  late SharedPreferences prefs;
  @override
  void initState() {
    super.initState();
    fetchData();

    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
              _scrollController.position.maxScrollExtent &&
          !isLoading &&
          hasMore) {
        page++;
        fetchData();
      }
    });
  }
  Future<String?> getUserId() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  
  return prefs.getString("user_id");
}
Future<void> fetchData({bool refresh = false}) async {
  if (refresh) {
    setState(() {
      page = 1;
      items.clear();
      hasMore = true;
    });
  }

  setState(() => isLoading = true);

  try {
    final response = await http.post(
      Uri.parse(list_approval_npr),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: json.encode({
        "user": "raymond0411",          
        "vci": token, 
        "limit": (page - 1) * 10, 
        "id": 0
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['status'] == "1") {
        setState(() {
          if (data['data'].length < 10) hasMore = false;
          items.addAll(data['data']);
        });
      } else {
        debugPrint("Server: ${data['message']}");
      }
    } else {
      debugPrint("Server error: ${response.statusCode}");
    }
  } catch (e) {
    debugPrint("Error: $e");
  } finally {
    setState(() => isLoading = false);
  }
}

Future<void> sendAction(int id, int status, String note) async {
  try {
    final response = await http.post(
      Uri.parse(approval_npr),
      body: {
        "nodokumen": id.toString(),
        "status": status.toString(), // 1 = approve, 2 = reject
        "note": note,
     //   "user": await getUserId(),
     "user":"raymond0411", 
        "vci": token,
      },
    );

    if (response.statusCode == 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Sukses ${status == 1 ? 'Approve' : 'Reject'} ID: $id",
          ),
        ),
      );
      fetchData(refresh: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Gagal ${status == 1 ? 'Approve' : 'Reject'} ID: $id",
          ),
        ),
      );
    }
  } catch (e) {
    debugPrint("Error: $e");
  }
}

Future<void> confirmAction(int id, int status, String note) async {
  final actionText = status == 1 ? "Approve" : "Reject";

  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text("Konfirmasi $actionText"),
      content: Text("Apakah Anda yakin ingin $actionText item ini?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Batal"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: status == 1 ? Colors.green : Colors.red,
          ),
          onPressed: () => Navigator.pop(context, true),
          child: const Text("Ya"),
        ),
      ],
    ),
  );

  if (result == true) {
    sendAction(id, status, note);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(
      title: Text('Approval NPR', style: TextStyle(color: Color(0xFFf0D27f))),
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
        onRefresh: () async => fetchData(refresh: true),
        child: ListView.builder(
          controller: _scrollController,
          itemCount: items.length + (hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index < items.length) {
              final item = items[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: 
       

Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text(
      item['NoDokumen'] ?? "No Title",
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
    const SizedBox(height: 8),

    Text(
      item['NamaOutlet'] ?? "-",
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
    const SizedBox(height: 8),

    Text("Cabang: ${item['KdCabang']} - Outlet: ${item['KdOutlet']}"),
    Text("Total: Rp ${item['TotalNetto']}"),
    Text("Tanggal: ${item['Tanggal']}"),

    const SizedBox(height: 12),

    // 🔹 Tambahan Status Approval
    if (item['Statusapprove'] != null)
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: (item['Statusapprove'] as Map<String, dynamic>)
            .entries
            .map((entry) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    "- ${entry.value}",
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ))
            .toList(),
      ),

    const SizedBox(height: 12),

    // 🔹 Input Note
    TextField(
      controller: noteControllers.putIfAbsent(
          item['NoDokumen'], () => TextEditingController()),
      decoration: const InputDecoration(
        labelText: "Catatan (Opsional)",
        border: OutlineInputBorder(),
      ),
    ),

    const SizedBox(height: 12),

    Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        ElevatedButton.icon(
          onPressed: () => confirmAction(
            item['NoDokumen'],
            1,
            noteControllers[item['NoDokumen']]?.text ?? "",
          ), // approve
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.check, color: Colors.white),
          label: const Text("Approve",
              style: TextStyle(color: Colors.white)),
        ),
        const SizedBox(width: 8),
        ElevatedButton.icon(
          onPressed: () => confirmAction(
            item['NoDokumen'],
            2,
            noteControllers[item['NoDokumen']]?.text ?? "",
          ), // reject
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.close, color: Colors.white),
          label: const Text("Reject",
              style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  ],
),



                ),
              );
            } else {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
          },
        ),
      ),
    );
  }
}
