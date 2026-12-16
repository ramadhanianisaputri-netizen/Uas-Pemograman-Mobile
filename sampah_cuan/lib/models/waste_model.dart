class WasteModel {
  final int? id;
  final String nama;
  final int harga;

  WasteModel({
    this.id,
    required this.nama,
    required this.harga,
  });

  factory WasteModel.fromMap(Map<String, dynamic> map) {
    return WasteModel(
      id: map['id'],
      nama: map['nama'],
      harga: map['harga'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'harga': harga,
    };
  }
}