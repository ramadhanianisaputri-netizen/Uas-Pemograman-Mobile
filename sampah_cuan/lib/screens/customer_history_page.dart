import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../database/db_helper.dart';
import '../providers/auth_provider.dart';

const Color hijau = Color(0xFF16834A);

class CustomerHistoryPage extends StatefulWidget {
  const CustomerHistoryPage({super.key});

  @override
  State<CustomerHistoryPage> createState() =>
      _CustomerHistoryPageState();
}

class _CustomerHistoryPageState extends State<CustomerHistoryPage> {
  List<Map<String, dynamic>> transaksi = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    muatTransaksi();
  }

  Future<void> muatTransaksi() async {
    try {
      final user = context.read<AuthProvider>().currentUser;

      if (user == null) {
        throw Exception('Pengguna belum login.');
      }

      final nasabah = await DBHelper.getNasabahByUserId(user['id']);

      if (nasabah == null) {
        if (!mounted) return;

        setState(() {
          transaksi = [];
          loading = false;
        });
        return;
      }

      final data = await DBHelper.getTransaksiByNasabahId(
        nasabah['id'],
      );

      if (!mounted) return;

      setState(() {
        transaksi = data;
        loading = false;
        error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  String rupiah(num angka) {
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

  String formatTanggal(dynamic tanggal) {
    if (tanggal == null) return '-';

    try {
      final date = DateTime.parse(tanggal.toString());

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}';
    } catch (_) {
      return tanggal.toString();
    }
  }

  String formatBerat(dynamic berat) {
    final angka = (berat as num?)?.toDouble() ?? 0;

    if (angka % 1 == 0) {
      return angka.toInt().toString();
    }

    return angka.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 45,
                color: Colors.red,
              ),
              const SizedBox(height: 10),
              Text(
                'Gagal memuat riwayat transaksi.\n$error',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() => loading = true);
                  muatTransaksi();
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: muatTransaksi,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Riwayat Transaksi',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Daftar setoran sampah yang pernah kamu lakukan.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          if (transaksi.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 55,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'Belum ada transaksi.',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Riwayat setoran sampah akan muncul di sini.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ...transaksi.map((item) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFDDF3E4),
                            child: Icon(
                              Icons.recycling,
                              color: hijau,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item['jenis_sampah']?.toString() ?? '-',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Text(
                            rupiah(
                              (item['total'] as num?) ?? 0,
                            ),
                            style: const TextStyle(
                              color: hijau,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 25),
                      _info('Berat', '${formatBerat(item['berat'])} kg'),
                      _info('Harga per kg', rupiah(
                        (item['harga'] as num?) ?? 0,
                      )),
                      _info('Tanggal', formatTanggal(item['tanggal'])),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _info(String judul, String nilai) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            judul,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            nilai,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
} 