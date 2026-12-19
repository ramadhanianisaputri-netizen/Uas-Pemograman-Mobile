import 'screens/customer_history_page.dart';
import 'providers/auth_provider.dart';
import 'screens/register_screen.dart';
import 'database/db_helper.dart';
import 'screens/transaction_page.dart';
import 'screens/waste_page.dart';
import 'screens/customer_page.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

const String bloggerUrl = 'https://www.sampahcuan.my.id/';

const Color hijau = Color(0xFF16834A);
const Color latar = Color(0xFFF4F8F4);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AppProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(),
        ),
      ],
      child: const SampahCuanApp(),
    ),
  );
}

// ======================================
// APP PROVIDER
// ======================================

class AppProvider extends ChangeNotifier {
  String role = '';

  void setRole(String value) {
    role = value;
    notifyListeners();
  }
}

// ======================================
// APLIKASI UTAMA
// ======================================

class SampahCuanApp extends StatelessWidget {
  const SampahCuanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SampahCuan',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: hijau,
        ),
        scaffoldBackgroundColor: latar,
      ),
      home: const LoginScreen(),
    );
  }
}

// ======================================
// HALAMAN LOGIN
// ======================================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool sembunyikanPassword = true;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> masuk() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email dan password harus diisi.'),
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();

    final berhasil = await auth.login(
      email: emailController.text,
      password: passwordController.text,
    );

    if (!mounted) return;

    if (berhasil) {
      final role = auth.currentUser!['role'] as String;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MainScreen(role: role),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Login gagal.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.recycling,
                  size: 85,
                  color: hijau,
                ),
                const SizedBox(height: 12),
                const Text(
                  'SampahCuan',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: hijau,
                  ),
                ),
                const Text(
                  'Sampah Terpilah, Nilai Bertambah!',
                ),
                const SizedBox(height: 35),
                const Text(
                  'Login Akun',
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 22),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: passwordController,
                  obscureText: sembunyikanPassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        sembunyikanPassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          sembunyikanPassword =
                              !sembunyikanPassword;
                        });
                      },
                    ),
                  ),
                  onSubmitted: (_) => masuk(),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: loading ? null : masuk,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hijau,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                    child: loading
                        ? const CircularProgressIndicator(
                            color: Colors.white,
                          )
                        : const Text('Masuk'),
                  ),
                ),
                const SizedBox(height: 15),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegisterScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Belum punya akun? Daftar sekarang',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ======================================
// HALAMAN UTAMA
// ======================================

class MainScreen extends StatefulWidget {
  final String role;

  const MainScreen({
    super.key,
    required this.role,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.role == 'admin';

    final List<Widget> pages = isAdmin
        ? [
            const AdminDashboard(),
            const CustomerPage(),
            const WastePage(),
            const TransactionPage(),
            const ProfilePage(),
          ]
        : [
            const CustomerDashboard(),
            const CustomerHistoryPage(),
            const EducationPage(),
            const ProfilePage(),
          ];

    final List<NavigationDestination> destinations = isAdmin
        ? const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              label: 'Nasabah',
            ),
            NavigationDestination(
              icon: Icon(Icons.recycling),
              label: 'Sampah',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long),
              label: 'Transaksi',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profil',
            ),
          ]
        : const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Beranda',
            ),
            NavigationDestination(
              icon: Icon(Icons.history),
              label: 'Riwayat',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              label: 'Edukasi',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'Profil',
            ),
          ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SampahCuan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().logout();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: destinations,
      ),
    );
  }
}

// ======================================
// DASHBOARD NASABAH
// ======================================

class CustomerDashboard extends StatefulWidget {
  const CustomerDashboard({super.key});

  @override
  State<CustomerDashboard> createState() =>
      _CustomerDashboardState();
}

class _CustomerDashboardState extends State<CustomerDashboard> {
  String nama = 'Nasabah';
  int saldo = 0;
  double totalBerat = 0;
  int totalTransaksi = 0;
  bool loading = true;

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

      final nasabah = await DBHelper.getNasabahByUserId(
        user['id'],
      );

