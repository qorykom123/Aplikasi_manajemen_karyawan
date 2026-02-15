import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class KaryawanFilterPage extends StatefulWidget {
  final String title;
  final String? whereClause;

  const KaryawanFilterPage({super.key, required this.title, this.whereClause});

  @override
  State<KaryawanFilterPage> createState() => _KaryawanFilterPageState();
}

class _KaryawanFilterPageState extends State<KaryawanFilterPage> {
  List<Map<String, dynamic>> data = [];

  // === WARNA SOFT LAVENDER ===
  final Color primaryColor = const Color(0xFF9F8FEF);
  final Color backgroundColor = const Color(0xFFF3F0FF);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final db = await DatabaseHelper.instance.database;

    final result = await db.query('karyawan', where: widget.whereClause);

    setState(() {
      data = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: data.isEmpty
          ? const Center(
              child: Text("Tidak ada data", style: TextStyle(fontSize: 16)),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView.builder(
                itemCount: data.length,
                itemBuilder: (context, index) {
                  final item = data[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: primaryColor.withOpacity(0.2),
                        child: Icon(Icons.person, color: primaryColor),
                      ),
                      title: Text(
                        item['nama'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text("NIK: ${item['nik']}"),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
