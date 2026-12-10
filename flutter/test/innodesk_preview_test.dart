// Renders the InnoDesk views (Navy Desktop kit) with sample data as golden images, for comparison
// with innodesk/branding/navy-kit/previews (same 1.5x scale, content below the Windows title bar).
//
//   flutter test test/innodesk_preview_test.dart --update-goldens
//
// Sample names, IDs and the phone number are fixtures for these previews only; the app shows the
// real values from the core and the build configuration.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hbb/innodesk/inno_account_views.dart';
import 'package:flutter_hbb/innodesk/inno_cm_views.dart';
import 'package:flutter_hbb/innodesk/inno_theme.dart';
import 'package:flutter_hbb/innodesk/inno_views.dart';
import 'package:flutter_hbb/innodesk/inno_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFonts() async {
  final loader = FontLoader('Segoe UI');
  for (final f in ['segoeui.ttf', 'seguisb.ttf', 'segoeuib.ttf']) {
    final file = File('C:/Windows/Fonts/$f');
    if (file.existsSync()) {
      loader
          .addFont(Future.value(ByteData.view(file.readAsBytesSync().buffer)));
    }
  }
  await loader.load();
}

ThemeData _theme(bool dark) => dark
    ? innoApplyDark(ThemeData(brightness: Brightness.dark, useMaterial3: false))
    : innoApplyLight(
        ThemeData(brightness: Brightness.light, useMaterial3: false));

const _scale = 1.5;

Future<void> _shot(WidgetTester tester, String name, Size logical, bool dark,
    Widget child) async {
  tester.view.physicalSize = logical * _scale;
  tester.view.devicePixelRatio = _scale;
  final key = GlobalKey();
  debugDisableShadows = false;
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: _theme(dark),
    home: RepaintBoundary(key: key, child: Scaffold(body: child)),
  ));
  await tester
      .runAsync(() => Future.delayed(const Duration(milliseconds: 400)));
  await tester.pumpAndSettle();
  await tester
      .runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
  await tester.pump();
  await expectLater(
      find.byKey(key),
      matchesGoldenFile(
          'goldens/innodesk/$name-${dark ? 'dark' : 'light'}.png'));
  debugDisableShadows = true;
}

const _rows = [
  InnoPeerRow(
      id: '418552903',
      displayId: '418 552 903',
      name: 'Al-Noor Pharmacy',
      platform: 'Windows'),
  InnoPeerRow(
      id: '927115648',
      displayId: '927 115 648',
      name: 'Green Valley Agro Store',
      platform: 'Windows'),
  InnoPeerRow(
      id: '551230274',
      displayId: '551 230 274',
      name: 'City Books, Mall Road',
      platform: 'Windows'),
  InnoPeerRow(
      id: '803018427',
      displayId: '803 018 427',
      name: 'Bright Future School',
      platform: 'Windows'),
  InnoPeerRow(
      id: '648291370',
      displayId: '648 291 370',
      name: 'MartPOS · Branch 2',
      platform: 'Windows'),
  InnoPeerRow(
      id: '352804176',
      displayId: '352 804 176',
      name: 'Al-Shifa Clinic',
      platform: 'Windows'),
];

/// Mirrors upstream's ID TextField as connection_page.dart configures it for InnoDesk.
class _SampleIdField extends StatelessWidget {
  const _SampleIdField();
  @override
  Widget build(BuildContext context) => TextField(
        style: innoIdFieldStyle(context),
        decoration: const InputDecoration(
            filled: true,
            hintText: 'Enter device ID',
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 9)),
      );
}

Widget _home(
        {List<InnoPeerRow> rows = _rows,
        String? filter,
        Widget? account,
        Widget? notices}) =>
    InnoSupportShell(
      selected: InnoNavTarget.home,
      onNavigate: (_) {},
      version: '1.0.0',
      state: InnoConnState.ready,
      account: account,
      child: InnoSupportHomeView(
        notices: notices,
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
        peers: InnoPeerTable(
            rows: rows,
            initialFilter: filter,
            onSelect: (_) {},
            onConnect: (_) {}),
      ),
    );

Widget _quick(InnoConnState state, {String id = '418 552 903'}) => Align(
      alignment: Alignment.topCenter,
      child: InnoQuickSupportView(
        id: id,
        state: state,
        onCopyId: () {},
        version: '1.0.0',
        phone: '0312 6525394',
        onCall: () {},
        onWhatsApp: () {},
        onQuit: () {},
      ),
    );

