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
import 'package:flutter_hbb/innodesk/inno_assets.dart';
import 'package:flutter_hbb/innodesk/inno_cm_views.dart';
import 'package:flutter_hbb/innodesk/inno_theme.dart';
import 'package:flutter_hbb/innodesk/inno_tokens.dart';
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
}

ThemeData _theme(bool dark) => dark
    ? innoApplyDark(ThemeData(brightness: Brightness.dark, useMaterial3: false))
    : innoApplyLight(ThemeData(brightness: Brightness.light, useMaterial3: false));

Future<void> _shot(WidgetTester tester, String name, Size size, bool dark,
    Widget child) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  final key = GlobalKey();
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
}

/// Sample rows standing in for upstream's peer list, which needs the native core.
class _SamplePeers extends StatelessWidget {
  const _SamplePeers();
  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    const rows = [
      ('Al-Noor Pharmacy - Counter 1', '418 552 903', 'MediPOS', true),
      ('Green Valley Agro Store', '207 113 648', 'AgroPOS', false),
      ('City Books, Mall Road', '951 330 274', 'BooksPOS', false),
    ];
    return Column(
      children: rows
          .map((r) => Container(
                height: 48,
                margin: const EdgeInsets.only(bottom: 6, right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: p.border),
                  borderRadius: BorderRadius.circular(InnoRadius.control),
                ),
                child: Row(children: [
                  InnoIcon('monitor', size: 18, color: p.primary),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Text(r.$1,
                          style: InnoType.label(p.text)
                              .copyWith(fontWeight: FontWeight.w500))),
                  SizedBox(
                      width: 120,
                      child: Text(r.$2,
                          style: InnoType.label(p.muted)
                              .copyWith(fontFeatures: InnoType.tabular))),
                  SizedBox(
                      width: 90,
                      child: Text(r.$3, style: InnoType.support(p.muted))),
                  InnoStatusDot(r.$4 ? p.success : p.border),
                ]),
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
        style: InnoType.deviceId(InnoPalette.of(context).text, size: 20),
        decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)),
      );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    testWidgets('support home ${dark ? 'dark' : 'light'}', (tester) async {
      await _shot(
        tester,
        'support-home',
        const Size(1000, 640),
        dark,
        InnoSupportShell(
          selected: InnoNavTarget.home,
          onNavigate: (_) {},
          version: '1.0.0',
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
        const Size(360, 600),
        dark,
        Align(
          alignment: Alignment.topCenter,
          child: InnoQuickSupportView(
            id: '418 552 903',
            state: InnoConnState.ready,
            onCopyId: () {},
            version: '1.0.0',
            // Innobrains' official support number (INNODESK_SUPPORT_* repository variables).
            contacts: const [
              ('user', 'Phone', '0312 6525394'),
              ('chat', 'WhatsApp', '0312 6525394'),
            ],
          ),
        ),
      );
    });
  }

  for (final dark in [false, true]) {
    testWidgets('incoming request ${dark ? 'dark' : 'light'}', (tester) async {
      await _shot(
        tester,
        'incoming-request',
        const Size(380, 580),
        dark,
        InnoIncomingRequestView(
          requesterName: 'Ahmed (Innobrains Support)',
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

  testWidgets('session header light', (tester) async {
    await _shot(
      tester,
      'session-header',
      const Size(380, 120),
      false,
      const Column(children: [
        InnoSessionHeader(
            requesterName: 'Ahmed (Innobrains Support)',
            requesterId: '736 204 159',
            accessType: 'Remote control',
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
      const Size(360, 600),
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
