import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:device_preview/device_preview.dart';

void main() {
  runApp(
    DevicePreview(
      enabled: true,
      builder: (context) => const GodDataXApp(),
    ),
  );
}

class GodDataXApp extends StatelessWidget {
  const GodDataXApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GodDataX iOS OB55',
      debugShowCheckedModeBanner: false,
      useInheritedMediaQuery: true,
      locale: DevicePreview.locale(context),
      builder: DevicePreview.appBuilder,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF09090D),
        primaryColor: const Color(0xFFFF1E27),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF1E27),
          surface: Color(0xFF121218),
        ),
      ),
      home: const MainGateScreen(),
    );
  }
}

// ==========================================
// 1. AUTH & STATE SERVICE (OB55 -> OB56 Target)
// ==========================================
class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._internal();
  AuthService._internal() {
    _startCountdownTimer();
    _checkOB56Expiration();
  }

  bool isAuthenticated = false;
  String currentLicense = '';
  String? errorMessage;
  String deviceUserId = 'user-7842a';
  String hwid = 'GDX-IOS-48E892';
  String countdownString = '16 Hari 07:20:00';
  Timer? _timer;

  // OB56 Target Release Date: 16 December 2026
  static final DateTime ob56ReleaseDate = DateTime(2026, 12, 16, 0, 0, 0);

  static bool isOB56Reached() {
    return DateTime.now().isAfter(ob56ReleaseDate);
  }

  void _checkOB56Expiration() {
    if (isOB56Reached()) {
      isAuthenticated = false;
      errorMessage = 'Free Fire telah diperbarui ke OB56. Versi GodDataX OB55 telah kedaluwarsa otomatis.';
      notifyListeners();
    }
  }

  void _startCountdownTimer() {
    _updateCountdown();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateCountdown();
      _checkOB56Expiration();
    });
  }

  void _updateCountdown() {
    final diff = ob56ReleaseDate.difference(DateTime.now());
    if (diff.isNegative) {
      countdownString = '00:00:00 (Kedaluwarsa)';
    } else {
      final days = diff.inDays;
      final hours = (diff.inHours % 24).toString().padLeft(2, '0');
      final minutes = (diff.inMinutes % 60).toString().padLeft(2, '0');
      final seconds = (diff.inSeconds % 60).toString().padLeft(2, '0');
      countdownString = '$days Hari $hours:$minutes:$seconds';
    }
    notifyListeners();
  }

  bool login(String license) {
    _checkOB56Expiration();
    if (isOB56Reached()) {
      errorMessage = 'Free Fire telah diperbarui ke OB56. GodDataX OB55 telah kedaluwarsa otomatis.';
      notifyListeners();
      return false;
    }

    final trimmed = license.trim().toUpperCase();
    if (trimmed.isEmpty) {
      errorMessage = 'Silakan masukkan lisensi';
      notifyListeners();
      return false;
    }

    // Valid Pre-Approved OB55 Keys
    const validKeys = {'OB55VIP', 'OB55GODDATAX', 'VIPACCESS', 'IOSVIP', 'SAIKUTO', 'GDX-IOS-01', 'GDX-IOS-02'};
    if (validKeys.contains(trimmed) || trimmed.startsWith('GDX-IOS-')) {
      currentLicense = trimmed;
      isAuthenticated = true;
      errorMessage = null;
      notifyListeners();
      return true;
    } else {
      errorMessage = 'Lisensi tidak valid atau tidak terdaftar';
      notifyListeners();
      return false;
    }
  }

  void logout() {
    isAuthenticated = false;
    currentLicense = '';
    notifyListeners();
  }
}

// ==========================================
// 2. MAIN GATE SCREEN (Switches Login / Dashboard)
// ==========================================
class MainGateScreen extends StatefulWidget {
  const MainGateScreen({super.key});

  @override
  State<MainGateScreen> createState() => _MainGateScreenState();
}

class _MainGateScreenState extends State<MainGateScreen> {
  final auth = AuthService.instance;

  @override
  void initState() {
    super.initState();
    auth.addListener(_onAuthChanged);
  }

  @override
  void dispose() {
    auth.removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return auth.isAuthenticated ? const MainNavigationShell() : const LoginScreen();
  }
}

