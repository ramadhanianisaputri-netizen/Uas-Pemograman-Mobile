import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/transaksi_model.dart';

class TransaksiProvider extends ChangeNotifier {
  List<TransaksiModel> daftarTransaksi = [];

  bool isLoading = false;
  String? errorMessage;

  int totalSaldo = 0;

  Future<void> loadTransaksi() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await DBHelper.getTransaksi();

      daftarTransaksi = data
          .map((item) => TransaksiModel.fromMap(item))
          .toList();

      totalSaldo = await DBHelper.getTotalSaldo();
    } catch (e) {
      errorMessage = 'Gagal mengambil transaksi: $e';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> tambahTransaksi({
    required int nasabahId,
    required String namaNasabah,
    required String jenisSampah,
    required double berat,
    required int harga,
    required String tanggal,
  }) async {
    try {
      await DBHelper.tambahTransaksi(
        nasabahId: nasabahId,
        namaNasabah: namaNasabah,
        jenisSampah: jenisSampah,
        berat: berat,
        harga: harga,
        tanggal: tanggal,
      );

      await loadTransaksi();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> editTransaksi({
    required int id,
    required int nasabahId,
    required String namaNasabah,
    required String jenisSampah,
    required double berat,
    required int harga,
    required String tanggal,
  }) async {
    try {
      await DBHelper.editTransaksi(
        id: id,
        nasabahId: nasabahId,
        namaNasabah: namaNasabah,
        jenisSampah: jenisSampah,
        berat: berat,
        harga: harga,
        tanggal: tanggal,
      );

      await loadTransaksi();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapusTransaksi(int id) async {
    try {
      await DBHelper.hapusTransaksi(id);
      await loadTransaksi();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}