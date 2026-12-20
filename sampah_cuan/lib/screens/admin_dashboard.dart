import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../services/constants.dart';
import '../services/format.dart';
import '../widgets/error_state.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int totalNasabah = 0;
  int totalTransaksi = 0;
  double totalBerat = 0;
  int totalPendapatan = 0;

  List<Map<String, dynamic>> transaksiTerbaru = [];

  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    muatDashboard();
  }

  Future<void> muatDashboard() async {
    try {
      final nasabah = await DBHelper.getNasabah();
      final transaksi = await DBHelper.getTransaksi();

      double berat = 0;
      int pendapatan = 0;

      for (final item in transaksi) {
        berat += (item['berat'] as num).toDouble();
        pendapatan += (item['total'] as num).toInt();
      }

      if (!mounted) return;

      setState(() {
        totalNasabah = nasabah.length;
        totalTransaksi = transaksi.length;
        totalBerat = berat;
        totalPendapatan = pendapatan;
        transaksiTerbaru = transaksi.take(5).toList();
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

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return ErrorState(
        message: 'Gagal memuat dashboard.\n$error',
        onRetry: () {
          setState(() {
            loading = true;
            error = null;
          });
          muatDashboard();
        },
      );
    }

    return RefreshIndicator(
      onRefresh: muatDashboard,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Dashboard Admin',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Text(
            'Ringkasan pengelolaan bank sampah.',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          _kartuDashboard(
            'Total Nasabah',
            totalNasabah.toString(),
            Icons.people,
            hijau,
          ),
          _kartuDashboard(
            'Total Setoran Sampah',
            '${formatBerat(totalBerat)} Kg',
            Icons.recycling,
            Colors.orange,
          ),
          _kartuDashboard(
            'Total Transaksi',
            totalTransaksi.toString(),
            Icons.receipt_long,
            Colors.blue,
          ),
          _kartuDashboard(
            'Total Nilai Setoran',
            rupiah(totalPendapatan),
            Icons.payments,
            Colors.purple,
          ),
          const SizedBox(height: 20),
          const Text(
            'Transaksi Terbaru',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          if (transaksiTerbaru.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text('Belum ada transaksi setoran.'),
                ),
              ),
            )
          else
            ...transaksiTerbaru.map((item) {
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFDDF3E4),
                    child: Icon(Icons.recycling, color: hijau),
                  ),
                  title: Text(
                    item['nama_nasabah'].toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${item['jenis_sampah']} - '
                    '${formatBerat(item['berat'] as num)} Kg',
                  ),
                  trailing: Text(
                    rupiah(item['total'] as num),
                    style: const TextStyle(
                      color: hijau,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }),
          const SizedBox(height: 15),
          const Card(
            color: Color(0xFFE3F3E8),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.eco, color: hijau, size: 35),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Sampah Terpilah, Nilai Bertambah!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: hijau,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuDashboard(
    String judul,
    String nilai,
    IconData ikon,
    Color warna,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: warna.withValues(alpha: 0.12),
              child: Icon(ikon, color: warna),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 5),
                  Text(
                    nilai,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}