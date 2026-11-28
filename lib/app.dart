import 'package:flutter/material.dart';
import 'features/auth_kyc/otp_login_screen.dart';
import 'features/wallet/home_dashboard_screen.dart';
import 'features/qr_pay/sbp_qr_scanner_screen.dart';
import 'features/remittance/send_home_screen.dart';
import 'features/wallet/load_inr_screen.dart';
import 'features/mir_card/mir_card_screen.dart';

class DostPayApp extends StatelessWidget {
  const DostPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF0A0F1E);
    const surface = Color(0xFF131B31);
    const primary = Color(0xFF5B6BFF);

    return MaterialApp(
      title: 'DostPay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          primary: primary,
          secondary: Color(0xFF10B981),
          surface: surface,
        ),
        cardTheme: CardTheme(
          color: surface,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF232E4D)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: surface,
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
            borderSide: const BorderSide(color: primary, width: 1.5),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: const Color(0xFF0F1629),
          indicatorColor: primary.withOpacity(0.22),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return TextStyle(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? Colors.white : const Color(0xFF8B98B8),
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final selected = states.contains(WidgetState.selected);
            return IconThemeData(
              color: selected ? const Color(0xFF8C9AFF) : const Color(0xFF8B98B8),
            );
          }),
        ),
      ),
      home: const MainShell(),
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
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_rounded),
            label: 'Scan QR',
          ),
          NavigationDestination(
            icon: Icon(Icons.send_outlined),
            selectedIcon: Icon(Icons.send_rounded),
            label: 'Send',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline_rounded),
            selectedIcon: Icon(Icons.add_circle_rounded),
            label: 'Load INR',
          ),
          NavigationDestination(
            icon: Icon(Icons.credit_card_outlined),
            selectedIcon: Icon(Icons.credit_card_rounded),
            label: 'Mir Card',
          ),
        ],
      ),
    );
  }
}
