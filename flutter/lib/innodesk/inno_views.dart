// InnoDesk screens as pure views (Navy Desktop kit: innodesk/branding/navy-kit/previews). Live data
// is wired in inno_live.dart; widget tests render these views with sample data to produce previews.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';
import 'inno_widgets.dart';

enum InnoConnectMode { control, viewOnly, fileTransfer }

extension InnoConnectModeText on InnoConnectMode {
  String get label => switch (this) {
        InnoConnectMode.control => 'Control',
        InnoConnectMode.viewOnly => 'View only',
        InnoConnectMode.fileTransfer => 'File transfer',
      };
}

/// "This computer": the ID registered with the private server, copy, hostname.
class InnoDeviceCard extends StatelessWidget {
  final String id;
  final String deviceName;
  final InnoConnState state;
  final bool approvalRequired;
  final String? oneTimePassword; // null: not shown (approval-only mode)
  final VoidCallback onCopyId;
  final VoidCallback? onCopyPassword;
  final VoidCallback? onRefreshPassword;
  final VoidCallback? onStartService;

  const InnoDeviceCard({
    super.key,
    required this.id,
    required this.deviceName,
    required this.state,
    required this.approvalRequired,
    required this.onCopyId,
    this.oneTimePassword,
    this.onCopyPassword,
    this.onRefreshPassword,
    this.onStartService,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final known = id.trim().isNotEmpty;
    return InnoPane(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const InnoPaneHeading('screen', 'This computer'),
          const SizedBox(height: 22),
          Text('Your device ID', style: InnoType.body(p.muted)),
          const SizedBox(height: 4),
          Row(children: [
            Flexible(
              child: known
                  ? SelectableText(id,
                      maxLines: 1, style: InnoType.deviceId(p.text, size: 32))
                  : Text('Waiting for an ID…',
                      style: InnoType.deviceId(p.muted, size: 22)),
            ),
            const SizedBox(width: 12),
            InnoIconButton(
                icon: 'copy',
                tooltip: 'Copy device ID',
                size: 30,
                onPressed: known ? onCopyId : null),
          ]),
          const SizedBox(height: 14),
          Divider(height: 1, color: p.divider),
          const SizedBox(height: 14),
          Row(children: [
            InnoIcon('network', size: 18, color: p.muted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(deviceName.isEmpty ? 'This computer' : deviceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.body(p.text)),
            ),
            if (state == InnoConnState.serviceStopped && onStartService != null)
              TextButton(
                  onPressed: onStartService,
                  child: const Text('Start service')),
          ]),
          if (oneTimePassword != null) ...[
            const SizedBox(height: 10),
            Row(children: [
              Text('One-time password  ', style: InnoType.body(p.muted)),
              Text(oneTimePassword!,
                  style: InnoType.bodyStrong(p.text)
                      .copyWith(fontFeatures: InnoType.tabular)),
              const Spacer(),
              if (onCopyPassword != null)
                InnoIconButton(
                    icon: 'copy',
                    tooltip: 'Copy password',
                    size: 28,
                    onPressed: onCopyPassword),
              if (onRefreshPassword != null) ...[
                const SizedBox(width: 6),
                InnoIconButton(
                    icon: 'clock',
                    tooltip: 'New password',
                    size: 28,
                    onPressed: onRefreshPassword),
              ],
            ]),
          ],
        ],
      ),
    );
  }
}

