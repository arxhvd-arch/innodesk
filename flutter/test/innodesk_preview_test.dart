// Design previews of InnoDesk screens, rendered from the real view widgets with SAMPLE data.
// They are review images, not tests of behaviour, and contain no live connection data.
//
//   flutter test test/innodesk_preview_test.dart --update-goldens
//
// Output: test/goldens/innodesk/*.png. Windows only (loads Segoe UI from C:\Windows\Fonts so the
// text renders as it will in the app instead of the test font).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/innodesk/inno_account_views.dart';
import 'package:flutter_hbb/innodesk/inno_cm_views.dart';
import 'package:flutter_hbb/innodesk/inno_motion.dart';
import 'package:flutter_hbb/innodesk/inno_theme.dart';
import 'package:flutter_hbb/innodesk/inno_views.dart';
import 'package:flutter_hbb/innodesk/inno_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Segoe UI');
  for (final f in ['segoeui.ttf', 'seguisb.ttf', 'segoeuib.ttf']) {
    final file = File('C:/Windows/Fonts/$f');
    if (file.existsSync()) {
      final bytes = file.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
  }
  await loader.load();
  // InnoDesk type (bundled app fonts).
  for (final (family, weights) in [
    ('Inter', [400, 500, 600, 700]),
  ]) {
    final f = FontLoader(family);
    for (final w in weights) {
      f.addFont(rootBundle.load('assets/innodesk/fonts/$family-$w.ttf'));
    }
    await f.load();
  }
  // Lucide icon font (package asset).
  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide');
  lucide.addFont(rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'));
  await lucide.load();
}

ThemeData _theme(bool dark) => dark
    ? innoApplyDark(ThemeData(brightness: Brightness.dark, useMaterial3: false))
    : innoApplyLight(ThemeData(brightness: Brightness.light, useMaterial3: false));

Future<void> _shot(WidgetTester tester, String name, Size size, bool dark,
    Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  final key = GlobalKey();
  // flutter_test draws shadows flat by default; render them as the app does (restored below).
  debugDisableShadows = false;
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: _theme(dark),
    home: RepaintBoundary(
      key: key,
      child: Scaffold(body: child),
    ),
  ));
  // SVGs decode asynchronously.
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 400)));
  await tester.pumpAndSettle();
  await tester.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
  await tester.pump();
  await expectLater(find.byKey(key),
      matchesGoldenFile('goldens/innodesk/$name-${dark ? 'dark' : 'light'}.png'));
  debugDisableShadows = true;
}

/// Sample tiles (the app fills these from the core's recent peers).
class _SamplePeers extends StatelessWidget {
  const _SamplePeers();
  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Al-Noor Pharmacy', '418 552 903', 'Windows', true),
      ('Green Valley Agro Store', '207 113 648', 'Windows', true),
      ('City Books, Mall Road', '951 330 274', 'Windows', false),
      ('Bright Future School', '663 018 427', 'Windows', false),
      ('MartPOS - Branch 2', '372 940 115', 'Windows', true),
      ('Al-Shifa Clinic', '584 207 339', 'Windows', false),
    ];
    return InnoPeerGrid(
      tiles: rows
          .map((r) => InnoPeerTile(
                name: r.$1,
                id: r.$2,
                platform: r.$3,
                online: r.$4,
                onSelect: () {},
                onConnect: () {},
              ))
          .toList(),
    );
  }
}

