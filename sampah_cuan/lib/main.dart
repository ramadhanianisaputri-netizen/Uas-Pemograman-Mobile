
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

const String bloggerUrl = 'https://www.sampahcuan.my.id/';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppProvider(),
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
          seedColor: const Color(0xFF16834A),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F8F4),
      ),
      home: const LoginScreen(),
    );
  }
}

// ======================================
// WARNA APLIKASI
// ======================================

const Color hijau = Color(0xFF16834A);
const Color latar = Color(0xFFF4F8F4);

// ======================================
// HALAMAN LOGIN
// ======================================

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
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
                  size: 90,
                  color: hijau,
                ),
                const SizedBox(height: 15),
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
                  style: TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 45),
                const Text(
                  'Masuk Sebagai',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                roleCard(
                  context,
                  'Nasabah',
                  'Setor sampah dan pantau saldo',
                  Icons.person,
                  'nasabah',
                ),
                const SizedBox(height: 15),
                roleCard(
                  context,
                  'Admin',
                  'Kelola nasabah dan transaksi',
                  Icons.admin_panel_settings,
                  'admin',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget roleCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    String role,
  ) {
    return Card(
      elevation: 2,
      child: ListTile(
        contentPadding: const EdgeInsets.all(18),
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(icon, color: hijau),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: () {
          context.read<AppProvider>().setRole(role);

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => MainScreen(role: role),
            ),
          );
        },
      ),
    );
  }
}

// ======================================
// HALAMAN UTAMA
// ======================================

class MainScreen extends StatefulWidget {
  final String role;

  const MainScreen({super.key, required this.role});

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
            const TransactionPage(),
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
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () {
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

class CustomerDashboard extends StatelessWidget {
  const CustomerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Halo, Nasabah!',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text('Selamat datang di SampahCuan.'),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: hijau,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total Saldo',
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 8),
              Text(
                'Rp0',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Saldo hasil setoran sampah',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Total Sampah',
                value: '0 kg',
                icon: Icons.recycling,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                title: 'Transaksi',
                value: '0',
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
    );
  }
}

// ======================================
// DASHBOARD ADMIN
// ======================================

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Dashboard Admin',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Text('Ringkasan pengelolaan bank sampah.'),
        const SizedBox(height: 20),
        const SummaryCard(
          title: 'Total Nasabah',
          value: '0',
          icon: Icons.people,
        ),
        const SummaryCard(
          title: 'Total Setoran',
          value: '0 kg',
          icon: Icons.recycling,
        ),
        const SummaryCard(
          title: 'Transaksi',
          value: '0',
          icon: Icons.receipt_long,
        ),
      ],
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
            Icon(icon, color: hijau, size: 28),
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
// HALAMAN NASABAH
// ======================================

class CustomerPage extends StatelessWidget {
  const CustomerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyPage(
      title: 'Data Nasabah',
      description: 'Daftar nasabah akan ditampilkan di sini.',
      icon: Icons.people,
    );
  }
}

// ======================================
// HALAMAN JENIS SAMPAH
// ======================================

class WastePage extends StatelessWidget {
  const WastePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyPage(
      title: 'Jenis Sampah',
      description: 'Plastik, kertas, kardus, dan logam.',
      icon: Icons.recycling,
    );
  }
}

// ======================================
// HALAMAN TRANSAKSI
// ======================================

class TransactionPage extends StatelessWidget {
  const TransactionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyPage(
      title: 'Riwayat Transaksi',
      description: 'Catatan setoran akan ditampilkan di sini.',
      icon: Icons.receipt_long,
    );
  }
}

// ======================================
// HALAMAN PROFIL
// ======================================

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyPage(
      title: 'Profil',
      description: 'Informasi pengguna SampahCuan.',
      icon: Icons.person,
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

    final berhasil = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!berhasil && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka halaman Blogger.'),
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