/// Narrow-layout hint for [InnoConnectCard] (set by [InnoSupportHomeView]).
class _InnoNarrow extends InheritedWidget {
  final bool narrow;
  const _InnoNarrow({required this.narrow, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_InnoNarrow>()?.narrow ??
      false;

  @override
  bool updateShouldNotify(_InnoNarrow old) => old.narrow != narrow;
}

/// Access mode dropdown (34 px, bordered).
class InnoModeDropdown extends StatelessWidget {
  final InnoConnectMode mode;
  final ValueChanged<InnoConnectMode> onChanged;
  const InnoModeDropdown(
      {super.key, required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      height: InnoSize.control,
      padding: const EdgeInsets.only(left: 12, right: 6),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.control),
        border: Border.all(color: p.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<InnoConnectMode>(
          value: mode,
          isExpanded: true,
          focusColor: Colors.transparent,
          dropdownColor: p.surface,
          borderRadius: BorderRadius.circular(InnoRadius.control),
          icon: CustomPaint(size: const Size(12, 8), painter: _Chevron(p.text)),
          style: InnoType.body(p.text).copyWith(fontSize: 14),
          items: [
            for (final m in InnoConnectMode.values)
              DropdownMenuItem(value: m, child: Text(m.label)),
          ],
          onChanged: (m) {
            if (m != null) onChanged(m);
          },
        ),
      ),
    );
  }
}

class _Chevron extends CustomPainter {
  final Color color;
  const _Chevron(this.color);
  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
      Path()
        ..moveTo(1, 1.5)
        ..lineTo(size.width / 2, size.height - 1.5)
        ..lineTo(size.width - 1, 1.5),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round);
  @override
  bool shouldRepaint(covariant _Chevron old) => old.color != color;
}

/// "Connect to a device": remote ID, access mode and Connect on one baseline.
/// [idField] is upstream's ID input with peer autocomplete.
class InnoConnectCard extends StatelessWidget {
  final Widget idField;
  final InnoConnectMode mode;
  final ValueChanged<InnoConnectMode> onModeChanged;
  final VoidCallback onConnect;