      if (nasabah != null) {
        final berat = await DBHelper.getTotalBeratNasabah(
          nasabah['id'],
        );

        final jumlah =
            await DBHelper.getJumlahTransaksiNasabah(
          nasabah['id'],
        );

        if (!mounted) return;

        setState(() {
          nama = nasabah['nama']?.toString() ?? 'Nasabah';
          saldo = (nasabah['saldo'] as num?)?.toInt() ?? 0;
          totalBerat = (berat as num).toDouble();
          totalTransaksi = jumlah;
          loading = false;
        });
      } else {
        if (!mounted) return;

        setState(() {
          nama = user['nama']?.toString() ?? 'Nasabah';
          loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat dashboard: $e'),
        ),
      );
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

  String formatBerat(double angka) {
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

    return RefreshIndicator(
      onRefresh: muatDashboard,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'Halo, $nama!',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            'Selamat datang di SampahCuan.',
          ),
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
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Card(
            child: ListTile(
              leading: Icon(
                Icons.eco,
                color: hijau,
                size: 35,
              ),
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

// ======================================
// DASHBOARD ADMIN
// ======================================

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int totalNasabah = 0;
  int totalTransaksi = 0;
  double totalBerat = 0;
  int totalPendapatan = 0;

  List<Map<String, dynamic>> transaksiTerbaru = [];

  bool loading = true;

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
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat dashboard: $e'),
        ),
      );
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

  String beratFormat(double angka) {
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

    return RefreshIndicator(
      onRefresh: muatDashboard,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Dashboard Admin',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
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
            '${beratFormat(totalBerat)} Kg',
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
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (transaksiTerbaru.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'Belum ada transaksi setoran.',
                  ),
                ),
              ),
            )
          else
            ...transaksiTerbaru.map((item) {
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: Color(0xFFDDF3E4),
                    child: Icon(
                      Icons.recycling,
                      color: hijau,
                    ),
                  ),
                  title: Text(
                    item['nama_nasabah'].toString(),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '${item['jenis_sampah']} - '
                    '${beratFormat(
                      (item['berat'] as num).toDouble(),
                    )} Kg',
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
          Card(
            color: const Color(0xFFE3F3E8),
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.eco,
                    color: hijau,
                    size: 35,
                  ),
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
                backgroundColor: warna.withValues(alpha: 0.12),               child: Icon(
                ikon,
                color: warna,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: const TextStyle(
                      color: Colors.grey,
                    ),
                  ),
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

// ======================================
// KARTU RINGKASAN
// ======================================

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: hijau,
              size: 28,
            ),
            const SizedBox(height: 12),
            Text(title),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================
// HALAMAN PROFIL
// ======================================

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final namaController = TextEditingController();
  final alamatController = TextEditingController();
  final hpController = TextEditingController();

  String email = '';
  int? nasabahId;
  bool loading = true;
  bool menyimpan = false;

  @override
  void initState() {
    super.initState();
    muatProfil();
  }

  @override
  void dispose() {
    namaController.dispose();
    alamatController.dispose();
    hpController.dispose();
    super.dispose();
  }

  Future<void> muatProfil() async {
    try {
      final user = context.read<AuthProvider>().currentUser;

      if (user == null) {
        throw Exception('Pengguna belum login.');
      }

      email = user['email']?.toString() ?? '';

      final nasabah = await DBHelper.getNasabahByUserId(
        user['id'] as int,
      );

      if (!mounted) return;

      if (nasabah != null) {
        nasabahId = nasabah['id'] as int;
        namaController.text =
            nasabah['nama']?.toString() ?? '';
        alamatController.text =
            nasabah['alamat']?.toString() ?? '';
        hpController.text =
            nasabah['no_hp']?.toString() ?? '';
      }

      setState(() {
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat profil: $e'),
        ),
      );
    }
  }

  Future<void> simpanProfil() async {
    if (namaController.text.trim().isEmpty ||
        alamatController.text.trim().isEmpty ||
        hpController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Semua data harus diisi.'),
        ),
      );
      return;
    }

    if (nasabahId == null) return;

    setState(() {
      menyimpan = true;
    });

    try {
      await DBHelper.updateProfilNasabah(
        nasabahId: nasabahId!,
        nama: namaController.text.trim(),
        alamat: alamatController.text.trim(),
        noHp: hpController.text.trim(),
      );

      if (!mounted) return;

      context.read<AuthProvider>().updateNama(
        namaController.text.trim(),
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil berhasil diperbarui!'),
          backgroundColor: hijau,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan profil: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          menyimpan = false;
        });
      }
    }
  }

  Widget fieldProfil(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(
            icon,
            color: hijau,
          ),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: Color(0xFFDDF3E4),
            child: Icon(
              Icons.person,
              size: 55,
              color: hijau,
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Center(
          child: Text(
            'Profil Saya',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 25),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Informasi Akun',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                fieldProfil(
                  'Nama Lengkap',
                  namaController,
                  Icons.person_outline,
                ),
                TextField(
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    hintText: email,
                    prefixIcon: const Icon(
                      Icons.email,
                      color: hijau,
                    ),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                fieldProfil(
                  'Alamat',
                  alamatController,
                  Icons.location_on_outlined,
                ),
                fieldProfil(
                  'Nomor HP',
                  hpController,
                  Icons.phone_outlined,
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        menyimpan || nasabahId == null
                            ? null
                            : simpanProfil,
                    icon: menyimpan
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      menyimpan
                          ? 'Menyimpan...'
                          : 'Simpan Perubahan',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hijau,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ======================================
// HALAMAN EDUKASI
// ======================================

class EducationPage extends StatelessWidget {
  const EducationPage({super.key});

  Future<void> bukaBlogger(BuildContext context) async {
    final uri = Uri.parse(bloggerUrl);

    try {
      final berhasil = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!berhasil && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tidak dapat membuka halaman Blogger.',
            ),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Terjadi kesalahan saat membuka Blogger.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.menu_book,
              size: 75,
              color: hijau,
            ),
            const SizedBox(height: 15),
            const Text(
              'Edukasi SampahCuan',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Pelajari cara memilah sampah dan '
              'menjaga lingkungan melalui informasi '
              'di website SampahCuan.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => bukaBlogger(context),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Buka Website Edukasi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: hijau,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================
// KOMPONEN HALAMAN KOSONG
// ======================================

class EmptyPage extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const EmptyPage({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 65,
              color: hijau,
            ),
            const SizedBox(height: 15),
            Text(
              title,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}