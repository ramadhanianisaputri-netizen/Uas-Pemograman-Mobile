import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/nasabah_model.dart';
import '../models/transaksi_model.dart';
import '../services/constants.dart';
import '../services/format.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_state.dart';

class CustomerDetailPage extends StatefulWidget {
  final NasabahModel nasabah;

  const CustomerDetailPage({super.key, required this.nasabah});

  @override
  State<CustomerDetailPage> createState() => _CustomerDetailPageState();
}

class _CustomerDetailPageState extends State<CustomerDetailPage> {
  late Future<List<TransaksiModel>> _future;

  @override
  void initState() {
    super.initState();
    _future = _muat();
  }

  Future<List<TransaksiModel>> _muat() async {
    final data = await DBHelper.getTransaksiByNasabahId(widget.nasabah.id!);
    return data.map((e) => TransaksiModel.fromMap(e)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.nasabah;

    return Scaffold(
      appBar: AppBar(title: Text(n.nama)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: hijau,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Saldo', style: TextStyle(color: Colors.white)),
                Text(
                  rupiah(n.saldo),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            leading: const Icon(Icons.location_on, color: hijau),
            title: Text(n.alamat),
          ),
          ListTile(
            leading: const Icon(Icons.phone, color: hijau),
            title: Text(n.noHp),
          ),
          const Divider(),
          const Text(
            'Riwayat Setoran',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<TransaksiModel>>(
            future: _future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator()),
                );
              }

              if (snapshot.hasError) {
                return ErrorState(
                  message: 'Gagal memuat riwayat.\n${snapshot.error}',
                  onRetry: () => setState(() => _future = _muat()),
                );
              }

              final list = snapshot.data ?? [];

              if (list.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(30),
                  child: EmptyState(
                    message: 'Belum ada setoran.',
                    icon: Icons.receipt_long,
                  ),
                );
              }

              return Column(
                children: list.map((t) {
                  return Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFDDF3E4),
                        child: Icon(Icons.recycling, color: hijau),
                      ),
                      title: Text(t.jenisSampah),
                      subtitle:
                          Text('${formatBerat(t.berat)} kg - ${t.tanggal}'),
                      trailing: Text(
                        rupiah(t.total),
                        style: const TextStyle(
                          color: hijau,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}