class _SampleIdField extends StatelessWidget {
  const _SampleIdField();
  @override
  Widget build(BuildContext context) => TextField(
        controller: TextEditingController(text: '418 552 903'),
        style: innoIdFieldStyle(context),
        decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 2, vertical: 9)),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);
  // Freeze endless animations (aurora, pulses) so previews are stable.
  InnoMotion.ambient = false;

  for (final dark in [false, true]) {
    testWidgets('support home ${dark ? 'dark' : 'light'}', (tester) async {
      await _shot(
        tester,
        'support-home',
        const Size(1000, 660),
        dark,
        InnoSupportShell(
          selected: InnoNavTarget.home,
          onNavigate: (_) {},
          version: '1.0.0',
          account: InnoAccountCard(
              name: 'Ali Raza',
              role: 'Technician',
              version: '1.0.0',
              onSignIn: () {},
              onSignOut: () {}),
          child: InnoSupportHomeView(
            deviceCard: InnoDeviceCard(
              id: '736 204 159',
              deviceName: 'SUPPORT-DESK-04',
              state: InnoConnState.ready,
              approvalRequired: true,
              onCopyId: () {},
            ),
            connectCard: InnoConnectCard(
              idField: const _SampleIdField(),
              mode: InnoConnectMode.control,
              onModeChanged: (_) {},
              onConnect: () {},
            ),
            peers: const _SamplePeers(),
          ),
        ),
      );
    });

    testWidgets('quick support ${dark ? 'dark' : 'light'}', (tester) async {
      await _shot(
        tester,
        'quick-support',
        const Size(380, 640),
        dark,
        Align(
          alignment: Alignment.topCenter,
          child: InnoQuickSupportView(
            id: '418 552 903',
            state: InnoConnState.ready,
            onCopyId: () {},
            version: '1.0.0',
            // Innobrains' official support number (INNODESK_SUPPORT_* repository variables).
            phone: '0312 6525394',
            onCall: () {},
            onWhatsApp: () {},
            onQuit: () {},
          ),
        ),
      );
    });
  }

  for (final (dark, verify, name) in [
    (false, InnoVerifyState.notVerified, 'incoming-request'),
    (true, InnoVerifyState.notVerified, 'incoming-request'),
    (false, InnoVerifyState.verified, 'incoming-request-verified'),
    (true, InnoVerifyState.verified, 'incoming-request-verified'),
    (false, InnoVerifyState.checking, 'incoming-request-checking'),
  ]) {
    testWidgets('$name ${dark ? 'dark' : 'light'}', (tester) async {
      await _shot(
        tester,
        name,
        const Size(380, 600),
        dark,
        InnoIncomingRequestView(
          verify: verify,
          verifiedName: 'Ali Raza',
          verifiedRole: 'Technician',
          requesterName: 'ali-pc',
          requesterId: '736 204 159',
          accessType: 'Remote control',
          receivedAt: '2:41 PM',
          secondsLeft: 47,
          canModifyPermissions: true,
          onToggle: (_, __) {},
          canAccept: true,
          onAccept: () {},
          onReject: () {},
          permissions: const [
            InnoPermission('keyboard', 'mouse', 'Control mouse and keyboard',
                'Off means view only', true),
            InnoPermission('clipboard', 'clipboard', 'Clipboard',
                'Copy and paste between computers', false),
            InnoPermission('file', 'folder', 'Transfer files',
                'Send and receive files', false),
            InnoPermission('audio', 'volume', 'Computer audio',
                'Let them hear this computer', false),
          ],
        ),
      );
    });
  }

  for (final dark in [false, true]) {
    testWidgets('sign in ${dark ? 'dark' : 'light'}', (tester) async {
      await _shot(
        tester,
        'sign-in',
        const Size(460, 520),
        dark,
        Center(
          child: InnoSignInPanel(
            portalHost: 'innodesk.innobrains.pk',
            onSubmit: (_, __, ___) async =>
                (ok: false, needsCode: false, message: null),
            onDone: () {},
            onCancel: () {},
          ),
        ),
      );
    });
  }

  testWidgets('signed out sidebar light', (tester) async {
    await _shot(
      tester,
      'account-signed-out',
      const Size(760, 300),
      false,
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 200,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InnoAccountCard(
                name: null,
                role: '',
                version: '1.0.0',
                onSignIn: () {},
                onSignOut: () {}),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: InnoSignInNotice(onSignIn: () {}),
          ),
        ),
      ]),
    );
  });

  testWidgets('session header light', (tester) async {
    await _shot(
      tester,
      'session-header',
      const Size(380, 172),
      false,
      const Column(children: [
        InnoSessionHeader(
            requesterName: 'Ahmed (Innobrains Support)',
            requesterId: '736 204 159',
            accessType: 'Remote control',
            verified: true,
            ended: false),
        InnoSessionHeader(
            requesterName: 'Ahmed (Innobrains Support)',
            requesterId: '736 204 159',
            accessType: 'Remote control',
            ended: true),
      ]),
    );
  });

  testWidgets('quick support connecting light', (tester) async {
    await _shot(
      tester,
      'quick-support-connecting',
      const Size(380, 640),
      false,
      Align(
        alignment: Alignment.topCenter,
        child: InnoQuickSupportView(
          id: '418 552 903',
          state: InnoConnState.connectingToServer,
          onCopyId: () {},
          version: '1.0.0',
        ),
      ),
    );
  });
}
