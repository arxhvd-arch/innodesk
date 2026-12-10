// Connects the InnoDesk views to live data from the RustDesk core. Upstream pages call into this
// file from small, marked hooks (see innodesk/docs/UPSTREAM_CHANGES.md).
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import '../common.dart';
import '../desktop/pages/connection_page.dart';
import '../desktop/pages/desktop_setting_page.dart';
import '../desktop/pages/desktop_tab_page.dart';
import '../models/server_model.dart';
import '../models/state_model.dart';
import '../models/platform_model.dart';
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

  /// Non-empty support contacts only: (icon, label, value).
  static List<(String, String, String)> get contacts => [
        if (_s('support_phone').isNotEmpty)
          ('user', 'Phone', _s('support_phone')),
        if (_s('support_whatsapp').isNotEmpty)
          ('chat', 'WhatsApp', _s('support_whatsapp')),
        if (_s('support_email').isNotEmpty)
          ('chat', 'Email', _s('support_email')),
        if (_s('support_website').isNotEmpty)
          ('link', 'Website', _s('support_website')),
      ];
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
      final status = jsonDecode(await bind.mainGetConnectStatus())
          as Map<String, dynamic>;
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

void _copy(String text, String what) {
  Clipboard.setData(ClipboardData(text: text));
  showToast(translate('Copied'));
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
            onCopyId: () => _copy(model.serverId.text.replaceAll(' ', ''), 'ID'),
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

/// Support edition home: navigation shell around upstream's ConnectionPage, which renders the
/// InnoDesk home view (device card, connect card, peers).
class InnoSupportLiveHome extends StatelessWidget {
  final Widget? notices;
  const InnoSupportLiveHome({super.key, this.notices});

  @override
  Widget build(BuildContext context) {
    return InnoSupportShell(
      selected: InnoNavTarget.home,
      version: InnoInfo.version,
      onNavigate: (t) {
        switch (t) {
          case InnoNavTarget.home:
            break;
          case InnoNavTarget.settings:
            DesktopTabPage.onAddSetting();
          case InnoNavTarget.about:
            DesktopTabPage.onAddSetting(initialPage: SettingsTabKey.about);
        }
      },
      child: ConnectionPage(
        innoDeviceCard: const InnoLiveDeviceCard(),
        innoNotices: notices,
      ),
    );
  }
}

/// Quick Support home. [childKey] lets upstream size the fixed window to the content.
class InnoQuickSupportLiveHome extends StatelessWidget {
  final Key childKey;
  final Widget? notices;
  final VoidCallback onLayoutChanged;
  const InnoQuickSupportLiveHome(
      {super.key,
      required this.childKey,
      required this.onLayoutChanged,
      this.notices});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: gFFI.serverModel,
      child: Consumer<ServerModel>(builder: (context, model, _) {
        return InnoStatusBuilder(builder: (context, state) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => onLayoutChanged());
          return SingleChildScrollView(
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
                  contacts: InnoInfo.contacts,
                  notices: notices,
                  footer: loadPowered(context),
                ),
              ],
            ),
          );
        });
      }),
    );
  }
}

/// Applies the dashboard's connection mode to a peer, then starts the session through upstream's
/// `connect`. View only is stored in the peer's config, which the session enforces.
void innoConnect(
    BuildContext context, String rawId, InnoConnectMode mode,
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
