// Connects the InnoDesk views to live data from the RustDesk core. Upstream pages call into this
// file from small, marked hooks (see innodesk/docs/UPSTREAM_CHANGES.md).
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:window_manager/window_manager.dart';

import '../common.dart';
import '../common/formatter/id_formatter.dart';
import '../desktop/pages/connection_page.dart';
import '../desktop/pages/desktop_setting_page.dart';
import '../desktop/pages/desktop_tab_page.dart';
import '../models/peer_model.dart';
import '../models/server_model.dart';
import '../models/state_model.dart';
import '../models/platform_model.dart';
import 'inno_account.dart';
import 'inno_account_views.dart';
import 'inno_tokens.dart';
import 'inno_views.dart';
import 'inno_widgets.dart';

/// Upstream pages check this to switch to the InnoDesk layouts.
const bool innoDeskUi = true;

/// Product info compiled into the core (src/innodesk.rs, via `innodesk_info`).
class InnoInfo {
  static Map<String, dynamic>? _cache;

  static Map<String, dynamic> get _data {
    if (_cache == null) {
      try {
        _cache = jsonDecode(bind.innodeskInfo()) as Map<String, dynamic>;
      } catch (_) {
        _cache = {};
      }
    }
    return _cache!;
  }

  static String _s(String k) => (_data[k] ?? '').toString();
  static String get version => _s('version');
  static String get coreVersion => _s('core_version');
  static String get deviceName => _s('device_name');
  static bool get isQuickSupport => _s('edition') == 'quick';
  static bool get serverConfigured => _data['server_configured'] == true;

  static String get supportPhone => _s('support_phone');
  static String get portalUrl => _s('portal_url');
  static bool get verifyConfigured => _data['verify_configured'] == true;
  static String get supportWhatsApp => _s('support_whatsapp');

  static String _digits(String s) => s.replaceAll(RegExp(r'[^0-9]'), '');

  /// tel: link for the support phone, or null when none is configured.
  static String? get callUrl {
    final d = _digits(supportPhone);
    return d.isEmpty ? null : 'tel:$d';
  }

  /// WhatsApp link (wa.me needs the international form: Pakistani 03xx... becomes 923xx...).
  static String? get whatsAppUrl {
    var d = _digits(supportWhatsApp);
    if (d.isEmpty) return null;
    if (d.startsWith('0')) d = '92${d.substring(1)}';
    return 'https://wa.me/$d';
  }
}

/// Polls the core's rendezvous status (as upstream's OnlineStatusWidget does) and maps it to
/// [InnoConnState]. Also keeps upstream's global status in step for code that reads it.
class InnoStatusBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, InnoConnState state) builder;
  const InnoStatusBuilder({super.key, required this.builder});

  @override
  State<InnoStatusBuilder> createState() => _InnoStatusBuilderState();
}

class _InnoStatusBuilderState extends State<InnoStatusBuilder> {
  InnoConnState _state = InnoConnState.initializing;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = periodic_immediate(const Duration(seconds: 1), _poll);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    InnoConnState next;
    try {
      final status =
          jsonDecode(await bind.mainGetConnectStatus()) as Map<String, dynamic>;
      final n = status['status_num'] as int;
      stateGlobal.svcStatus.value = n == 1
          ? SvcStatus.ready
          : (n == 0 ? SvcStatus.connecting : SvcStatus.notReady);
      try {
        stateGlobal.videoConnCount.value = status['video_conn_count'] as int;
      } catch (_) {}
      final stopped = Get.isRegistered<RxBool>(tag: 'stop-service') &&
          Get.find<RxBool>(tag: 'stop-service').value;
      if (!InnoInfo.serverConfigured) {
        next = InnoConnState.notConfigured;
      } else if (stopped) {
        next = InnoConnState.serviceStopped;
      } else if (n == 1) {
        next = InnoConnState.ready;
      } else if (n == 0) {
        next = InnoConnState.connectingToServer;
      } else {
        next = InnoConnState.serverUnavailable;
      }
    } catch (_) {
      next = InnoConnState.serverUnavailable;
    }
    if (mounted && next != _state) setState(() => _state = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _state);
}

