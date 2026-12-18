import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key});

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  List<Map<String, dynamic>> nasabah = [];
  bool loading = true;
  String pencarian = '';

  @override
  void initState() {
    super.initState();
    muatData();
  }

  // MENAMPILKAN DATA NASABAH
  Future<void> muatData() async {
    try {
      final data = await DBHelper.getNasabah();

      if (!mounted) return;

      setState(() {
        nasabah = data;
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

  // FORM TAMBAH DAN EDIT NASABAH
  void formNasabah({Map<String, dynamic>? data}) {
    final nama = TextEditingController(
      text: data?['nama']?.toString() ?? '',
    );

    final alamat = TextEditingController(
      text: data?['alamat']?.toString() ?? '',
    );

    final hp = TextEditingController(
      text: data?['no_hp']?.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();
    final edit = data != null;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(edit ? 'Edit Nasabah' : 'Tambah Nasabah'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nama,
                    decoration: const InputDecoration(
                      labelText: 'Nama Lengkap',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty
                            ? 'Nama wajib diisi'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: alamat,
                    decoration: const InputDecoration(
                      labelText: 'Alamat',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty
                            ? 'Alamat wajib diisi'
                            : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: hp,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor HP',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty
                            ? 'Nomor HP wajib diisi'
                            : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                nama.dispose();
                alamat.dispose();
                hp.dispose();
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                try {
                  if (edit) {
                    await DBHelper.editNasabah(
                      data['id'] as int,
                      nama.text.trim(),
                      alamat.text.trim(),
                      hp.text.trim(),
                    );
                  } else {
                    await DBHelper.tambahNasabah(
                      nama.text.trim(),
                      alamat.text.trim(),
                      hp.text.trim(),
                    );
                  }

if (!dialogContext.mounted) return;

Navigator.pop(dialogContext);

nama.dispose();
alamat.dispose();
hp.dispose();

await muatData();

if (!mounted) return;

tampilPesan(
  edit
      ? 'Data berhasil diperbarui'
      : 'Nasabah berhasil ditambahkan',
);
                } catch (e) {
                  tampilPesan('Gagal menyimpan data: $e');
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  // MENGHAPUS DATA NASABAH
  Future<void> hapusNasabah(int id, String nama) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Nasabah'),
        content: Text('Yakin ingin menghapus $nama?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true) return;

    try {
      await DBHelper.hapusNasabah(id);
      await muatData();
      tampilPesan('Nasabah berhasil dihapus');
    } catch (e) {
      tampilPesan('Gagal menghapus data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasil = nasabah.where((item) {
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
                hintText: 'Cari nama nasabah...',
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

          // JUMLAH NASABAH
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Nasabah',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${hasil.length} Nasabah',
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // DAFTAR NASABAH
          Expanded(
            child: loading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : hasil.isEmpty
                    ? const Center(
                        child: Text('Belum ada data nasabah'),
                      )
                    : RefreshIndicator(
                        onRefresh: muatData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: hasil.length,
                          itemBuilder: (context, index) {
                            final item = hasil[index];

                            return Card(
                              color: Colors.white,
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor:
                                      Color(0xFFDDF3E4),
                                  child: Icon(
                                    Icons.person,
                                    color: Colors.green,
                                  ),
                                ),

                                title: Text(
                                  item['nama'] ?? '',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                subtitle: Text(
                                  '${item['alamat'] ?? ''}\n'
                                  '${item['no_hp'] ?? ''}',
                                ),

                                isThreeLine: true,

                                trailing: PopupMenuButton(
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    const PopupMenuItem(
                                      value: 'hapus',
                                      child: Text('Hapus'),
                                    ),
                                  ],
                                  onSelected: (value) {
                                    if (value == 'edit') {
                                      formNasabah(data: item);
                                    } else if (value == 'hapus') {
                                      hapusNasabah(
                                        item['id'] as int,
                                        item['nama'].toString(),
                                      );
                                    }
                                  },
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
        onPressed: () => formNasabah(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Nasabah'),
      ),
    );
  }
}