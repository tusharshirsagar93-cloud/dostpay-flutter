import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/state/app_state.dart';
import 'features/auth_kyc/otp_login_screen.dart';
import 'features/wallet/home_dashboard_screen.dart';
import 'features/qr_pay/sbp_qr_scanner_screen.dart';
import 'features/remittance/send_home_screen.dart';
import 'features/wallet/load_inr_screen.dart';
import 'features/mir_card/mir_card_screen.dart';

class DostPayApp extends ConsumerWidget {
  const DostPayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = ref.watch(dostPayProvider);
    final isDark = st.isDarkMode;
    const primary = Color(0xFF2563EB);

    final lightTheme = ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: const Color(0xFFF4F7FC),
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: Color(0xFF059669),
        surface: Colors.white,
        onSurface: Color(0xFF0F172A),
      ),
      cardColor: Colors.white,
      dividerColor: const Color(0xFFE2E8F0),
      cardTheme: CardTheme(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primary, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: primary.withOpacity(0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primary : const Color(0xFF64748B),
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : const Color(0xFF64748B),
          );
        }),
      ),
    );

    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A0F1E),
      useMaterial3: true,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF5B6BFF),
        secondary: Color(0xFF10B981),
        surface: Color(0xFF131B31),
      ),
      cardColor: const Color(0xFF131B31),
      dividerColor: const Color(0xFF232E4D),
      cardTheme: CardTheme(
        color: const Color(0xFF131B31),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF232E4D)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF131B31),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF232E4D)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF232E4D)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF5B6BFF), width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF0F1629),
        indicatorColor: const Color(0xFF5B6BFF).withOpacity(0.22),
      ),
    );

    return MaterialApp(
      title: 'DostPay',
      debugShowCheckedModeBanner: false,
      theme: isDark ? darkTheme : lightTheme,
      home: !st.isReady ? const Scaffold(body: Center(child: CircularProgressIndicator())) : (st.isLoggedIn ? const MainShell() : const OtpLoginScreen()),
      routes: {
        '/login': (_) => const OtpLoginScreen(),
      },
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeDashboardScreen(onNavigate: (i) => setState(() => _index = i)),
      SbpQrScannerScreen(onDone: () => setState(() => _index = 0)),
      SendHomeScreen(onDone: () => setState(() => _index = 0)),
      LoadInrScreen(onDone: () => setState(() => _index = 0)),
      const MirCardScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: screens[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.qr_code_scanner_rounded), label: 'Scan QR'),
          NavigationDestination(icon: Icon(Icons.send_outlined), selectedIcon: Icon(Icons.send_rounded), label: 'Send'),
          NavigationDestination(icon: Icon(Icons.add_circle_outline_rounded), selectedIcon: Icon(Icons.add_circle_rounded), label: 'Load INR'),
          NavigationDestination(icon: Icon(Icons.credit_card_outlined), selectedIcon: Icon(Icons.credit_card_rounded), label: 'Mir Card'),
        ],
      ),
    );
  }
}
