import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class DivisiListPage extends StatefulWidget {
  const DivisiListPage({super.key});

  @override
  State<DivisiListPage> createState() => _DivisiListPageState();
}

class _DivisiListPageState extends State<DivisiListPage> {
  List<Map<String, dynamic>> divisi = [];

  // === WARNA SOFT LAVENDER ===
  final Color primaryColor = const Color(0xFF9F8FEF);
  final Color backgroundColor = const Color(0xFFF3F0FF);

  @override
  void initState() {
    super.initState();
    loadDivisi();
  }

  Future<void> loadDivisi() async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.query('divisi');

    setState(() {
      divisi = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("Daftar Divisi"),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: divisi.isEmpty
          ? const Center(
              child: Text(
                "Belum ada data divisi",
                style: TextStyle(fontSize: 16),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView.builder(
                itemCount: divisi.length,
                itemBuilder: (context, index) {
                  final item = divisi[index];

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
                        vertical: 12,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: primaryColor.withOpacity(0.2),
                        child: Icon(Icons.apartment, color: primaryColor),
                      ),
                      title: Text(
                        item['nama_divisi'],
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
