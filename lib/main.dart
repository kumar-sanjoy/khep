import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path_provider/path_provider.dart';

import 'core/ledger_controller.dart';
import 'core/ledger_scope.dart';
import 'core/sync_controller.dart';
import 'core/sync_scope.dart';
import 'pages/history_reports_page.dart';
import 'pages/home_page.dart';
import 'pages/settings_page.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? storagePath;
  try {
    final dir = await getApplicationSupportDirectory();
    storagePath = '${dir.path}/ledger.json';
  } catch (_) {
    // Fall back to in-memory storage if the path is unavailable.
  }

  final controller = LedgerController(
    storagePath: storagePath,
    seedIfEmpty: false,
  );

  SyncController sync;
  try {
    await Firebase.initializeApp();
    sync = SyncController(
      ledger: controller,
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
      googleSignIn: GoogleSignIn(scopes: const ['email']),
    );
    sync.init();
  } catch (_) {
    // Keep the app usable offline if Firebase is not configured yet.
    sync = SyncController(ledger: controller);
  }

  runApp(TuitionLedgerApp(controller: controller, syncController: sync));
}

class TuitionLedgerApp extends StatefulWidget {
  final LedgerController? controller;
  final SyncController? syncController;

  const TuitionLedgerApp({
    super.key,
    this.controller,
    this.syncController,
  });

  @override
  State<TuitionLedgerApp> createState() => _TuitionLedgerAppState();
}

class _TuitionLedgerAppState extends State<TuitionLedgerApp> {
  late final LedgerController _controller;
  late final SyncController _syncController;
  late final bool _ownsSync;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? LedgerController();
    _ownsSync = widget.syncController == null;
    _syncController =
        widget.syncController ?? SyncController(ledger: _controller);
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    if (_ownsSync) {
      _syncController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SyncScope(
      controller: _syncController,
      child: LedgerScope(
        controller: _controller,
        child: MaterialApp(
          title: 'khep',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const MainShell(),
        ),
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
