class TransaksiModel {
  final int? id;
  final int nasabahId;
  final String namaNasabah;
  final String jenisSampah;
  final double berat;
  final int harga;
  final int total;
  final String tanggal;

  TransaksiModel({
    this.id,
    required this.nasabahId,
    required this.namaNasabah,
    required this.jenisSampah,
    required this.berat,
    required this.harga,
    required this.total,
    required this.tanggal,
  });

  factory TransaksiModel.fromMap(Map<String, dynamic> map) {
    return TransaksiModel(
      id: map['id'],
      nasabahId: map['nasabah_id'],
      namaNasabah: map['nama_nasabah'],
      jenisSampah: map['jenis_sampah'],
      berat: (map['berat'] as num).toDouble(),
      harga: map['harga'],
      total: map['total'],
      tanggal: map['tanggal'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nasabah_id': nasabahId,
      'nama_nasabah': namaNasabah,
      'jenis_sampah': jenisSampah,
      'berat': berat,
      'harga': harga,
      'total': total,
      'tanggal': tanggal,
    };
  }
}