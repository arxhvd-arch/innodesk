// Staff portal integration (innodesk/web, /api/v1):
//  - Support edition: staff sign-in, and session reporting from the session windows.
//  - Quick Support: asks the portal whether an incoming request comes from signed-in staff, and
//    accepts the answer only if its Ed25519 signature checks out against the key compiled into
//    the core (INNODESK_VERIFY_KEY, checked in Rust by `innodesk_verify_signature`).
//
// Nothing here sends screen, clipboard, file or password data. Session reports carry IDs, mode,
// timestamps and the connection type only.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../models/model.dart';
import '../models/platform_model.dart';
import 'inno_live.dart';
import 'inno_widgets.dart' show InnoVerifyState;

const _kTokenKey = 'innodesk-staff-token';
const _kProfileKey = 'innodesk-staff-profile';
const _kTimeout = Duration(seconds: 12);

String _digits(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

Uri? _api(String path) {
  final base = InnoInfo.portalUrl.trim().replaceAll(RegExp(r'/+$'), '');
  if (base.isEmpty || !base.startsWith('https://') && !kDebugMode) return null;
  return Uri.parse('$base/api/v1/$path');
}

/// A signed-in staff member (from the portal; shown in the Support app).
class InnoStaff {
  final String name;
  final String email;
  final String role;
  const InnoStaff(
      {required this.name, required this.email, required this.role});

  factory InnoStaff.fromJson(Map<String, dynamic> j) => InnoStaff(
        name: (j['name'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        role: (j['role_label'] ?? j['role'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() =>
      {'name': name, 'email': email, 'role_label': role};
}

/// Result of a sign-in attempt. [needsCode] asks the UI for the authenticator code.
class InnoSignInResult {
  final bool ok;
  final bool needsCode;
  final String? message;
  const InnoSignInResult.success()
      : ok = true,
        needsCode = false,
        message = null;
  const InnoSignInResult.failure(this.message, {this.needsCode = false})
      : ok = false;
}

/// Staff account for the Support edition. The API token is kept in the local config of this
/// Windows account (like other InnoDesk settings); staff can revoke it from the portal.
class InnoAccount {
  static final ValueNotifier<InnoStaff?> current = ValueNotifier(_load());

  static bool get available =>
      !InnoInfo.isQuickSupport && InnoInfo.portalUrl.isNotEmpty;
  static String get _token => bind.mainGetLocalOption(key: _kTokenKey);
  static bool get signedIn => _token.isNotEmpty;

  static InnoStaff? _load() {
    try {
      if (bind.mainGetLocalOption(key: _kTokenKey).isEmpty) return null;
      final raw = bind.mainGetLocalOption(key: _kProfileKey);
      if (raw.isEmpty) return null;
      return InnoStaff.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (_token.isNotEmpty) 'Authorization': 'Bearer $_token',
      };

  static Future<InnoSignInResult> signIn(
      String email, String password, String code) async {
    final url = _api('auth/login');
    if (url == null) {
      return const InnoSignInResult.failure(
          'This build has no staff portal configured.');
    }
    try {
      final r = await http
          .post(url,
              headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json'
              },
              body: jsonEncode({
                'email': email.trim(),
                'password': password,
                if (code.trim().isNotEmpty) 'code': code.trim(),
                'device_name':
                    'InnoDesk Support on ${InnoInfo.deviceName}'.trim(),
              }))
          .timeout(_kTimeout);
      final j = _json(r.body);
      if (r.statusCode == 200 && j['token'] is String) {
        final staff =
            InnoStaff.fromJson((j['user'] ?? {}) as Map<String, dynamic>);
        bind.mainSetLocalOption(key: _kTokenKey, value: j['token'] as String);
        bind.mainSetLocalOption(
            key: _kProfileKey, value: jsonEncode(staff.toJson()));
        current.value = staff;
        return const InnoSignInResult.success();
      }
      if (r.statusCode == 429) {
        return const InnoSignInResult.failure(
            'Too many attempts. Wait a minute and try again.');
      }
      return InnoSignInResult.failure(
          (j['message'] ?? 'Sign-in failed (${r.statusCode}).').toString(),
          needsCode:
              j['code'] == 'code_required' || j['code'] == 'invalid_code');
    } on TimeoutException {
      return const InnoSignInResult.failure(
          'The InnoDesk portal did not answer. Check the internet connection.');
    } catch (_) {
      return const InnoSignInResult.failure(
          'Could not reach the InnoDesk portal. Check the internet connection.');
    }
  }

  static Future<void> signOut() async {
    final url = _api('auth/logout');
    if (url != null && signedIn) {
      try {
        await http.post(url, headers: _headers).timeout(_kTimeout);
      } catch (_) {}
    }
    _clear();
  }

  static void _clear() {
    bind.mainSetLocalOption(key: _kTokenKey, value: '');
    bind.mainSetLocalOption(key: _kProfileKey, value: '');
    current.value = null;
  }

  /// Refreshes the profile; signs out locally when the portal rejects the token (expired,
  /// revoked or account disabled). Network errors keep the current state.
  static Future<void> refresh() async {
    final url = _api('auth/profile');
    if (url == null || !signedIn) return;
    try {
      final r = await http.get(url, headers: _headers).timeout(_kTimeout);
      if (r.statusCode == 401 || r.statusCode == 403) {
        _clear();
      } else if (r.statusCode == 200) {
        final staff = InnoStaff.fromJson(
            (_json(r.body)['user'] ?? {}) as Map<String, dynamic>);
        bind.mainSetLocalOption(
            key: _kProfileKey, value: jsonEncode(staff.toJson()));
        current.value = staff;
      }
    } catch (_) {}
  }

  static Future<bool> postEvent(Map<String, dynamic> event) async {
    final url = _api('sessions/events');
    if (url == null || !signedIn) return false;
    try {
      final r = await http
          .post(url, headers: _headers, body: jsonEncode(event))
          .timeout(_kTimeout);
      if (r.statusCode == 401) _clear();
      return r.statusCode == 200;
    } catch (_) {
      return false;
    }
  }
}

Map<String, dynamic> _json(String body) {
  try {
    final v = jsonDecode(body);
    return v is Map<String, dynamic> ? v : {};
  } catch (_) {
    return {};
  }
}

/// Reports one outgoing session (Support edition) to the portal: started, connected, heartbeats
/// and ended. The "started" report is also what lets the customer's Quick Support show this
/// technician as verified, so it is sent as soon as the session window opens.
class InnoSessionReporter {
  final String peerId;
  final String mode; // control | view | file
  final FFI ffi;
  final String _sessionId = const Uuid().v4();
  bool _connected = false;
  bool _ended = false;
  Timer? _poll;
  Timer? _heartbeat;

  InnoSessionReporter._(this.peerId, this.mode, this.ffi);

  static InnoSessionReporter? start(String peerId, String mode, FFI ffi) {
    if (!InnoAccount.available || !InnoAccount.signedIn) return null;
    final r = InnoSessionReporter._(_digits(peerId), mode, ffi);
    if (r.peerId.isEmpty) return null;
    r._send('started');
    r._poll = Timer.periodic(const Duration(seconds: 1), (_) => r._check());
    return r;
  }

  void _check() {
    if (_connected || _ended) return;
    if (ffi.ffiModel.pi.isSet.value) {
      _connected = true;
      _poll?.cancel();
      final direct = ffi.ffiModel.direct;
      _send('connected',
          connection:
              direct == null ? 'unknown' : (direct ? 'direct' : 'relay'));
      _heartbeat = Timer.periodic(
          const Duration(seconds: 60), (_) => _send('heartbeat'));
    }
  }

  /// Called when the session window closes the session.
  void end() {
    if (_ended) return;
    _ended = true;
    _poll?.cancel();
    _heartbeat?.cancel();
    _send('ended', outcome: _connected ? null : 'cancelled');
  }

  /// The window was moved to another window without closing the session: stop reporting here.
  void detach() {
    _ended = true;
    _poll?.cancel();
    _heartbeat?.cancel();
  }

  Future<void> _send(String type, {String? connection, String? outcome}) async {
    String myId = '';
    try {
      myId = _digits(await bind.mainGetMyId());
    } catch (_) {}
    await InnoAccount.postEvent({
      'event_id': const Uuid().v4(),
      'session_id': _sessionId,
      'type': type,
      'occurred_at': DateTime.now().toUtc().toIso8601String(),
      'peer_id': peerId,
      'mode': mode,
      if (connection != null) 'connection': connection,
      if (outcome != null) 'outcome': outcome,
      'client_version': InnoInfo.version,
      'device_name': InnoInfo.deviceName,
      if (myId.isNotEmpty) 'technician_peer_id': myId,
    });
  }
}

class InnoVerification {
  final InnoVerifyState state;
  final String name;
  final String role;
  final String company;
  const InnoVerification(this.state,
      {this.name = '', this.role = '', this.company = ''});
}

/// Quick Support: is this incoming request from signed-in Innobrains staff?
class InnoVerifier {
  /// Polls for a few seconds, because the technician's app reports the session at about the
  /// same time as the request arrives.
  static Stream<InnoVerification> watch(String technicianPeerId) async* {
    final url = _api('verify');
    if (url == null || !InnoInfo.verifyConfigured) {
      yield const InnoVerification(InnoVerifyState.unavailable);
      return;
    }
    final tech = _digits(technicianPeerId);
    String me = '';
    try {
      me = _digits(await bind.mainGetMyId());
    } catch (_) {}
    if (tech.isEmpty || me.isEmpty) {
      yield const InnoVerification(InnoVerifyState.notVerified);
      return;
    }
    yield const InnoVerification(InnoVerifyState.checking);
    var reached = false;
    for (var attempt = 0; attempt < 6; attempt++) {
      if (attempt > 0) await Future.delayed(const Duration(seconds: 2));
      try {
        final r = await http
            .post(url,
                headers: {
                  'Accept': 'application/json',
                  'Content-Type': 'application/json'
                },
                body: jsonEncode(
                    {'customer_peer_id': me, 'technician_peer_id': tech}))
            .timeout(_kTimeout);
        if (r.statusCode != 200) continue;
        reached = true;
        final j = _json(r.body);
        if (j['verified'] != true) continue;
        final v = _check(j, me, tech);
        if (v != null) {
          yield v;
          return;
        }
      } catch (_) {}
    }
    yield InnoVerification(
        reached ? InnoVerifyState.notVerified : InnoVerifyState.unavailable);
  }

  static InnoVerification? _check(
      Map<String, dynamic> j, String me, String tech) {
    final payload = j['payload'];
    final sig = j['signature'];
    if (payload is! String || sig is! String) return null;
    if (!bind.innodeskVerifySignature(payload: payload, signature: sig)) {
      return null;
    }
    final p = _json(payload);
    if (p['v'] != 1 ||
        p['customer']?.toString() != me ||
        p['technician_peer']?.toString() != tech) {
      return null;
    }
    // Generous clock tolerance: a customer PC with a wrong clock should not break verification,
    // but an old answer must not be reusable for long.
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final iat = (p['iat'] as num?)?.toInt() ?? 0;
    final exp = (p['exp'] as num?)?.toInt() ?? 0;
    if (now > exp + 900 || now < iat - 900) return null;
    return InnoVerification(InnoVerifyState.verified,
        name: (p['name'] ?? '').toString(),
        role: (p['role'] ?? '').toString(),
        company: (p['company'] ?? '').toString());
  }
}
