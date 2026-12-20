import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/nasabah_model.dart';

class NasabahProvider extends ChangeNotifier {
  List<NasabahModel> daftarNasabah = [];

  bool isLoading = false;
  String? errorMessage;

  Future<void> loadNasabah() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await DBHelper.getNasabah();

      daftarNasabah = data.map((item) => NasabahModel.fromMap(item)).toList();
    } catch (e) {
      errorMessage = 'Gagal mengambil data nasabah: $e';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> tambahNasabah({
    required String nama,
    required String alamat,
    required String noHp,
  }) async {
    try {
      await DBHelper.tambahNasabah(nama, alamat, noHp);
      await loadNasabah();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> editNasabah({
    required int id,
    required String nama,
    required String alamat,
    required String noHp,
  }) async {
    try {
      await DBHelper.editNasabah(id, nama, alamat, noHp);
      await loadNasabah();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapusNasabah(int id) async {
    try {
      await DBHelper.hapusNasabah(id);
      await loadNasabah();
      return true;
    } catch (e) {
      errorMessage =
          e.toString().contains('FOREIGN KEY')
              ? 'Nasabah tidak bisa dihapus karena sudah memiliki transaksi.'
              : 'Gagal menghapus nasabah: $e';
      notifyListeners();
      return false;
    }
  }
}
