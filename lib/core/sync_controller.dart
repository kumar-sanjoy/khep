import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'ledger_controller.dart';

enum SyncStatus { signedOut, idle, syncing, synced, error }

class SyncController extends ChangeNotifier {
  final LedgerController ledger;
  final FirebaseAuth? _auth;
  final FirebaseFirestore? _firestore;
  final GoogleSignIn? _googleSignIn;

  StreamSubscription<User?>? _authSubscription;
  Timer? _timer;
  User? _user;
  SyncStatus _status = SyncStatus.signedOut;
  String? _error;
  bool _syncing = false;
  bool _signingIn = false;

  SyncController({
    required this.ledger,
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth,
        _firestore = firestore,
        _googleSignIn = googleSignIn;

  bool get isAvailable =>
      _auth != null && _firestore != null && _googleSignIn != null;
  bool get isSignedIn => _user != null;
  bool get isSyncing => _syncing;
  bool get isSigningIn => _signingIn;
  User? get user => _user;
  SyncStatus get status => _status;
  String? get error => _error;
  DateTime? get lastSyncedAt => ledger.lastSyncedAt;
  int get intervalMinutes => ledger.syncIntervalMinutes;

  String? get displayName =>
      (_user?.displayName?.trim().isNotEmpty ?? false)
          ? _user!.displayName!.trim()
          : _user?.email?.split('@').first;

  String? get email => _user?.email;
  String? get photoUrl => _user?.photoURL;

  void init() {
    if (!isAvailable) return;
    _authSubscription = _auth!.authStateChanges().listen(_onAuthChanged);
  }

  void _onAuthChanged(User? user) {
    _user = user;
    if (user == null) {
      _timer?.cancel();
      _timer = null;
      _status = SyncStatus.signedOut;
      _error = null;
      notifyListeners();
      return;
    }
    _status = SyncStatus.idle;
    _error = null;
    notifyListeners();
    _scheduleTimer();
    // Sync right away after signing in / app launch.
    syncNow();
  }

  void _scheduleTimer() {
    _timer?.cancel();
    _timer = null;
    if (!isSignedIn) return;
    final minutes = ledger.syncIntervalMinutes;
    _timer = Timer.periodic(
      Duration(minutes: minutes),
      (_) => syncNow(),
    );
  }

  void setIntervalMinutes(int minutes) {
    if (minutes < 1) return;
    ledger.setSyncIntervalMinutes(minutes);
    _scheduleTimer();
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    if (!isAvailable || _signingIn) return;
    _signingIn = true;
    _error = null;
    notifyListeners();
    try {
      final googleUser = await _googleSignIn!.signIn();
      if (googleUser == null) return; // user cancelled
      final authentication = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: authentication.idToken,
        accessToken: authentication.accessToken,
      );
      await _auth!.signInWithCredential(credential);
    } catch (e) {
      _error = _friendlyError(e);
      _status = SyncStatus.error;
      rethrow;
    } finally {
      _signingIn = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    if (!isAvailable) return;
    _timer?.cancel();
    _timer = null;
    try {
      await _googleSignIn!.signOut();
    } catch (_) {
      // Ignore Google sign-out errors; still sign out of Firebase.
    }
    await _auth!.signOut();
  }

  Future<void> syncNow() async {
    if (!isAvailable) return;
    final user = _auth!.currentUser;
    if (user == null) return;
    if (_syncing) return;

    _syncing = true;
    _status = SyncStatus.syncing;
    _error = null;
    notifyListeners();

    try {
      final uid = user.uid;
      final local = ledger.exportSyncSnapshot();
      final remote = await _pullRemote(uid);
      final merged = _merge(local, remote, pushes: _pendingWrites);
      await _pushWrites(uid, _pendingWrites);
      _pendingWrites.clear();
      ledger.applySyncSnapshot(merged);
      final now = DateTime.now();
      ledger.markSynced(now);
      _status = SyncStatus.synced;
      _error = null;
    } catch (e) {
      _pendingWrites.clear();
      _error = _friendlyError(e);
      _status = SyncStatus.error;
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  final List<_PendingWrite> _pendingWrites = [];

  Future<Map<String, dynamic>> _pullRemote(String uid) async {
    final base = _firestore!.collection('users').doc(uid);
    final results = await Future.wait([
      base.collection('students').get(),
      base.collection('classes').get(),
      base.collection('payments').get(),
      base.collection('cycles').get(),
      base.collection('meta').doc('settings').get(),
    ]);

    Map<String, dynamic> docsToMap(QuerySnapshot<Map<String, dynamic>> snap) => {
          for (final doc in snap.docs) doc.id: doc.data(),
        };

    return {
      'students': docsToMap(results[0] as QuerySnapshot<Map<String, dynamic>>),
      'classes': docsToMap(results[1] as QuerySnapshot<Map<String, dynamic>>),
      'payments': docsToMap(results[2] as QuerySnapshot<Map<String, dynamic>>),
      'cycles': docsToMap(results[3] as QuerySnapshot<Map<String, dynamic>>),
      'settings': (results[4] as DocumentSnapshot<Map<String, dynamic>>).data(),
    };
  }

  Map<String, dynamic> _merge(
    Map<String, dynamic> local,
    Map<String, dynamic> remote, {
    required List<_PendingWrite> pushes,
  }) {
    pushes.clear();
    final merged = <String, dynamic>{};

    for (final collection in const [
      'students',
      'classes',
      'payments',
      'cycles',
    ]) {
      final localCol = _asMap(local[collection]);
      final remoteCol = _asMap(remote[collection]);
      final mergedCol = <String, dynamic>{};
      final ids = {...localCol.keys, ...remoteCol.keys};

      for (final id in ids) {
        final localDoc = localCol[id] is Map
            ? _stringMap(localCol[id] as Map)
            : null;
        final remoteDoc = remoteCol[id] is Map
            ? _stringMap(remoteCol[id] as Map)
            : null;

        if (localDoc != null &&
            (remoteDoc == null ||
                _compareUpdatedAt(localDoc, remoteDoc) >= 0)) {
          mergedCol[id] = localDoc;
          if (remoteDoc == null || !_deepEquals(localDoc, remoteDoc)) {
            pushes.add(_PendingWrite(collection, id, localDoc));
          }
        } else if (remoteDoc != null) {
          mergedCol[id] = remoteDoc;
        }
      }
      merged[collection] = mergedCol;
    }

    final localSettings = local['settings'] is Map
        ? _stringMap(local['settings'] as Map)
        : <String, dynamic>{};
    final remoteSettings = remote['settings'] is Map
        ? _stringMap(remote['settings'] as Map)
        : null;

    if (remoteSettings == null ||
        _compareUpdatedAt(localSettings, remoteSettings) >= 0) {
      merged['settings'] = localSettings;
      if (remoteSettings == null ||
          !_deepEquals(localSettings, remoteSettings)) {
        pushes.add(_PendingWrite('meta', 'settings', localSettings));
      }
    } else {
      merged['settings'] = remoteSettings;
    }

    return merged;
  }

  Future<void> _pushWrites(String uid, List<_PendingWrite> writes) async {
    if (writes.isEmpty) return;
    final firestore = _firestore!;
    final base = firestore.collection('users').doc(uid);
    const chunkSize = 400;
    for (var i = 0; i < writes.length; i += chunkSize) {
      final chunk = writes.skip(i).take(chunkSize);
      final batch = firestore.batch();
      for (final w in chunk) {
        batch.set(base.collection(w.collection).doc(w.id), w.data);
      }
      await batch.commit();
    }
  }

  DateTime _updatedAt(Map<String, dynamic> doc) {
    final raw = doc['updatedAt'];
    if (raw is String) {
      return DateTime.tryParse(raw)?.toUtc() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    }
    // Fall back to createdAt/date/startDate for old backups without updatedAt.
    for (final key in const ['createdAt', 'date', 'startDate']) {
      final value = doc[key];
      if (value is String) {
        final parsed = DateTime.tryParse(value)?.toUtc();
        if (parsed != null) return parsed;
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
  }

  int _compareUpdatedAt(
    Map<String, dynamic> a,
    Map<String, dynamic> b,
  ) =>
      _updatedAt(a).compareTo(_updatedAt(b));

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return _stringMap(value);
    return <String, dynamic>{};
  }

  Map<String, dynamic> _stringMap(Map value) =>
      value.map((k, v) => MapEntry(k.toString(), v));

  bool _deepEquals(dynamic a, dynamic b) {
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final key in a.keys) {
        if (!b.containsKey(key)) return false;
        if (!_deepEquals(a[key], b[key])) return false;
      }
      return true;
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!_deepEquals(a[i], b[i])) return false;
      }
      return true;
    }
    return a == b;
  }

  String _friendlyError(Object error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Permission denied. Check Firestore security rules.';
        case 'unavailable':
          return 'Offline. Will sync when connection returns.';
        case 'network-request-failed':
          return 'Network unavailable. Will retry later.';
        case 'unauthenticated':
          return 'Session expired. Please sign in again.';
        default:
          return error.message ?? error.code;
      }
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}

class _PendingWrite {
  final String collection;
  final String id;
  final Map<String, dynamic> data;

  _PendingWrite(this.collection, this.id, this.data);
}
