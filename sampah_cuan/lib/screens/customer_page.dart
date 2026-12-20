import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/nasabah_model.dart';
import '../providers/nasabah_provider.dart';
import '../services/constants.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';
import 'customer_detail_page.dart';

class CustomerPage extends StatefulWidget {
  const CustomerPage({super.key});

  @override
  State<CustomerPage> createState() => _CustomerPageState();
}

class _CustomerPageState extends State<CustomerPage> {
  String pencarian = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NasabahProvider>().loadNasabah();
    });
  }

  void tampilPesan(String pesan) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan)),
    );
  }

  // FORM TAMBAH DAN EDIT
  void formNasabah({NasabahModel? data}) {
    final nama = TextEditingController(text: data?.nama ?? '');
    final alamat = TextEditingController(text: data?.alamat ?? '');
    final hp = TextEditingController(text: data?.noHp ?? '');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(data != null ? 'Edit Nasabah' : 'Tambah Nasabah'),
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
                    validator: (v) => v == null || v.trim().isEmpty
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
                    validator: (v) => v == null || v.trim().isEmpty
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
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nomor HP wajib diisi'
                        : null,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;

                final provider = context.read<NasabahProvider>();

                final berhasil = data != null
                    ? await provider.editNasabah(
                        id: data.id!,
                        nama: nama.text.trim(),
                        alamat: alamat.text.trim(),
                        noHp: hp.text.trim(),
                      )
                    : await provider.tambahNasabah(
                        nama: nama.text.trim(),
                        alamat: alamat.text.trim(),
                        noHp: hp.text.trim(),
                      );

                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);

                if (!mounted) return;
                tampilPesan(
                  berhasil
                      ? (data != null
                          ? 'Data berhasil diperbarui'
                          : 'Nasabah berhasil ditambahkan')
                      : provider.errorMessage ?? 'Gagal menyimpan data',
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    ).then((_) {
      nama.dispose();
      alamat.dispose();
      hp.dispose();
    });
  }

  // HAPUS DENGAN KONFIRMASI
  Future<void> hapusNasabah(NasabahModel item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Nasabah'),
        content: Text('Yakin ingin menghapus ${item.nama}?'),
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
      ),
    );

    if (yakin != true || !mounted) return;

    final provider = context.read<NasabahProvider>();
    final berhasil = await provider.hapusNasabah(item.id!);

    if (!mounted) return;
    tampilPesan(
      berhasil
          ? 'Nasabah berhasil dihapus'
          : provider.errorMessage ?? 'Gagal menghapus',
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NasabahProvider>();

    final hasil = provider.daftarNasabah.where((item) {
      return item.nama.toLowerCase().contains(pencarian.toLowerCase());
    }).toList();

    Widget isi;

    if (provider.isLoading && provider.daftarNasabah.isEmpty) {
      isi = const Center(child: CircularProgressIndicator());
    } else if (provider.errorMessage != null &&
        provider.daftarNasabah.isEmpty) {
      isi = ErrorState(
        message: provider.errorMessage!,
        onRetry: () => provider.loadNasabah(),
      );
    } else if (hasil.isEmpty) {
      isi = const EmptyState(
        message: 'Belum ada data nasabah',
        icon: Icons.people_outline,
      );
    } else {
      isi = RefreshIndicator(
        onRefresh: () => provider.loadNasabah(),
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
          itemCount: hasil.length,
          itemBuilder: (context, index) {
            final item = hasil[index];

            return Card(
              color: Colors.white,
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFDDF3E4),
                  child: Icon(Icons.person, color: hijau),
                ),
                title: Text(
                  item.nama,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('${item.alamat}\n${item.noHp}'),
                isThreeLine: true,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CustomerDetailPage(nasabah: item),
                    ),
                  );
                },
                trailing: PopupMenuButton<String>(
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                  ],
                  onSelected: (value) {
                    if (value == 'edit') {
                      formNasabah(data: item);
                    } else {
                      hapusNasabah(item);
                    }
                  },
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: latar,
      body: Column(
        children: [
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
              onChanged: (value) => setState(() => pencarian = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daftar Nasabah',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${hasil.length} Nasabah',
                  style: const TextStyle(
                    color: hijau,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(child: isi),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: hijau,
        foregroundColor: Colors.white,
        onPressed: () => formNasabah(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Nasabah'),
      ),
    );
  }
}