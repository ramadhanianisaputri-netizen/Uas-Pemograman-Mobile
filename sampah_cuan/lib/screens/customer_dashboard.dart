import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../database/db_helper.dart';
import '../providers/auth_provider.dart';
import '../services/constants.dart';
import '../services/format.dart';
import '../widgets/error_state.dart';
import '../widgets/summary_card.dart';

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() => _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  String nama = 'Nasabah';
  int saldo = 0;
  double totalBerat = 0;
  int totalTransaksi = 0;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    muatDashboard();
  }

  Future<void> muatDashboard() async {
    try {
      final user = context.read<AuthProvider>().currentUser;

      if (user == null) {
        if (!mounted) return;
        setState(() => loading = false);
        return;
      }

      final nasabah = await DBHelper.getNasabahByUserId(user['id']);

      if (nasabah != null) {
        final berat = await DBHelper.getTotalBeratNasabah(nasabah['id']);
        final jumlah =
            await DBHelper.getJumlahTransaksiNasabah(nasabah['id']);

        if (!mounted) return;

        setState(() {
          nama = nasabah['nama']?.toString() ?? 'Nasabah';
          saldo = (nasabah['saldo'] as num?)?.toInt() ?? 0;
          totalBerat = berat;
          totalTransaksi = jumlah;
          loading = false;
          error = null;
        });
      } else {
        if (!mounted) return;

        setState(() {
          nama = user['nama']?.toString() ?? 'Nasabah';
          loading = false;
          error = null;
        });
      }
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
          Text(
            'Halo, $nama!',
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const Text('Selamat datang di SampahCuan.'),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: hijau,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total Saldo',
                  style: TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  rupiah(saldo),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Saldo hasil setoran sampah',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                  title: 'Total Sampah',
                  value: '${formatBerat(totalBerat)} kg',
                  icon: Icons.recycling,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  title: 'Transaksi',
                  value: totalTransaksi.toString(),
                  icon: Icons.receipt_long,
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Informasi Lingkungan',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const Card(
            child: ListTile(
              leading: Icon(Icons.eco, color: hijau, size: 35),
              title: Text('Ayo Pilah Sampah!'),
              subtitle: Text(
                'Sampah yang dipilah dengan baik '
                'dapat memiliki nilai ekonomi.',
              ),
            ),
          ),
        ],
      ),
    );
  }
}