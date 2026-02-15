import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import 'karyawan_list_page.dart';
import 'login_page.dart';
import 'karyawan_filter_page.dart';
import 'divisi_list_page.dart';
import '../utils/session.dart';

class DashboardPage extends StatefulWidget {
  final String? username;

  const DashboardPage({super.key, this.username});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int totalKaryawan = 0;
  int totalDivisi = 0;
  int totalAktif = 0;
  int totalNonAktif = 0;

  List<Map<String, dynamic>> karyawanTerbaru = [];
  List<Map<String, dynamic>> karyawanPerDivisi = [];

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    final db = await DatabaseHelper.instance.database;

    final totalResult = await db.rawQuery(
      "SELECT COUNT(*) as total FROM karyawan",
    );
    totalKaryawan = totalResult.first['total'] as int;

    final divisiResult = await db.rawQuery(
      "SELECT COUNT(*) as total FROM divisi",
    );
    totalDivisi = divisiResult.first['total'] as int;

    final aktifResult = await db.rawQuery(
      "SELECT COUNT(*) as total FROM karyawan WHERE status_aktif = 1",
    );
    totalAktif = aktifResult.first['total'] as int;

    final nonAktifResult = await db.rawQuery(
      "SELECT COUNT(*) as total FROM karyawan WHERE status_aktif = 0",
    );
    totalNonAktif = nonAktifResult.first['total'] as int;

    karyawanPerDivisi = await db.rawQuery("""
      SELECT 
        divisi.id as divisi_id,
        IFNULL(divisi.nama_divisi, 'Tanpa Divisi') as nama_divisi,
        COUNT(karyawan.id) as total
      FROM karyawan
      LEFT JOIN divisi ON karyawan.divisi_id = divisi.id
      GROUP BY divisi.id
    """);

    setState(() {});
  }

  void logout() {
    Session.clear();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  Widget buildInfoCard(
    String title,
    String value,
    IconData icon,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFFD1C4E9), Color(0xFFB39DDB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(color: Colors.white70),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName = widget.username ?? "Admin";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        centerTitle: true,
        backgroundColor: const Color(0xFFB39DDB),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(onPressed: logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEDE7F6),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Halo, $displayName 👋",
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF5E35B1),
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Selamat datang kembali",
                      style: TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                "Ringkasan Data",
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5E35B1),
                ),
              ),

              const SizedBox(height: 15),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  buildInfoCard(
                    "Total Karyawan",
                    totalKaryawan.toString(),
                    Icons.people,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const KaryawanFilterPage(title: "Semua Karyawan"),
                        ),
                      );
                    },
                  ),
                  buildInfoCard(
                    "Total Divisi",
                    totalDivisi.toString(),
                    Icons.apartment,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DivisiListPage(),
                        ),
                      );
                    },
                  ),
                  buildInfoCard(
                    "Karyawan Aktif",
                    totalAktif.toString(),
                    Icons.check_circle,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KaryawanFilterPage(
                            title: "Karyawan Aktif",
                            whereClause: "status_aktif = 1",
                          ),
                        ),
                      );
                    },
                  ),
                  buildInfoCard(
                    "Non Aktif",
                    totalNonAktif.toString(),
                    Icons.cancel,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KaryawanFilterPage(
                            title: "Karyawan Non Aktif",
                            whereClause: "status_aktif = 0",
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 30),

              const Text(
                "Karyawan Per Divisi",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF5E35B1),
                ),
              ),

              const SizedBox(height: 10),

              if (karyawanPerDivisi.isEmpty)
                const Text("Belum ada data divisi")
              else
                ...karyawanPerDivisi.map(
                  (divisi) => Card(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.apartment,
                        color: Color(0xFF9575CD),
                      ),
                      title: Text(divisi['nama_divisi']),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1C4E9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${divisi['total']} orang",
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => KaryawanFilterPage(
                              title: "Divisi ${divisi['nama_divisi']}",
                              whereClause: "divisi_id = ${divisi['divisi_id']}",
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const KaryawanListPage(),
                      ),
                    ).then((_) => loadDashboardData());
                  },
                  child: const Text("Lihat Data Karyawan"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
