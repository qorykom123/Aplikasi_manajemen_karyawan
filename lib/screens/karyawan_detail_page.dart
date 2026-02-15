import 'dart:io';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../utils/session.dart';

class KaryawanDetailPage extends StatefulWidget {
  final int id;
  final VoidCallback onDelete;
  final VoidCallback onUpdate;

  const KaryawanDetailPage({
    super.key,
    required this.id,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  State<KaryawanDetailPage> createState() => _KaryawanDetailPageState();
}

class _KaryawanDetailPageState extends State<KaryawanDetailPage> {
  Map<String, dynamic>? data;
  bool isLoading = true;

  final Color primaryColor = const Color(0xFF9F8FEF);
  final Color backgroundColor = const Color(0xFFF3F0FF);

  @override
  void initState() {
    super.initState();
    loadDetail();
  }

  Future<void> loadDetail() async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.rawQuery(
      '''
      SELECT k.*, IFNULL(d.nama_divisi, 'Tanpa Divisi') AS nama_divisi
      FROM karyawan k
      LEFT JOIN divisi d ON k.divisi_id = d.id
      WHERE k.id = ?
      ''',
      [widget.id],
    );

    if (!mounted) return;

    setState(() {
      data = result.isNotEmpty ? result.first : null;
      isLoading = false;
    });
  }

  Widget buildDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(
              "$label :",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(value.isEmpty ? "-" : value)),
        ],
      ),
    );
  }

  Future<void> confirmDelete() async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Konfirmasi"),
        content: const Text("Yakin ingin menghapus karyawan ini?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // tutup dialog
              widget.onDelete();
              Navigator.pop(context); // tutup halaman detail
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void handleEdit() {
    Navigator.pop(context); // tutup halaman detail dulu

    Future.delayed(const Duration(milliseconds: 200), () {
      widget.onUpdate(); // baru buka form edit
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text("Detail Karyawan"),
        backgroundColor: primaryColor,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : data == null
          ? const Center(child: Text("Data tidak ditemukan"))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage:
                        (data!['foto_profil'] != null &&
                            File(data!['foto_profil']).existsSync())
                        ? FileImage(File(data!['foto_profil']))
                        : null,
                    child: data!['foto_profil'] == null
                        ? const Icon(Icons.person, size: 60)
                        : null,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    data!['nama'] ?? "-",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(height: 30),
                  buildDetail("NIK", data!['nik'] ?? "-"),
                  buildDetail("Gender", data!['gender'] ?? "-"),
                  buildDetail("Divisi", data!['nama_divisi'] ?? "-"),
                  buildDetail(
                    "Status",
                    data!['status_aktif'] == 1 ? "Aktif" : "Nonaktif",
                  ),
                  const Spacer(),

                  /// Tombol hanya muncul kalau admin
                  Visibility(
                    visible: Session.role == 'admin',
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: handleEdit,
                            child: const Text("Edit"),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            onPressed: confirmDelete,
                            child: const Text("Hapus"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
