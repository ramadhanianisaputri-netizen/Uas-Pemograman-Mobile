import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/waste_model.dart';

class WasteProvider extends ChangeNotifier {
  List<WasteModel> daftarSampah = [];

  bool isLoading = false;
  String? errorMessage;

  Future<void> loadSampah() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await DBHelper.getJenisSampah();

      daftarSampah = data
          .map((item) => WasteModel.fromMap(item))
          .toList();
    } catch (e) {
      errorMessage = 'Gagal mengambil data sampah: $e';
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> tambah(
    String nama,
    int harga,
  ) async {
    try {
      await DBHelper.tambahSampah(nama, harga);
      await loadSampah();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> edit(
    int id,
    String nama,
    int harga,
  ) async {
    try {
      await DBHelper.editSampah(id, nama, harga);
      await loadSampah();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> hapus(int id) async {
    try {
      await DBHelper.hapusSampah(id);
      await loadSampah();
      return true;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}