Widget _request(InnoVerifyState verify,
        {String access = 'Remote control', int left = 24}) =>
    InnoIncomingRequestView(
      verify: verify,
      verifiedName: 'Ali Raza',
      verifiedRole: 'Technician',
      requesterName: 'Ahmed · Innobrains Support',
      requesterId: '736 204 159',
      accessType: access,
      receivedAt: '2:41 PM',
      secondsLeft: left,
      canModifyPermissions: true,
      onToggle: (_, __) {},
      canAccept: true,
      onAccept: () {},
      onReject: () {},
      permissions: access == 'Remote control'
          ? const [
              InnoPermission('keyboard', 'mouse', 'Control mouse and keyboard',
                  'Off means view only', true),
              InnoPermission('clipboard', 'clipboard', 'Share clipboard',
                  'Copy and paste between computers', false),
              InnoPermission('file', 'folder', 'Transfer files',
                  'Send and receive files', false),
              InnoPermission('audio', 'volume', 'Share computer audio',
                  'Let them hear this computer', false),
            ]
          : const [],
    );

// Logical sizes below the title bar (the kit's previews include a 36 px caption).
const _homeSize = Size(1080, 684);

Widget _sessions() => const Padding(
      padding: EdgeInsets.all(4),
      child: Column(children: [
        InnoSessionHeader(
            requesterName: 'Ahmed · Innobrains Support',
            requesterId: '736 204 159',
            accessType: 'Remote control',
            ended: false),
        InnoSessionHeader(
            requesterName: 'Ahmed · Innobrains Support',
            requesterId: '736 204 159',
            accessType: 'Remote control',
            ended: true),
      ]),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    final m = dark ? 'dark' : 'light';
    testWidgets('home $m', (t) => _shot(t, 'home', _homeSize, dark, _home()));
    testWidgets(
        'quick $m',
        (t) => _shot(t, 'quick', const Size(380, 604), dark,
            _quick(InnoConnState.ready)));
    testWidgets(
        'request $m',
        (t) => _shot(t, 'request', const Size(380, 484), dark,
            _request(InnoVerifyState.notVerified)));
    testWidgets(
        'request verified $m',
        (t) => _shot(t, 'request-verified', const Size(380, 544), dark,
            _request(InnoVerifyState.verified)));
    testWidgets('session $m',
        (t) => _shot(t, 'session', const Size(380, 136), dark, _sessions()));
    testWidgets(
        'sign in $m',
        (t) => _shot(
            t,
            'sign-in',
            const Size(460, 420),
            dark,
            Center(
              child: InnoSignInPanel(
                portalHost: 'innodesk.innobrains.pk',
                onSubmit: (_, __, ___) async =>
                    (ok: false, needsCode: false, message: null),
                onDone: () {},
                onCancel: () {},
              ),
            )));
  }

  testWidgets(
      'home empty',
      (t) => _shot(t, 'home-empty', const Size(1000, 624), false,
          _home(rows: const [])));
  testWidgets(
      'home no match',
      (t) => _shot(t, 'home-nomatch', const Size(1000, 624), false,
          _home(filter: 'zzz')));
  testWidgets(
      'home filtered',
      (t) => _shot(t, 'home-filtered', const Size(1000, 624), false,
          _home(filter: 'al')));
  testWidgets(
      'home signed in',
      (t) => _shot(
          t,
          'home-signed-in',
          const Size(1236, 807),
          false,
          _home(
              account: InnoAccountCard(
                  name: 'Ali Raza',
                  role: 'Technician',
                  version: '1.0.0',
                  onSignIn: () {},
                  onSignOut: () {}))));
  testWidgets(
      'home signed out',
      (t) => _shot(
          t,
          'home-signed-out',
          _homeSize,
          false,
          _home(
              account: InnoAccountCard(
                  name: null,
                  role: '',
                  version: '1.0.0',
                  onSignIn: () {},
                  onSignOut: () {}),
              notices: InnoSignInNotice(onSignIn: () {}))));
  testWidgets('home narrow',
      (t) => _shot(t, 'home-narrow', const Size(640, 700), false, _home()));
  testWidgets(
      'quick connecting',
      (t) => _shot(t, 'quick-connecting', const Size(380, 604), false,
          _quick(InnoConnState.connectingToServer)));
  testWidgets(
      'quick no id',
      (t) => _shot(t, 'quick-no-id', const Size(380, 604), false,
          _quick(InnoConnState.serverUnavailable, id: '')));
  testWidgets(
      'request checking',
      (t) => _shot(t, 'request-checking', const Size(380, 484), false,
          _request(InnoVerifyState.checking)));
  testWidgets(
      'request files',
      (t) => _shot(
          t,
          'request-files',
          const Size(380, 484),
          false,
          _request(InnoVerifyState.notVerified,
              access: 'File transfer', left: 8)));
}