// ==========================================
// 3. DYNAMIC ISLAND BANNER COMPONENT
// ==========================================
class DynamicIslandBanner extends StatelessWidget {
  const DynamicIslandBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

// ==========================================
// 4. LOGIN SCREEN
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _licenseCtrl = TextEditingController(text: '');
  final auth = AuthService.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFB80006),
              Color(0xFF5A0003),
              Color(0xFF140203),
              Color(0xFF08080C),
              Color(0xFF050508),
            ],
            stops: [0.0, 0.32, 0.60, 0.85, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),

                  // Brand Hero: Clean Logo Without Background (Enlarged)
                  SizedBox(
                    width: 130,
                    height: 130,
                    child: Image.asset(
                      'assets/logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(CupertinoIcons.game_controller_solid, color: Colors.white, size: 70),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'GodDataX iOS',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.6,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Form Section: Welcome Back + Charcoal Capsule + Red Pill Button
                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Sign in to continue',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white70,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Dark Charcoal Capsule Input Field
                  Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: const Color(0xFF22242D),
                      borderRadius: BorderRadius.circular(27),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Row(
                      children: [
                        const Icon(CupertinoIcons.key_fill, color: Colors.grey, size: 16),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _licenseCtrl,
                            textCapitalization: TextCapitalization.characters,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: 'Masukkan Lisensi',
                              hintStyle: TextStyle(color: Color(0xFF6B7085), fontSize: 15),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Error notice if any
                  if (auth.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0x22FF453A),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0x44FF453A)),
                      ),
                      child: Text(
                        auth.errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFFF453A),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Vibrant Red Pill Button "LOGIN"
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        auth.login(_licenseCtrl.text);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE50914),
                        elevation: 8,
                        shadowColor: const Color(0xFFE50914).withOpacity(0.4),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                      ),
                      child: const Text(
                        'LOGIN',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'GodDataX Private Access',
                    style: TextStyle(color: Colors.white38, fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 5. MAIN NAVIGATION SHELL
// ==========================================
class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    DashboardScreen(),
    StatusProfileScreen(),
    FeaturesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 8, bottom: 4),
              child: Center(child: DynamicIslandBanner()),
            ),
            Expanded(child: _screens[_currentIndex]),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(40, 0, 40, 14),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF0B0E14),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.7),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavPill(0, CupertinoIcons.house_fill, 'Home'),
              _buildNavPill(1, CupertinoIcons.person_crop_circle_fill, 'Profil'),
              _buildNavPill(2, CupertinoIcons.gear_alt_fill, 'Fitur'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavPill(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 16 : 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE50914) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFFFF1E27).withOpacity(0.45),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ==========================================
