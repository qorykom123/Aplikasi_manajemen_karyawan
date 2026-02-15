class Divisi {
  final int? id;
  final String namaDivisi;

  Divisi({this.id, required this.namaDivisi});

  // Convert object → Map (untuk insert/update)
  Map<String, dynamic> toMap() {
    return {'id': id, 'nama_divisi': namaDivisi};
  }

  // Convert Map → object (dari database)
  factory Divisi.fromMap(Map<String, dynamic> map) {
    return Divisi(id: map['id'], namaDivisi: map['nama_divisi']);
  }
}
