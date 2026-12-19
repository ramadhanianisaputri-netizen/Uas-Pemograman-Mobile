import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  List<Map<String, dynamic>> daftarTransaksi = [];
  List<Map<String, dynamic>> daftarNasabah = [];
  List<Map<String, dynamic>> daftarSampah = [];

  bool loading = true;
  String pencarian = '';
  DateTime? tanggalFilter;

  @override
  void initState() {
    super.initState();
    muatSemuaData();
  }

  Future<void> muatSemuaData() async {
    try {
      final transaksi = await DBHelper.getTransaksi();
      final nasabah = await DBHelper.getNasabah();
      final sampah = await DBHelper.getJenisSampah();

      if (!mounted) return;

      setState(() {
        daftarTransaksi = transaksi;
        daftarNasabah = nasabah;
        daftarSampah = sampah;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
      tampilPesan('Gagal memuat data: $e');
    }
  }

  void tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  String formatRupiah(num angka) {
    final nilai = angka.round().toString();
    final hasil = StringBuffer();

    for (int i = 0; i < nilai.length; i++) {
      if (i > 0 && (nilai.length - i) % 3 == 0) {
        hasil.write('.');
      }
      hasil.write(nilai[i]);
    }

    return 'Rp${hasil.toString()}';
  }

  String formatBerat(num berat) {
    if (berat % 1 == 0) {
      return berat.toInt().toString();
    }
    return berat.toString();
  }

  String tanggalSekarang(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = tanggal.month.toString().padLeft(2, '0');
    return '$hari-$bulan-${tanggal.year}';
  }

  Future<void> pilihTanggalFilter() async {
    final pilih = await showDatePicker(
      context: context,
      initialDate: tanggalFilter ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (pilih != null && mounted) {
      setState(() {
        tanggalFilter = pilih;
      });
    }
  }

  Future<void> formTransaksi({Map<String, dynamic>? data}) async {
    if (daftarNasabah.isEmpty) {
      tampilPesan('Tambahkan data nasabah terlebih dahulu.');
      return;
    }

    if (daftarSampah.isEmpty) {
      tampilPesan('Tambahkan jenis sampah terlebih dahulu.');
      return;
    }

    final formKey = GlobalKey<FormState>();

    final beratC = TextEditingController(
      text: data == null ? '' : formatBerat(data['berat'] as num),
    );

    final edit = data != null;
    int? nasabahId = data?['nasabah_id'] as int?;
    int? sampahId;

    if (edit) {
      for (final item in daftarSampah) {
        if (item['nama'] == data['jenis_sampah']) {
          sampahId = item['id'] as int;
          break;
        }
      }
    }

    if (nasabahId != null &&
        !daftarNasabah.any((n) => n['id'] == nasabahId)) {
      nasabahId = null;
    }

    if (sampahId != null &&
        !daftarSampah.any((s) => s['id'] == sampahId)) {
      sampahId = null;
    }

    DateTime tanggal = DateTime.now();

    if (edit) {
      try {
        final bagian = data['tanggal'].toString().split('-');

        if (bagian.length == 3) {
          tanggal = DateTime(
            int.parse(bagian[2]),
            int.parse(bagian[1]),
            int.parse(bagian[0]),
          );
        }
      } catch (_) {
        tanggal = DateTime.now();
      }
    }

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (contextDialog, setDialogState) {
              final sampahTerpilih =
                  daftarSampah.where((s) => s['id'] == sampahId).toList();

              final harga = sampahTerpilih.isEmpty
                  ? 0
                  : (sampahTerpilih.first['harga'] as num).toInt();

              final berat =
                  double.tryParse(beratC.text.replaceAll(',', '.')) ?? 0;

              final total = (berat * harga).round();

              return AlertDialog(
                title: Text(edit ? 'Edit Transaksi' : 'Tambah Transaksi'),
                content: SizedBox(
                  width: double.maxFinite,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DropdownButtonFormField<int>(
                            initialValue: nasabahId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Pilih Nasabah',
                              prefixIcon: Icon(Icons.person),
                              border: OutlineInputBorder(),
                            ),
                            items: daftarNasabah.map((item) {
                              return DropdownMenuItem<int>(
                                value: item['id'] as int,
                                child: Text(
                                  item['nama'].toString(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                nasabahId = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Pilih nasabah terlebih dahulu';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 15),

                          DropdownButtonFormField<int>(
                            initialValue: sampahId,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Jenis Sampah',
                              prefixIcon: Icon(Icons.recycling),
                              border: OutlineInputBorder(),
                            ),
                            items: daftarSampah.map((item) {
                              return DropdownMenuItem<int>(
                                value: item['id'] as int,
                                child: Text(
                                  item['nama'].toString(),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                sampahId = value;
                              });
                            },
                            validator: (value) {
                              if (value == null) {
                                return 'Pilih jenis sampah';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 15),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE3F3E8),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Harga per kg: ${formatRupiah(harga)}',
                              style: const TextStyle(
                                color: Color(0xFF16834A),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),

                          TextFormField(
                            controller: beratC,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Berat Sampah (Kg)',
                              prefixIcon: Icon(Icons.scale),
                              hintText: 'Contoh: 2.5',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              setDialogState(() {});
                            },
                            validator: (value) {
                              final angka = double.tryParse(
                                (value ?? '').replaceAll(',', '.'),
                              );

                              if (angka == null || angka <= 0) {
                                return 'Masukkan berat yang valid';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 15),

                          InkWell(
                            onTap: () async {
                              final pilih = await showDatePicker(
                                context: contextDialog,
                                initialDate: tanggal,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                              );

                              if (pilih != null) {
                                setDialogState(() {
                                  tanggal = pilih;
                                });
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Tanggal Setoran',
                                prefixIcon: Icon(Icons.calendar_month),
                                border: OutlineInputBorder(),
                              ),
                              child: Text(tanggalSekarang(tanggal)),
                            ),
                          ),

                          const SizedBox(height: 15),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF16834A),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Total Pendapatan',
                                  style: TextStyle(color: Colors.white),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  formatRupiah(total),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: const Text('Batal'),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16834A),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      if (!formKey.currentState!.validate()) return;

                      try {
                        final nasabahTerpilih = daftarNasabah.firstWhere(
                          (n) => n['id'] == nasabahId,
                        );

                        final sampah = daftarSampah.firstWhere(
                          (s) => s['id'] == sampahId,
                        );

                        final beratFinal = double.parse(
                          beratC.text.replaceAll(',', '.'),
                        );

                        final tanggalFinal = tanggalSekarang(tanggal);

                        if (edit) {
                          await DBHelper.editTransaksi(
                            id: data['id'] as int,
                            nasabahId: nasabahId!,
                            namaNasabah:
                                nasabahTerpilih['nama'].toString(),
                            jenisSampah: sampah['nama'].toString(),
                            berat: beratFinal,
                            harga: (sampah['harga'] as num).toInt(),
                            tanggal: tanggalFinal,
                          );
                        } else {
                          await DBHelper.tambahTransaksi(
                            nasabahId: nasabahId!,
                            namaNasabah:
                                nasabahTerpilih['nama'].toString(),
                            jenisSampah: sampah['nama'].toString(),
                            berat: beratFinal,
                            harga: (sampah['harga'] as num).toInt(),
                            tanggal: tanggalFinal,
                          );
                        }

                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);

                        if (!mounted) return;
                        await muatSemuaData();

                        if (!mounted) return;
                        tampilPesan(
                          edit
                              ? 'Transaksi berhasil diperbarui'
                              : 'Transaksi berhasil ditambahkan',
                        );
                      } catch (e) {
                        if (!mounted) return;
                        tampilPesan('Gagal menyimpan transaksi: $e');
                      }
                    },
                    child: const Text('Simpan'),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      beratC.dispose();
    }
  }

  Future<void> hapusTransaksi(int id, String nama) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Transaksi?'),
          content: Text('Yakin ingin menghapus transaksi $nama?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (yakin != true) return;

    try {
      await DBHelper.hapusTransaksi(id);

      if (!mounted) return;
      await muatSemuaData();

      if (!mounted) return;
      tampilPesan('Transaksi berhasil dihapus');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menghapus transaksi: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasil = daftarTransaksi.where((item) {
      final nama =
          (item['nama_nasabah'] ?? '').toString().toLowerCase();
      final jenis =
          (item['jenis_sampah'] ?? '').toString().toLowerCase();
      final q = pencarian.toLowerCase();

      final cocokPencarian = nama.contains(q) || jenis.contains(q);

      final cocokTanggal = tanggalFilter == null ||
          item['tanggal'].toString() == tanggalSekarang(tanggalFilter!);

      return cocokPencarian && cocokTanggal;
    }).toList();

    final totalBerat = hasil.fold<double>(
      0,
      (jumlah, item) =>
          jumlah + (item['berat'] as num).toDouble(),
    );

    final totalPendapatan = hasil.fold<int>(
      0,
      (jumlah, item) =>
          jumlah + (item['total'] as num).toInt(),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau jenis sampah...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        pencarian = value;
                      });
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: pilihTanggalFilter,
                          icon: const Icon(Icons.calendar_month),
                          label: Text(
                            tanggalFilter == null
                                ? 'Pilih Tanggal'
                                : tanggalSekarang(tanggalFilter!),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            tanggalFilter = null;
                            pencarian = '';
                          });
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Reset'),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _kartuRingkasan(
                          'Total Berat',
                          '${formatBerat(totalBerat)} Kg',
                          Icons.scale,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _kartuRingkasan(
                          'Total Pendapatan',
                          formatRupiah(totalPendapatan),
                          Icons.payments,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Riwayat Transaksi',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${hasil.length} Transaksi',
                        style: const TextStyle(
                          color: Color(0xFF16834A),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                Expanded(
                  child: hasil.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.receipt_long,
                                size: 60,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 10),
                              Text('Belum ada transaksi'),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: muatSemuaData,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              12, 4, 12, 90,
                            ),
                            itemCount: hasil.length,
                            itemBuilder: (context, index) {
                              final item = hasil[index];
                              final id = item['id'] as int;
                              final nama =
                                  item['nama_nasabah'].toString();
                              final jenis =
                                  item['jenis_sampah'].toString();
                              final berat = item['berat'] as num;
                              final harga = item['total'] as num;

                              return Card(
                                color: Colors.white,
                                margin: const EdgeInsets.only(bottom: 10),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: Color(0xFFDDF3E4),
                                      child: Icon(
                                        Icons.recycling,
                                        color: Color(0xFF16834A),
                                      ),
                                    ),
                                    title: Text(
                                      nama,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Jenis: $jenis'),
                                          Text(
                                            'Berat: ${formatBerat(berat)} Kg',
                                          ),
                                          Text(
                                            'Tanggal: ${item['tanggal']}',
                                          ),
                                          const SizedBox(height: 5),
                                          Text(
                                            formatRupiah(harga),
                                            style: const TextStyle(
                                              color: Color(0xFF16834A),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    isThreeLine: true,
                                    trailing: PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          formTransaksi(data: item);
                                        } else if (value == 'hapus') {
                                          hapusTransaksi(id, nama);
                                        }
                                      },
                                      itemBuilder: (context) => const [
                                        PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit, size: 18),
                                              SizedBox(width: 8),
                                              Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        PopupMenuItem(
                                          value: 'hapus',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                                size: 18,
                                              ),
                                              SizedBox(width: 8),
                                              Text('Hapus'),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF16834A),
        foregroundColor: Colors.white,
        onPressed: () => formTransaksi(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Setoran'),
      ),
    );
  }

  Widget _kartuRingkasan(
    String judul,
    String nilai,
    IconData ikon,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: const Color(0xFF16834A), size: 25),
          const SizedBox(height: 8),
          Text(
            judul,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 5),
          Text(
            nilai,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: Color(0xFF16834A),
            ),
          ),
        ],
      ),
    );
  }
}