// 6. DASHBOARD SCREEN
// ==========================================
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'GodDataX iOS',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0x33FF1E27),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFF1E27)),
              ),
              child: const Text('OB55 ACTIVE', style: TextStyle(color: Color(0xFFFF5252), fontSize: 11, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Library Section: Compact Cybernetic HUD App Cards (Red Themed)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Library Game', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.grey)),
            GestureDetector(
              onTap: () => _showAddIPAModal(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF24070A),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFF1E27).withOpacity(0.5)),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFFFF1E27).withOpacity(0.2), blurRadius: 6),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.add, color: Color(0xFFFF1E27), size: 12),
                    SizedBox(width: 4),
                    Text('Tambah +', style: TextStyle(color: Color(0xFFFF6B6B), fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            _buildCyberneticCard('Free Fire', 'Tap to open the game', 'assets/ff_logo.jpg', () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Meluncurkan Free Fire via freefire://...')),
              );
            }),
            const SizedBox(width: 12),
            _buildCyberneticCard('Free Fire MAX', 'Tap to open the game', 'assets/ff_max_logo.jpg', () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Meluncurkan Free Fire MAX via freefiremax://...')),
              );
            }),
          ],
        ),
      ],
    );
  }

  void _showAddIPAModal(BuildContext context) {
    final searchCtrl = TextEditingController();
    final deviceApps = [
      {'name': 'Mobile Legends: Bang Bang', 'bundle': 'com.mobile.legends', 'scheme': 'mobilelegends://', 'badge': 'ML'},
      {'name': 'PUBG MOBILE', 'bundle': 'com.tencent.ig', 'scheme': 'pubgmobile://', 'badge': 'PUBG'},
      {'name': 'Call of Duty: Mobile', 'bundle': 'com.activision.callofduty', 'scheme': 'codm://', 'badge': 'CODM'},
      {'name': 'Roblox', 'bundle': 'com.roblox.robloxmobile', 'scheme': 'roblox://', 'badge': 'RBLX'},
      {'name': 'Genshin Impact', 'bundle': 'com.miHoYo.GenshinImpact', 'scheme': 'genshin://', 'badge': 'GI'},
      {'name': 'Honor of Kings', 'bundle': 'com.levelinfinite.sgameGlobal', 'scheme': 'hok://', 'badge': 'HOK'},
      {'name': 'Subway Surfers', 'bundle': 'com.kiloo.subwaysurfers', 'scheme': 'subwaysurfers://', 'badge': 'SUB'},
      {'name': 'Brawl Stars', 'bundle': 'com.supercell.brawlstars', 'scheme': 'brawlstars://', 'badge': 'BS'},
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0D0E12),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final query = searchCtrl.text.toLowerCase();
          final filtered = deviceApps.where((a) => a['name']!.toLowerCase().contains(query)).toList();

          return Container(
            height: MediaQuery.of(ctx).size.height * 0.72,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pilih Aplikasi / IPA di iPhone', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('Pilih aplikasi di HP Anda untuk ditambahkan ke GodDataX', style: TextStyle(color: Colors.grey, fontSize: 11)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(CupertinoIcons.xmark_circle_fill, color: Colors.grey),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: searchCtrl,
                  onChanged: (_) => setModalState(() {}),
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(CupertinoIcons.search, color: Colors.grey, size: 18),
                    hintText: 'Cari aplikasi atau game di iPhone...',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 13),
                    filled: true,
                    fillColor: const Color(0xFF171922),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Aplikasi Terdeteksi di Perangkat:', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    Text('${filtered.length} Game Tersedia', style: const TextStyle(color: Color(0xFF00E676), fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final app = filtered[i];
                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF161821),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withOpacity(0.06)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: const Color(0xFF24070A),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFFF1E27).withOpacity(0.4)),
                              ),
                              child: Center(
                                child: Text(app['badge']!, style: const TextStyle(color: Color(0xFFFF1E27), fontWeight: FontWeight.bold, fontSize: 11)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(app['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                                  Text(app['bundle']!, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFE50914),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () {
                                Navigator.pop(ctx);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Aplikasi ${app['name']} berhasil ditambahkan ke GodDataX iOS!')),
                                );
                              },
                              child: const Text('+ Tambah', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCyberneticCard(String title, String subtitle, String iconAsset, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF24070A), Color(0xFF110204)],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFF1E27).withOpacity(0.35)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.4),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Positioned(top: -3, left: -3, child: _CornerBracket(isTop: true, isLeft: true)),
              const Positioned(top: -3, right: -3, child: _CornerBracket(isTop: true, isLeft: false)),
              const Positioned(bottom: -3, left: -3, child: _CornerBracket(isTop: false, isLeft: true)),
              const Positioned(bottom: -3, right: -3, child: _CornerBracket(isTop: false, isLeft: false)),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFFF1E27), width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF1E27).withOpacity(0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          iconAsset,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(CupertinoIcons.flame_fill, color: Color(0xFFFF1E27), size: 28),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(color: Colors.white60, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameCard(String title, String bundle, IconData icon, VoidCallback onLaunch) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF121218),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFF1E27).withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E28),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFFFF1E27), size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(bundle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: onLaunch,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF1E27),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Launch', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 7. STATUS & PROFILE SCREEN