Future<void> _copy(String text, String what) async {
  try {
    await Clipboard.setData(ClipboardData(text: text));
    showToast(translate('Copied'));
  } catch (_) {
    showToast(
        'Could not copy to the clipboard. Select the number and copy it instead.');
  }
}

/// Live "This device" card for the Support edition.
class InnoLiveDeviceCard extends StatelessWidget {
  const InnoLiveDeviceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, _) {
        final showOneTime = model.approveMode != 'click' &&
            model.verificationMethod != kUsePermanentPassword;
        return InnoStatusBuilder(
          builder: (context, state) => InnoDeviceCard(
            id: model.serverId.text,
            deviceName: InnoInfo.deviceName,
            state: state,
            approvalRequired: model.approveMode == 'click',
            oneTimePassword: showOneTime ? model.serverPasswd.text : null,
            onCopyId: () =>
                _copy(model.serverId.text.replaceAll(' ', ''), 'ID'),
            onCopyPassword:
                showOneTime ? () => _copy(model.serverPasswd.text, 'pw') : null,
            onRefreshPassword:
                showOneTime ? () => bind.mainUpdateTemporaryPassword() : null,
            onStartService: () => start_service(true),
          ),
        );
      }),
    );
  }
}

/// Opens the staff sign-in dialog (Support edition).
Future<void> innoShowSignIn(BuildContext context) {
  final host = Uri.tryParse(InnoInfo.portalUrl)?.host ?? '';
  return showDialog(
    context: context,
    barrierColor: const Color(0x6614213D),
    builder: (ctx) => Center(
      child: Material(
        type: MaterialType.transparency,
        child: InnoSignInPanel(
          portalHost: host,
          onSubmit: (e, pw, code) async {
            final r = await InnoAccount.signIn(e, pw, code);
            return (ok: r.ok, needsCode: r.needsCode, message: r.message);
          },
          onDone: () {
            Navigator.of(ctx).pop();
            showToast('Signed in. Customers will see you as verified.');
          },
          onCancel: () => Navigator.of(ctx).pop(),
        ),
      ),
    ),
  );
}

/// Sidebar account card bound to [InnoAccount].
class InnoLiveAccountCard extends StatelessWidget {
  const InnoLiveAccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<InnoStaff?>(
      valueListenable: InnoAccount.current,
      builder: (context, staff, _) => InnoAccountCard(
        name: staff?.name,
        role: staff?.role ?? '',
        version: InnoInfo.version,
        onSignIn: () => innoShowSignIn(context),
        onSignOut: () => InnoAccount.signOut(),
      ),
    );
  }
}

/// Support edition home: navigation shell around upstream's ConnectionPage, which renders the
/// InnoDesk home view (device card, connect card, peers).
class InnoSupportLiveHome extends StatefulWidget {
  final Widget? notices;
  const InnoSupportLiveHome({super.key, this.notices});

  @override
  State<InnoSupportLiveHome> createState() => _InnoSupportLiveHomeState();
}

class _InnoSupportLiveHomeState extends State<InnoSupportLiveHome> {
  @override
  void initState() {
    super.initState();
    // Picks up a token revoked from the portal (or an expired one).
    if (InnoAccount.available) InnoAccount.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final notices = widget.notices;
    return InnoStatusBuilder(
        builder: (context, state) => InnoSupportShell(
              selected: InnoNavTarget.home,
              version: InnoInfo.version,
              state: state,
              account:
                  InnoAccount.available ? const InnoLiveAccountCard() : null,
              onNavigate: (t) {
                switch (t) {
                  case InnoNavTarget.home:
                    break;
                  case InnoNavTarget.settings:
                    DesktopTabPage.onAddSetting();
                  case InnoNavTarget.about:
                    DesktopTabPage.onAddSetting(
                        initialPage: SettingsTabKey.about);
                }
              },
              child: ConnectionPage(
                innoDeviceCard: const InnoLiveDeviceCard(),
                innoNotices: !InnoAccount.available
                    ? notices
                    : ValueListenableBuilder<InnoStaff?>(
                        valueListenable: InnoAccount.current,
                        builder: (context, staff, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (staff == null)
                              InnoSignInNotice(
                                  onSignIn: () => innoShowSignIn(context)),
                            if (notices != null) notices,
                          ],
                        ),
                      ),
              ),
            ));
  }
}

