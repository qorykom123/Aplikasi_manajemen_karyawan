import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/karyawan.dart';
import '../repositories/karyawan_repository.dart';
import '../utils/session.dart';
import 'karyawan_detail_page.dart';

class KaryawanListPage extends StatefulWidget {
  const KaryawanListPage({super.key});

  @override
  State<KaryawanListPage> createState() => _KaryawanListPageState();
}

class _KaryawanListPageState extends State<KaryawanListPage> {
  final KaryawanRepository _repository = KaryawanRepository();
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _searchController = TextEditingController();

  List<Karyawan> _allKaryawan = [];
  List<Karyawan> _filteredKaryawan = [];

  bool _isLoading = true;

  // Pagination
  int _currentPage = 1;
  final int _itemsPerPage = 5;

  final Map<String, int> _divisiMap = {
    "HRD": 1,
    "Keuangan": 2,
    "IT": 3,
    "Marketing": 4,
  };

  final List<String> _skillList = [
    "Excel",
    "Design",
    "Programming",
    "Public Speaking",
    "Data Entry",
    "Administration",
  ];

  @override
  void initState() {
    super.initState();
    _loadKaryawan();
    _searchController.addListener(_onSearch);
  }

  Future<void> _loadKaryawan() async {
    final data = await _repository.getKaryawan();
    setState(() {
      _allKaryawan = data;
      _filteredKaryawan = data;
      _isLoading = false;
      _currentPage = 1;
    });
  }

  void _onSearch() {
    final keyword = _searchController.text.toLowerCase();
    setState(() {
      _filteredKaryawan = _allKaryawan.where((k) {
        return k.nama.toLowerCase().contains(keyword) ||
            k.nik.toLowerCase().contains(keyword);
      }).toList();
      _currentPage = 1;
    });
  }

  List<Karyawan> get _paginatedData {
    final start = (_currentPage - 1) * _itemsPerPage;
    final end = start + _itemsPerPage;
    if (start >= _filteredKaryawan.length) return [];
    return _filteredKaryawan.sublist(
      start,
      end > _filteredKaryawan.length ? _filteredKaryawan.length : end,
    );
  }

  int get _totalPages =>
      (_filteredKaryawan.length / _itemsPerPage).ceil().clamp(1, 999);

  void _nextPage() {
    if (_currentPage < _totalPages) {
      setState(() => _currentPage++);
    }
  }

  void _prevPage() {
    if (_currentPage > 1) {
      setState(() => _currentPage--);
    }
  }

  void _showForm({Karyawan? karyawan}) {
    final formKey = GlobalKey<FormState>();

    final namaController = TextEditingController(text: karyawan?.nama ?? "");
    final nikController = TextEditingController(text: karyawan?.nik ?? "");

    String? selectedGender = karyawan?.gender;
    int selectedDivisiId = karyawan?.divisiId ?? 1;
    String selectedStatus = karyawan?.statusAktif == 1 ? "Aktif" : "Nonaktif";
    List<String> selectedSkill = karyawan?.skillList ?? [];
    String? fotoPath = karyawan?.fotoProfil;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: Text(karyawan == null ? "Tambah Karyawan" : "Edit Karyawan"),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final picked = await _picker.pickImage(
                        source: ImageSource.gallery,
                      );
                      if (picked != null) {
                        setStateDialog(() {
                          fotoPath = picked.path;
                        });
                      }
                    },
                    child: CircleAvatar(
                      radius: 45,
                      backgroundImage: fotoPath != null
                          ? FileImage(File(fotoPath!))
                          : null,
                      child: fotoPath == null
                          ? const Icon(Icons.camera_alt)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 15),

                  TextFormField(
                    controller: namaController,
                    decoration: const InputDecoration(labelText: "Nama"),
                    validator: (v) =>
                        v == null || v.isEmpty ? "Nama wajib diisi" : null,
                  ),

                  const SizedBox(height: 10),