  const InnoConnectCard({
    super.key,
    required this.idField,
    required this.mode,
    required this.onModeChanged,
    required this.onConnect,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final narrow = _InnoNarrow.of(context);
    final id = InnoLabeled(
        label: 'Remote device ID', child: InnoIdInputFrame(child: idField));
    final modeBox = InnoLabeled(
        label: 'Access mode',
        child: InnoModeDropdown(mode: mode, onChanged: onModeChanged));
    final connect = InnoPrimaryButton(label: 'Connect', onPressed: onConnect);
    return InnoPane(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const InnoPaneHeading('connect', 'Connect to a device'),
          const SizedBox(height: 22),
          if (!narrow)
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: id),
              const SizedBox(width: 12),
              SizedBox(width: 150, child: modeBox),
              const SizedBox(width: 12),
              connect,
            ])
          else ...[
            id,
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: modeBox),
              const SizedBox(width: 12),
              connect,
            ]),
          ],
          const SizedBox(height: 14),
          Row(children: [
            InnoIcon('lock', size: 16, color: p.muted),
            const SizedBox(width: 8),
            Expanded(
              child: Text('The customer must approve your request.',
                  style: InnoType.body(p.muted)),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Holds the 34 px remote ID field.
class InnoIdInputFrame extends StatelessWidget {
  final Widget child;
  const InnoIdInputFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) =>
      SizedBox(height: InnoSize.control, child: child);
}

/// Text style for the remote ID field (upstream's TextField in connection_page.dart).
TextStyle innoIdFieldStyle(BuildContext context) =>
    InnoType.body(InnoPalette.of(context).text)
        .copyWith(fontSize: 14, height: 1.2);

enum InnoNavTarget { home, settings, about }

class _CommandTab extends StatefulWidget {
  final String icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CommandTab(this.icon, this.label, this.selected, this.onTap);

  @override
  State<_CommandTab> createState() => _CommandTabState();
}

class _CommandTabState extends State<_CommandTab> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final sel = widget.selected;
    final fg =
        sel || _hover ? InnoColors.commandBarText : InnoColors.commandBarMuted;
    return Semantics(
      button: true,
      selected: sel,
      label: widget.label,
      child: FocusableActionDetector(
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        mouseCursor: SystemMouseCursors.click,
        actions: {
          ActivateIntent:
              CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap()),
        },
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: _hover && !sel ? Colors.white.withOpacity(0.06) : null,
              border: Border(
                bottom: BorderSide(
                    color: sel ? InnoColors.tabUnderline : Colors.transparent,
                    width: 3),
                top: const BorderSide(color: Colors.transparent, width: 3),
              ),
            ),
            foregroundDecoration: _focus
                ? BoxDecoration(
                    border:
                        Border.all(color: InnoColors.tabUnderline, width: 1.5),
                    borderRadius: BorderRadius.circular(3))
                : null,
            child: Row(children: [
              InnoIcon(widget.icon, size: 17, color: fg),
              const SizedBox(width: 8),
              Text(widget.label,
                  style: InnoType.body(fg).copyWith(
                      fontSize: 14,
                      fontWeight: sel ? FontWeight.w600 : FontWeight.w400)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Support edition shell: navy command bar, page, status bar.
class InnoSupportShell extends StatelessWidget {
  final InnoNavTarget selected;
  final ValueChanged<InnoNavTarget> onNavigate;
  final String version;
  final Widget child;

  /// Staff account control for the right end of the command bar (inno_account_views.dart).
  final Widget? account;

  /// Network readiness for the status bar.
  final InnoConnState state;

  const InnoSupportShell({
    super.key,
    required this.selected,
    required this.onNavigate,
    required this.version,
    required this.child,
    this.account,
    this.state = InnoConnState.initializing,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      color: p.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: InnoSize.commandBar,
            color: InnoColors.commandBar,
            padding: const EdgeInsets.only(left: 24, right: 12),
            child: Row(children: [
              Text('InnoDesk',
                  style: InnoType.heading(InnoColors.commandBarText)
                      .copyWith(fontSize: 19)),
              Container(
                  width: 1,
                  height: 26,
                  margin: const EdgeInsets.only(left: 22, right: 14),
                  color: Colors.white.withOpacity(0.22)),
              _CommandTab(
                  'screen',
                  'Remote support',
                  selected == InnoNavTarget.home,
                  () => onNavigate(InnoNavTarget.home)),
              _CommandTab(
                  'settings',
                  'Settings',
                  selected == InnoNavTarget.settings,
                  () => onNavigate(InnoNavTarget.settings)),
              _CommandTab('info', 'About', selected == InnoNavTarget.about,
                  () => onNavigate(InnoNavTarget.about)),
              const Spacer(),
              if (account != null) account!,
            ]),
          ),
          Expanded(child: child),
          Container(
            height: InnoSize.statusBar,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: p.headerFill,
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: Row(children: [
              Tooltip(
                message: state.detail,
                child: Row(children: [
                  InnoStatusDot(state.color(p), size: 7),
                  const SizedBox(width: 8),
                  Text(state.label, style: InnoType.status(p.text)),
                ]),
              ),
              Container(
                  width: 1,
                  height: 14,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: p.border),
              InnoIcon('network', size: 14, color: p.muted),
              const SizedBox(width: 7),
              Text('Private network', style: InnoType.status(p.text)),
              const Spacer(),
              Text('InnoDesk $version', style: InnoType.status(p.muted)),
            ]),
          ),
        ],
      ),
    );
  }
}

/// Support edition home: This computer + Connect to a device, then Recent devices.
class InnoSupportHomeView extends StatelessWidget {
  final Widget deviceCard;
  final Widget connectCard;
  final Widget peers;
  final Widget? notices;

  const InnoSupportHomeView({
    super.key,
    required this.deviceCard,
    required this.connectCard,
    required this.peers,
    this.notices,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final small = c.maxWidth < 900;
      final stack =
          c.maxWidth < 670 || MediaQuery.textScaleFactorOf(context) > 1.3;
      final inset = small ? 16.0 : InnoSpace.insetX;
      final gap = small ? 14.0 : InnoSpace.gap;
      final paneWidth = c.maxWidth - inset * 2;
      final top = stack
          ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              deviceCard,
              SizedBox(height: gap),
              _InnoNarrow(narrow: true, child: connectCard),
            ])
          : IntrinsicHeight(
              child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                        width: (paneWidth - gap) * 0.415, child: deviceCard),
                    SizedBox(width: gap),
                    Expanded(
                        child: _InnoNarrow(narrow: small, child: connectCard)),
                  ]),
            );
      final header = <Widget>[
        if (notices != null) notices!,
        top,
        SizedBox(height: gap),
      ];
      final pad = EdgeInsets.fromLTRB(
          inset, small ? 16 : InnoSpace.insetTop, inset, gap);
      // Stacked panes or short windows: scroll the page and give the list a fixed height, so
      // the list, its footer and the controls stay reachable.
      if (stack || c.maxHeight < 520) {
        return SingleChildScrollView(
          padding: pad,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            ...header,
            SizedBox(height: 300, child: peers),
          ]),
        );
      }
      return Padding(
        padding: pad,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ...header,
          Expanded(child: peers),
        ]),
      );
    });
  }
}