/// Quick Support home. [childKey] lets upstream size the fixed window to the content.
class InnoQuickSupportLiveHome extends StatefulWidget {
  final Key childKey;
  final Widget? notices;
  final VoidCallback onLayoutChanged;
  const InnoQuickSupportLiveHome(
      {super.key,
      required this.childKey,
      required this.onLayoutChanged,
      this.notices});

  @override
  State<InnoQuickSupportLiveHome> createState() =>
      _InnoQuickSupportLiveHomeState();
}

class _InnoQuickSupportLiveHomeState extends State<InnoQuickSupportLiveHome> {
  bool _fitting = false;

  /// Upstream sizes the fixed window to the measured content plus its allowance for the title
  /// bar. On macOS the window still came out about 30 px short, cutting off the Close button
  /// (seen on the GitHub macOS runners), so whenever the content overflows the window, the
  /// window grows by the overflow. A window that already fits (Windows) is left alone.
  bool _onMetrics(ScrollMetricsNotification n) {
    final overflow = n.metrics.maxScrollExtent;
    if (overflow >= 1 && !_fitting && isInHomePage()) {
      _fitting = true;
      () async {
        try {
          final size = await windowManager.getSize();
          final height = size.height + overflow.ceilToDouble();
          if (height <= 1000) {
            await windowManager.setSize(Size(size.width, height));
          }
        } catch (_) {
          // Sizing is cosmetic; the content still scrolls.
        } finally {
          _fitting = false;
        }
      }();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final childKey = widget.childKey;
    final onLayoutChanged = widget.onLayoutChanged;
    final notices = widget.notices;
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, _) {
        return InnoStatusBuilder(builder: (context, state) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => onLayoutChanged());
          return NotificationListener<ScrollMetricsNotification>(
            onNotification: _onMetrics,
            child: SingleChildScrollView(
              child: Column(
                key: childKey,
                mainAxisSize: MainAxisSize.min,
                children: [
                  InnoQuickSupportView(
                    id: model.serverId.text,
                    state: state,
                    onCopyId: () =>
                        _copy(model.serverId.text.replaceAll(' ', ''), 'ID'),
                    version: InnoInfo.version,
                    phone: InnoInfo.supportPhone,
                    onCall: InnoInfo.callUrl == null
                        ? null
                        : () => launchUrlString(InnoInfo.callUrl!),
                    onWhatsApp: InnoInfo.whatsAppUrl == null
                        ? null
                        : () => launchUrlString(InnoInfo.whatsAppUrl!,
                            mode: LaunchMode.externalApplication),
                    onQuit: () {
                      SystemNavigator.pop();
                      // https://github.com/flutter/flutter/issues/66631
                      if (Platform.isWindows) exit(0);
                    },
                    notices: notices,
                    footer: const InnoLicenceLink(),
                  ),
                ],
              ),
            ),
          );
        });
      }),
    );
  }
}

