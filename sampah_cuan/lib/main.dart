import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'providers/auth_provider.dart';
import 'providers/nasabah_provider.dart';
import 'providers/transaksi_provider.dart';
import 'providers/waste_provider.dart';
import 'screens/login_screen.dart';
import 'services/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NasabahProvider()),
        ChangeNotifierProvider(create: (_) => TransaksiProvider()),
        ChangeNotifierProvider(create: (_) => WasteProvider()),
      ],
      child: const SampahCuanApp(),
    ),
  );
}

class SampahCuanApp extends StatelessWidget {
  const SampahCuanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SampahCuan',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: hijau),
        scaffoldBackgroundColor: latar,
      ),
      home: const LoginScreen(),
    );
  }
}