/// One recent device.
class InnoPeerRow {
  final String id; // canonical (no spaces)
  final String displayId; // grouped digits
  final String name;
  final String platform;
  final bool online;
  const InnoPeerRow(
      {required this.id,
      required this.displayId,
      required this.name,
      required this.platform,
      this.online = false});
}

/// Recent devices: details list with filter, selection, double-click / Enter to connect.
class InnoPeerTable extends StatefulWidget {
  final List<InnoPeerRow> rows;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onConnect;
  final String? initialFilter;
  const InnoPeerTable(
      {super.key,
      required this.rows,
      required this.onSelect,
      required this.onConnect,
      this.initialFilter});

  @override
  State<InnoPeerTable> createState() => _InnoPeerTableState();
}

class _InnoPeerTableState extends State<InnoPeerTable> {
  late final TextEditingController _filter =
      TextEditingController(text: widget.initialFilter ?? '');
  String? _selected;

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  List<InnoPeerRow> get _visible {
    final q = _filter.text.trim().toLowerCase();
    if (q.isEmpty) return widget.rows;
    final qd = q.replaceAll(' ', '');
    return widget.rows
        .where((r) =>
            r.name.toLowerCase().contains(q) ||
            (qd.isNotEmpty && r.id.contains(qd)))
        .toList();
  }

  void _select(InnoPeerRow r) {
    setState(() => _selected = r.id);
    widget.onSelect(r.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final rows = _visible;
    final total = widget.rows.length;
    final filtering = _filter.text.trim().isNotEmpty;
    return LayoutBuilder(builder: (context, c) {
      final showOs = c.maxWidth >= 560;
      Widget cells(Widget name, Widget id, Widget os) => Row(children: [
            Expanded(flex: showOs ? 50 : 60, child: name),
            Expanded(flex: showOs ? 27 : 40, child: id),
            if (showOs) Expanded(flex: 23, child: os),
          ]);
      Widget th(String t, {bool rule = true}) => Container(
            height: 40,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
                border:
                    rule ? Border(left: BorderSide(color: p.border)) : null),
            child: Text(t, style: InnoType.body(p.muted)),
          );
      return Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(InnoRadius.card),
          border: Border.all(color: p.border),
        ),
        clipBehavior: Clip.antiAlias,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 16, 12),
            child: Row(children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Recent devices',
                      style: InnoType.heading(p.heading)),
                ),
              ),
              SizedBox(
                width: c.maxWidth < 560 ? 170 : 186,
                child: InnoTextField(
                  controller: _filter,
                  hint: 'Filter devices',
                  prefixIcon: 'search',
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ]),
          ),
          Container(
            decoration: BoxDecoration(
              color: p.headerFill,
              border: Border(
                  top: BorderSide(color: p.border),
                  bottom: BorderSide(color: p.border)),
            ),
            child: cells(th('Device name', rule: false), th('Device ID'),
                th('Operating system')),
          ),
          Expanded(
            child: rows.isEmpty
                ? _empty(
                    p,
                    total == 0
                        ? (
                            'history',
                            'No recent devices',
                            'Devices appear here after a session.'
                          )
                        : (
                            'search',
                            'No devices match “${_filter.text.trim()}”',
                            'Check the name or ID, or clear the filter.'
                          ))
                : ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: rows.length,
                    itemExtent: InnoSize.row,
                    itemBuilder: (context, i) {
                      final r = rows[i];
                      return _PeerRowView(
                        row: r,
                        selected: _selected == r.id,
                        cells: cells,
                        onSelect: () => _select(r),
                        onConnect: () {
                          _select(r);
                          widget.onConnect(r.id);
                        },
                      );
                    },
                  ),
          ),
          Container(
            height: 34,
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.divider))),
            child: Text(
                [
                  filtering
                      ? '${rows.length} of $total ${total == 1 ? 'device' : 'devices'}'
                      : '$total ${total == 1 ? 'device' : 'devices'}',
                  if (rows.isNotEmpty) 'Double-click a device to connect.',
                ].join('   ·   '),
                style: InnoType.body(p.muted)),
          ),
        ]),
      );
    });
  }

  Widget _empty(InnoPalette p, (String, String, String) m) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            InnoIcon(m.$1, size: 26, color: p.muted),
            const SizedBox(height: 10),
            Text(m.$2,
                textAlign: TextAlign.center,
                style: InnoType.bodyStrong(p.text).copyWith(fontSize: 14)),
            const SizedBox(height: 2),
            Text(m.$3,
                textAlign: TextAlign.center,
                style: InnoType.body(p.muted).copyWith(fontSize: 14)),
          ]),
        ),
      );
}

