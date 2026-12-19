import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class WastePage extends StatefulWidget {
  const WastePage({super.key});

  @override
  State<WastePage> createState() => _WastePageState();
}

class _WastePageState extends State<WastePage> {
  List<Map<String, dynamic>> daftarSampah = [];
  bool loading = true;
  String pencarian = '';

  @override
  void initState() {
    super.initState();
    muatData();
  }

  // MENAMPILKAN DATA JENIS SAMPAH
  Future<void> muatData() async {
    try {
      final data = await DBHelper.getJenisSampah();

      if (!mounted) return;

      setState(() {
        daftarSampah = data;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => loading = false);
      tampilPesan('Gagal memuat data: $e');
    }
  }

  // PESAN NOTIFIKASI
  void tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  // FORMAT RUPIAH
  String formatRupiah(int harga) {
    final angka = harga.toString();
    final hasil = StringBuffer();

    for (int i = 0; i < angka.length; i++) {
      if (i > 0 && (angka.length - i) % 3 == 0) {
        hasil.write('.');
      }
      hasil.write(angka[i]);
    }

    return 'Rp${hasil.toString()}';
  }

  // FORM TAMBAH DAN EDIT
  Future<void> formSampah({
    Map<String, dynamic>? data,
  }) async {
    final formKey = GlobalKey<FormState>();

    final namaC = TextEditingController(
      text: data?['nama']?.toString() ?? '',
    );

    final hargaC = TextEditingController(
      text: data?['harga']?.toString() ?? '',
    );

    final sedangEdit = data != null;

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            sedangEdit
                ? 'Edit Jenis Sampah'
                : 'Tambah Jenis Sampah',
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: namaC,
                    decoration: const InputDecoration(
                      labelText: 'Nama Sampah',
                      prefixIcon: Icon(Icons.recycling),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null ||
                          value.trim().isEmpty) {
                        return 'Nama sampah wajib diisi';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: hargaC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Harga per Kilogram',
                      prefixText: 'Rp ',
                      prefixIcon: Icon(Icons.payments),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final harga = int.tryParse(
                        value?.trim() ?? '',
                      );

                      if (harga == null || harga <= 0) {
                        return 'Masukkan harga yang valid';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF16834A),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                if (!formKey.currentState!.validate()) {
                  return;
                }

                try {
                  final nama = namaC.text.trim();
                  final harga = int.parse(hargaC.text.trim());

                  if (sedangEdit) {
                    await DBHelper.editSampah(
                      data['id'] as int,
                      nama,
                      harga,
                    );
                  } else {
                    await DBHelper.tambahSampah(
                      nama,
                      harga,
                    );
                  }

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  if (!mounted) return;

                  await muatData();

                  if (!mounted) return;

                  tampilPesan(
                    sedangEdit
                        ? 'Jenis sampah berhasil diperbarui'
                        : 'Jenis sampah berhasil ditambahkan',
                  );
                } catch (e) {
                  if (!mounted) return;
                  tampilPesan('Gagal menyimpan data: $e');
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    namaC.dispose();
    hargaC.dispose();
  }

  // HAPUS JENIS SAMPAH
  Future<void> hapusSampah(
    int id,
    String nama,
  ) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Jenis Sampah?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus $nama?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (yakin != true) return;

    try {
      await DBHelper.hapusSampah(id);

      if (!mounted) return;

      await muatData();

      if (!mounted) return;

      tampilPesan('Jenis sampah berhasil dihapus');
    } catch (e) {
      if (!mounted) return;
      tampilPesan('Gagal menghapus data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasil = daftarSampah.where((item) {
      final nama = (item['nama'] ?? '')
          .toString()
          .toLowerCase();

      return nama.contains(pencarian.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F4),

      body: Column(
        children: [
          // PENCARIAN
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari jenis sampah...',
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

          // JUDUL DAN JUMLAH DATA
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Jenis Sampah',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${hasil.length} Jenis',
                  style: const TextStyle(
                    color: Color(0xFF16834A),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // DAFTAR DATA
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : hasil.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.recycling,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 10),
                            Text('Belum ada jenis sampah'),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: muatData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: hasil.length,
                          itemBuilder: (context, index) {
                            final item = hasil[index];

                            final nama =
                                item['nama'].toString();

                            final harga =
                                (item['harga'] as num).toInt();

                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.only(
                                bottom: 10,
                              ),
                              child: ListTile(
                                contentPadding:
                                    const EdgeInsets.all(12),

                                leading: const CircleAvatar(
                                  backgroundColor:
                                      Color(0xFFDDF3E4),
                                  child: Icon(
                                    Icons.recycling,
                                    color: Color(0xFF16834A),
                                  ),
                                ),

                                title: Text(
                                  nama,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),

                                subtitle: Padding(
                                  padding:
                                      const EdgeInsets.only(top: 5),
                                  child: Text(
                                    '${formatRupiah(harga)} / kg',
                                    style: const TextStyle(
                                      color: Color(0xFF16834A),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),

                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      formSampah(data: item);
                                    } else if (value == 'hapus') {
                                      hapusSampah(
                                        item['id'] as int,
                                        nama,
                                      );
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
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),

      // TOMBOL TAMBAH
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF16834A),
        foregroundColor: Colors.white,
        onPressed: () => formSampah(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Sampah'),
      ),
    );
  }
}