/// Footer link with the licence notice. InnoDesk is a modified RustDesk (AGPL-3.0): the notice
/// and the way to get the source stay one click away instead of a "Powered by" credit.
class InnoLicenceLink extends StatelessWidget {
  const InnoLicenceLink({super.key});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => _show(context),
        child: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text('Open-source licences',
              style: InnoType.label(p.muted).copyWith(
                  fontSize: 11, decoration: TextDecoration.underline)),
        ),
      ),
    );
  }

  void _show(BuildContext context) {
    final base = InnoInfo.portalUrl.replaceAll(RegExp(r'/+$'), '');
    showDialog(
      context: context,
      barrierColor: const Color(0x6614213D),
      builder: (ctx) {
        final p = InnoPalette.of(ctx);
        return Center(
          child: Material(
            type: MaterialType.transparency,
            child: Container(
              width: 340,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(InnoRadius.dialog),
                border: Border.all(color: p.border),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 24,
                      offset: Offset(0, 8))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Open-source licences',
                      style: InnoType.heading(p.heading)),
                  const SizedBox(height: 10),
                  Text(
                      'InnoDesk is a modified version of RustDesk, '
                      '© Purslane Ltd. and the RustDesk contributors, licensed under the '
                      'GNU Affero General Public License v3.0. Changes by Innobrains '
                      'Technologies are under the same licence. You can get the complete '
                      'source code of this version from Innobrains Technologies.',
                      style: InnoType.body(p.muted)),
                  const SizedBox(height: 18),
                  Row(children: [
                    const Spacer(),
                    InnoSoftButton(
                        label: 'Close',
                        height: 38,
                        onPressed: () => Navigator.of(ctx).pop()),
                    if (base.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      InnoPrimaryButton(
                          label: 'Licence and source',
                          height: 38,
                          onPressed: () => launchUrlString('$base/legal',
                              mode: LaunchMode.externalApplication)),
                    ],
                  ]),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Recent devices from the core (gFFI.recentPeersModel), with live online state.
class InnoLiveRecentPeers extends StatefulWidget {
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onConnect;
  const InnoLiveRecentPeers(
      {super.key, required this.onSelect, required this.onConnect});

  @override
  State<InnoLiveRecentPeers> createState() => _InnoLiveRecentPeersState();
}

class _InnoLiveRecentPeersState extends State<InnoLiveRecentPeers> {
  Timer? _onlineTimer;

  @override
  void initState() {
    super.initState();
    bind.mainLoadRecentPeers();
    // Refresh online state periodically while the dashboard is visible.
    _onlineTimer = Timer.periodic(const Duration(seconds: 20), (_) => _query());
    WidgetsBinding.instance.addPostFrameCallback((_) => _query());
  }

  void _query() {
    final ids = gFFI.recentPeersModel.peers.map((p) => p.id).toList();
    if (ids.isNotEmpty) bind.queryOnlines(ids: ids);
  }

  @override
  void dispose() {
    _onlineTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<Peers>.value(
      value: gFFI.recentPeersModel,
      child: Consumer<Peers>(builder: (context, model, _) {
        return InnoPeerTable(
          rows: model.peers.map((Peer peer) {
            final name = peer.alias.isNotEmpty
                ? peer.alias
                : (peer.hostname.isNotEmpty
                    ? peer.hostname
                    : formatID(peer.id));
            return InnoPeerRow(
              id: peer.id,
              displayId: formatID(peer.id),
              name: name,
              platform: peer.platform,
              online: peer.online,
            );
          }).toList(),
          onSelect: widget.onSelect,
          onConnect: widget.onConnect,
        );
      }),
    );
  }
}

/// Applies the dashboard's connection mode to a peer, then starts the session through upstream's
/// `connect`. View only is stored in the peer's config, which the session enforces.
void innoConnect(BuildContext context, String rawId, InnoConnectMode mode,
    void Function({bool isFileTransfer}) upstreamConnect) {
  final id = rawId.replaceAll(' ', '').trim();
  if (id.isEmpty) {
    showToast('Enter the remote device ID');
    return;
  }
  switch (mode) {
    case InnoConnectMode.control:
      bind.innodeskSetPeerViewOnly(id: id, viewOnly: false);
      upstreamConnect(isFileTransfer: false);
    case InnoConnectMode.viewOnly:
      bind.innodeskSetPeerViewOnly(id: id, viewOnly: true);
      upstreamConnect(isFileTransfer: false);
    case InnoConnectMode.fileTransfer:
      upstreamConnect(isFileTransfer: true);
  }
}