                  TextFormField(
                    controller: nikController,
                    decoration: const InputDecoration(labelText: "NIK"),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.isEmpty) {
                        return "NIK wajib diisi";
                      }
                      if (v.length < 5) {
                        return "NIK minimal 5 digit";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Gender",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  RadioListTile<String>(
                    value: "Laki-laki",
                    groupValue: selectedGender,
                    title: const Text("Laki-laki"),
                    onChanged: (v) => setStateDialog(() => selectedGender = v),
                  ),
                  RadioListTile<String>(
                    value: "Perempuan",
                    groupValue: selectedGender,
                    title: const Text("Perempuan"),
                    onChanged: (v) => setStateDialog(() => selectedGender = v),
                  ),

                  const SizedBox(height: 10),

                  DropdownButtonFormField<int>(
                    value: selectedDivisiId,
                    decoration: const InputDecoration(labelText: "Divisi"),
                    items: _divisiMap.entries
                        .map(
                          (e) => DropdownMenuItem(
                            value: e.value,
                            child: Text(e.key),
                          ),
                        )
                        .toList(),
                    onChanged: (v) =>
                        setStateDialog(() => selectedDivisiId = v!),
                  ),

                  const SizedBox(height: 15),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Status",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  RadioListTile<String>(
                    value: "Aktif",
                    groupValue: selectedStatus,
                    title: const Text("Aktif"),
                    onChanged: (v) => setStateDialog(() => selectedStatus = v!),
                  ),
                  RadioListTile<String>(
                    value: "Nonaktif",
                    groupValue: selectedStatus,
                    title: const Text("Nonaktif"),
                    onChanged: (v) => setStateDialog(() => selectedStatus = v!),
                  ),

                  const SizedBox(height: 15),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Skill",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ..._skillList.map(
                    (skill) => CheckboxListTile(
                      title: Text(skill),
                      value: selectedSkill.contains(skill),
                      onChanged: (checked) {
                        setStateDialog(() {
                          if (checked == true) {
                            selectedSkill.add(skill);
                          } else {
                            selectedSkill.remove(skill);
                          }
                        });
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Batal"),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: const Text("Simpan"),
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                if (selectedGender == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Gender wajib dipilih")),
                  );
                  return;
                }

                if (selectedSkill.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Skill minimal 1")),
                  );
                  return;
                }

                final data = Karyawan(
                  id: karyawan?.id,
                  nama: namaController.text,
                  nik: nikController.text,
                  gender: selectedGender,
                  divisiId: selectedDivisiId,
                  statusAktif: selectedStatus == "Aktif" ? 1 : 0,
                  hobi: selectedSkill.join(","),
                  fotoProfil: fotoPath,
                );

                if (karyawan == null) {
                  await _repository.tambahKaryawan(data);
                } else {
                  await _repository.updateKaryawan(data);
                }

                Navigator.pop(context);
                _loadKaryawan();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Data Karyawan")),
      floatingActionButton: Session.role == 'admin'
          ? FloatingActionButton(
              onPressed: () => _showForm(),
              child: const Icon(Icons.add),
            )
          : null,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: "Search nama atau NIK...",
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _paginatedData.length,
                    itemBuilder: (context, i) {
                      final k = _paginatedData[i];
                      return ListTile(
                        leading: k.fotoProfil != null
                            ? CircleAvatar(
                                backgroundImage: FileImage(File(k.fotoProfil!)),
                              )
                            : const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(k.nama),
                        subtitle: Text("${k.nik} • ${k.statusText}"),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => KaryawanDetailPage(
                                id: k.id!,
                                onUpdate: () => _showForm(karyawan: k),
                                onDelete: () async {
                                  await _repository.hapusKaryawan(k.id!);
                                  _loadKaryawan();
                                },
                              ),
                            ),
                          );
                          _loadKaryawan();
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: _currentPage > 1 ? _prevPage : null,
                        icon: const Icon(Icons.arrow_back),
                      ),
                      Text("Page $_currentPage / $_totalPages"),
                      IconButton(
                        onPressed: _currentPage < _totalPages
                            ? _nextPage
                            : null,
                        icon: const Icon(Icons.arrow_forward),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