// ==========================================
class StatusProfileScreen extends StatelessWidget {
  const StatusProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // User Profile Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF121218),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFF1E27).withOpacity(0.25)),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1D26),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(CupertinoIcons.person_fill, color: Colors.grey, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(auth.deviceUserId, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0x3300FF66),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('AKTIF', style: TextStyle(color: Color(0xFF00FF66), fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('Lisensi: ${auth.currentLicense}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Text('Waktu Kedaluwarsa: ', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        Text(auth.countdownString, style: const TextStyle(color: Color(0xFFFF1E27), fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Settings Section
        const Text('Setelan Dasar', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF121218),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              const ListTile(
                leading: Icon(CupertinoIcons.globe, color: Color(0xFFFF1E27)),
                title: Text('Bahasa'),
                trailing: Text('Bahasa Indonesia', style: TextStyle(color: Colors.grey)),
              ),
              const Divider(height: 1, color: Colors.white10),
              ListTile(
                leading: const Icon(CupertinoIcons.device_phone_portrait, color: Color(0xFFFF1E27)),
                title: const Text('Device HWID'),
                trailing: Text(auth.hwid, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton(
            onPressed: () => auth.logout(),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFFF1E27)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Keluar Akun (Logout)', style: TextStyle(color: Color(0xFFFF1E27), fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// 8. FEATURES SCREEN (Touch Matrix & Inertia)
// ==========================================
class FeaturesScreen extends StatefulWidget {
  const FeaturesScreen({super.key});

  @override
  State<FeaturesScreen> createState() => _FeaturesScreenState();
}

class _FeaturesScreenState extends State<FeaturesScreen> {
  double _axisX = 1.85;
  double _axisY = 2.40;
  bool _dragInertia = true;
  bool _touchSampling = true;
  bool _thermalGuard = true;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text('Sensitivitas Sumbu X & Y', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 12),

        // Touch Matrix Sliders
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF121218),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFFF1E27).withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sumbu X (Horizontal)', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  Text('${_axisX.toStringAsFixed(2)}x', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF1E27))),
                ],
              ),
              Slider(
                value: _axisX,
                min: 1.0,
                max: 3.0,
                activeColor: const Color(0xFFFF1E27),
                onChanged: (val) => setState(() => _axisX = val),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Sumbu Y (Drag Shot Headshot)', style: TextStyle(fontSize: 13, color: Colors.grey)),
                  Text('${_axisY.toStringAsFixed(2)}x', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF1E27))),
                ],
              ),
              Slider(
                value: _axisY,
                min: 1.0,
                max: 3.0,
                activeColor: const Color(0xFFFF1E27),
                onChanged: (val) => setState(() => _axisY = val),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        const Text('Fitur Optimasi Sistem', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 12),

        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF121218),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('GDX Drag Inertia', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('Kalibrasi inersia sentuh agar drag licin & anti-kesat', style: TextStyle(fontSize: 11, color: Colors.grey)),
                activeColor: const Color(0xFFFF1E27),
                value: _dragInertia,
                onChanged: (v) => setState(() => _dragInertia = v),
              ),
              const Divider(height: 1, color: Colors.white10),
              SwitchListTile(
                title: const Text('Touch Sampling Boost', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('Tingkatkan polling rate respons digitizer iPhone', style: TextStyle(fontSize: 11, color: Colors.grey)),
                activeColor: const Color(0xFFFF1E27),
                value: _touchSampling,
                onChanged: (v) => setState(() => _touchSampling = v),
              ),
              const Divider(height: 1, color: Colors.white10),
              SwitchListTile(
                title: const Text('Thermal Guard & Anti-Panas', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: const Text('Cegah penurunan FPS saat bermain lama', style: TextStyle(fontSize: 11, color: Colors.grey)),
                activeColor: const Color(0xFFFF1E27),
                value: _thermalGuard,
                onChanged: (v) => setState(() => _thermalGuard = v),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}

class _CornerBracket extends StatelessWidget {
  final bool isTop;
  final bool isLeft;
  const _CornerBracket({required this.isTop, required this.isLeft});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: 14,
      child: CustomPaint(
        painter: _CornerBracketPainter(isTop: isTop, isLeft: isLeft),
      ),
    );
  }
}

class _CornerBracketPainter extends CustomPainter {
  final bool isTop;
  final bool isLeft;
  _CornerBracketPainter({required this.isTop, required this.isLeft});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFF1E27)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;

    final path = Path();
    if (isTop && isLeft) {
      path.moveTo(0, size.height);
      path.lineTo(0, 0);
      path.lineTo(size.width, 0);
    } else if (isTop && !isLeft) {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width, size.height);
    } else if (!isTop && isLeft) {
      path.moveTo(0, 0);
      path.lineTo(0, size.height);
      path.lineTo(size.width, size.height);
    } else {
      path.moveTo(0, size.height);
      path.lineTo(size.width, size.height);
      path.lineTo(size.width, 0);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
