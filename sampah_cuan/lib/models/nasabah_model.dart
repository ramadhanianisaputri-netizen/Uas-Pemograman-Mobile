class NasabahModel {
  final int? id;
  final String nama;
  final String alamat;
  final String noHp;
  final int saldo;

  NasabahModel({
    this.id,
    required this.nama,
    required this.alamat,
    required this.noHp,
    this.saldo = 0,
  });

  factory NasabahModel.fromMap(Map<String, dynamic> map) {
    return NasabahModel(
      id: map['id'],
      nama: map['nama'],
      alamat: map['alamat'] ?? '',
      noHp: map['no_hp'] ?? '',
      saldo: map['saldo'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'alamat': alamat,
      'no_hp': noHp,
      'saldo': saldo,
    };
  }
}