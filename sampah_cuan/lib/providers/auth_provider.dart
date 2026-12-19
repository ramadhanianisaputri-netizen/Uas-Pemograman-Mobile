import 'package:flutter/material.dart';
import '../database/db_helper.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? currentUser;
  bool isLoading = false;
  String? errorMessage;

  bool get isLoggedIn => currentUser != null;
  bool get isAdmin => currentUser?['role'] == 'admin';
  bool get isNasabah => currentUser?['role'] == 'nasabah';

  // LOGIN
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final user = await DBHelper.loginUser(
        email.trim(),
        password,
      );

      if (user == null) {
        errorMessage = 'Email atau password salah.';
        return false;
      }

      currentUser = user;
      return true;
    } catch (e) {
      errorMessage = 'Login gagal: $e';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // REGISTER
  Future<bool> register({
    required String nama,
    required String email,
    required String password,
    required String alamat,
    required String noHp,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await DBHelper.registerNasabahAccount(
        nama: nama,
        email: email,
        password: password,
        alamat: alamat,
        noHp: noHp,
      );

      return true;
    } catch (e) {
      errorMessage = 'Registrasi gagal. Email mungkin sudah digunakan.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // UPDATE NAMA PENGGUNA
  void updateNama(String nama) {
    if (currentUser != null) {
      currentUser!['nama'] = nama;
      notifyListeners();
    }
  }

  // LOGOUT
  void logout() {
    currentUser = null;
    errorMessage = null;
    notifyListeners();
  }
}