class _PeerRowView extends StatefulWidget {
  final InnoPeerRow row;
  final bool selected;
  final Widget Function(Widget, Widget, Widget) cells;
  final VoidCallback onSelect;
  final VoidCallback onConnect;
  const _PeerRowView(
      {required this.row,
      required this.selected,
      required this.cells,
      required this.onSelect,
      required this.onConnect});

  @override
  State<_PeerRowView> createState() => _PeerRowViewState();
}

class _PeerRowViewState extends State<_PeerRowView> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final r = widget.row;
    Widget cell(Widget child) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20), child: child);
    return Semantics(
      selected: widget.selected,
      button: true,
      label: '${r.name}, ${r.displayId}',
      child: FocusableActionDetector(
        onShowHoverHighlight: (v) => setState(() => _hover = v),
        onShowFocusHighlight: (v) => setState(() => _focus = v),
        onFocusChange: (f) {
          if (f && !widget.selected) widget.onSelect();
        },
        mouseCursor: SystemMouseCursors.click,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.numpadEnter): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            if (widget.selected) widget.onConnect();
            return null;
          }),
        },
        child: GestureDetector(
          onTap: widget.onSelect,
          onDoubleTap: widget.onConnect,
          child: Container(
            decoration: BoxDecoration(
              color: widget.selected ? p.selected : (_hover ? p.hover : null),
              border: Border(bottom: BorderSide(color: p.divider)),
            ),
            foregroundDecoration: _focus
                ? BoxDecoration(
                    border: Border.all(color: p.primary, width: 1.5))
                : null,
            child: widget.cells(
              cell(Row(children: [
                InnoIcon('screen', size: 18, color: p.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(r.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InnoType.body(p.text).copyWith(fontSize: 14)),
                ),
              ])),
              cell(Text(r.displayId,
                  maxLines: 1,
                  style: InnoType.body(p.text)
                      .copyWith(fontSize: 14, fontFeatures: InnoType.tabular))),
              cell(Text(r.platform.isEmpty ? '—' : r.platform,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.body(p.text).copyWith(fontSize: 14))),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quick Support (customer) screen. Receive-only: no connect controls exist in this edition.
class InnoQuickSupportView extends StatelessWidget {
  final String id;
  final InnoConnState state;
  final VoidCallback onCopyId;
  final String version;
  final String? phone;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;
  final VoidCallback? onQuit;
  final Widget? footer;
  final Widget? notices;

  const InnoQuickSupportView({
    super.key,
    required this.id,
    required this.state,
    required this.onCopyId,
    required this.version,
    this.phone,
    this.onCall,
    this.onWhatsApp,
    this.onQuit,
    this.footer,
    this.notices,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final known = id.trim().isNotEmpty;
    const h = EdgeInsets.symmetric(horizontal: 20);
    return Container(
      width: 380,
      color: p.background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
            child: Row(children: [
              const InnoAppIcon(size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                          header: true,
                          child: Text('Quick Support',
                              style: InnoType.title(p.heading))),
                      Text('Innobrains remote assistance',
                          style: InnoType.body(p.muted)),
                    ]),
              ),
            ]),
          ),
          Container(
              height: 2,
              margin: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              color:
                  p.dark ? p.heading.withOpacity(0.6) : InnoColors.commandBar),
          Padding(
            padding: h,
            child: InnoPane(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Your support ID', style: InnoType.body(p.muted)),
                    const SizedBox(height: 2),
                    Row(children: [
                      Expanded(
                        child: known
                            ? SelectableText(id,
                                maxLines: 1,
                                style: InnoType.deviceId(p.text, size: 30))
                            : Text('Waiting for an ID…',
                                style: InnoType.deviceId(p.muted, size: 22)),
                      ),
                      InnoIconButton(
                          icon: 'copy',
                          tooltip: 'Copy support ID',
                          size: 30,
                          onPressed: known ? onCopyId : null),
                    ]),
                    const SizedBox(height: 10),
                    Divider(height: 1, color: p.divider),
                    const SizedBox(height: 9),
                    Tooltip(
                      message: state.detail,
                      child: Row(children: [
                        InnoStatusDot(state.color(p), size: 7),
                        const SizedBox(width: 9),
                        Flexible(
                            child: Text(state.label,
                                style: InnoType.body(p.muted)
                                    .copyWith(fontSize: 13))),
                      ]),
                    ),
                  ]),
            ),
          ),
          if (notices != null) Padding(padding: h, child: notices!),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Getting connected',
                      style:
                          InnoType.subheading(p.text).copyWith(fontSize: 14.5)),
                  const SizedBox(height: 12),
                  for (final (i, s) in const [
                    (
                      'Share your ID',
                      'Give the number above to your technician.'
                    ),
                    (
                      'Review the request',
                      'Choose what the technician can access.'
                    ),
                    ('End the session', 'Disconnect whenever you need to.'),
                  ].indexed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: p.border)),
                              child: Text('${i + 1}',
                                  style: InnoType.label(p.muted)),
                            ),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(s.$1,
                                        style: InnoType.bodyStrong(p.text)),
                                    Text(s.$2,
                                        style: InnoType.body(p.muted)
                                            .copyWith(fontSize: 12.5)),
                                  ]),
                            ),
                          ]),
                    ),
                ]),
          ),
          if (phone != null &&
              phone!.isNotEmpty &&
              (onCall != null || onWhatsApp != null))
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Divider(height: 1, color: p.border),
                    const SizedBox(height: 14),
                    Text('Contact Innobrains',
                        style: InnoType.subheading(p.text)
                            .copyWith(fontSize: 14.5)),
                    const SizedBox(height: 10),
                    Row(children: [
                      if (onCall != null)
                        Expanded(
                            child: InnoSoftButton(
                                label: phone!,
                                icon: 'phone',
                                onPressed: onCall)),
                      if (onCall != null && onWhatsApp != null)
                        const SizedBox(width: 8),
                      if (onWhatsApp != null)
                        Expanded(
                            child: InnoSoftButton(
                                label: 'WhatsApp',
                                icon: 'chat',
                                onPressed: onWhatsApp)),
                    ]),
                  ]),
            ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
            decoration: BoxDecoration(
              color: p.headerFill,
              border: Border(top: BorderSide(color: p.border)),
            ),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('InnoDesk $version', style: InnoType.label(p.muted)),
                      if (footer != null) footer!,
                    ]),
              ),
              if (onQuit != null)
                Tooltip(
                  message:
                      'Closes InnoDesk. This computer stops accepting support requests.',
                  child: InnoSoftButton(label: 'Close', onPressed: onQuit),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}
