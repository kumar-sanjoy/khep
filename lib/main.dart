import 'package:flutter/material.dart';
import 'core/ledger_controller.dart';
import 'core/ledger_scope.dart';
import 'pages/history_reports_page.dart';
import 'pages/home_page.dart';
import 'pages/settings_page.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TuitionLedgerApp());
}

class TuitionLedgerApp extends StatefulWidget {
  final LedgerController? controller;

  const TuitionLedgerApp({super.key, this.controller});

  @override
  State<TuitionLedgerApp> createState() => _TuitionLedgerAppState();
}

class _TuitionLedgerAppState extends State<TuitionLedgerApp> {
  late final LedgerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? LedgerController();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LedgerScope(
      controller: _controller,
      child: MaterialApp(
        title: 'Tuition Ledger',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const MainShell(),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onOpenSettings: () => setState(() => _currentIndex = 2)),
      const HistoryReportsPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textSecondary,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.access_time),
            activeIcon: Icon(Icons.access_time_filled),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
