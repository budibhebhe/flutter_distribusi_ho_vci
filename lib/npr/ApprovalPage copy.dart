import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:vci_001_flutter/Constants.dart';

class ApprovalPage extends StatefulWidget {
  const ApprovalPage({Key? key}) : super(key: key);

  @override
  State<ApprovalPage> createState() => _ApprovalPageState();
}

class _ApprovalPageState extends State<ApprovalPage> {
  final ScrollController _scrollController = ScrollController();
  List<dynamic> items = [];
  int page = 1;
  bool isLoading = false;
  bool hasMore = true;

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
        "user": "boy",          // TODO: isi dari login user
        "vci": "it_vci_bdi_001", // sesuai validasi API
        "limit": (page - 1) * 10, // offset (karena PHP pakai LIMIT offset,10)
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


  Future<void> sendAction(int id, int status) async {
    try {
      final response = await http.post(
        Uri.parse(approval_npr),
        body: {
          "id": id.toString(),
          "status": status.toString(), // 1 = approve, 2 = reject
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

  Future<void> confirmAction(int id, int status) async {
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
      sendAction(id, status);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Approval List"),
        centerTitle: true,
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
                  child: Column(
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
Text("Tanggal: ${item['Tanggal']}"),const SizedBox(height: 12),




                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () =>
                                confirmAction(item['NoDokumen'], 1), // approve
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.check,color: Color.fromARGB(255, 248, 247, 247)),
                            label: const Text("Approve",style: TextStyle(color: Color.fromARGB(255, 248, 247, 245))),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: () =>
                                confirmAction(item['NoDokumen'], 2), // reject
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                             
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.close,color: Color.fromARGB(255, 248, 247, 247)),
                            label: const Text("Reject",style: TextStyle(color: Color.fromARGB(255, 248, 247, 245))),
                          ),
                        ],
                      )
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
