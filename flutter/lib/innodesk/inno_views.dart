// InnoDesk screens as pure views (compact, AgroPOS-family style). Live data is wired in
// inno_live.dart; widget tests render these views with sample data to produce design previews.
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_motion.dart';
import 'inno_tokens.dart';
import 'inno_widgets.dart';

enum InnoConnectMode { control, viewOnly, fileTransfer }

/// Copy button that confirms with a check ("Copied") for a moment.
class InnoCopyButton extends StatefulWidget {
  final String label;
  final VoidCallback onCopy;
  final bool primary;
  final bool onHero;
  final double height;
  const InnoCopyButton(
      {super.key,
      required this.label,
      required this.onCopy,
      this.primary = false,
      this.onHero = false,
      this.height = 36});

  @override
  State<InnoCopyButton> createState() => _InnoCopyButtonState();
}

class _InnoCopyButtonState extends State<InnoCopyButton> {
  bool _done = false;

  void _tap() {
    widget.onCopy();
    setState(() => _done = true);
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _done = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final label = _done ? 'Copied' : widget.label;
    final icon = _done ? 'check' : 'copy';
    return AnimatedSwitcher(
      duration: InnoMotionSpec.fast,
      layoutBuilder: (current, previous) => Stack(
          fit: StackFit.passthrough,
          alignment: Alignment.center,
          children: [...previous, if (current != null) current]),
      transitionBuilder: (c, a) => FadeTransition(opacity: a, child: c),
      child: KeyedSubtree(
        key: ValueKey(_done),
        child: widget.primary
            ? InnoPrimaryButton(
                label: label,
                icon: icon,
                height: widget.height,
                onPressed: _tap)
            : InnoSoftButton(
                label: label,
                icon: icon,
                height: widget.height,
                onHero: widget.onHero,
                color: _done ? p.success : null,
                onPressed: _tap),
      ),
    );
  }
}

/// This device: a compact strip with the ID registered with the private server.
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
    Widget divider() => Container(
        width: 1,
        height: 34,
        margin: const EdgeInsets.symmetric(horizontal: 16),
        color: p.hairline);
    return InnoCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      child: Row(children: [
        const InnoIconTile('monitor', size: 38),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('YOUR DEVICE ID', style: InnoType.overline(p.subtle)),
            const SizedBox(height: 2),
            InnoRollingId(id, style: InnoType.deviceId(p.text, size: 22)),
          ],
        ),
        const SizedBox(width: 10),
        InnoCopyButton(label: 'Copy', height: 30, onCopy: onCopyId),
        divider(),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(children: [
                InnoStatusPill(state),
                if (state == InnoConnState.serviceStopped &&
                    onStartService != null) ...[
                  const SizedBox(width: 8),
                  InnoSoftButton(
                      label: 'Start service',
                      icon: 'power',
                      height: 26,
                      color: p.primary,
                      onPressed: onStartService),
                ],
              ]),
              const SizedBox(height: 5),
              Row(children: [
                InnoIcon('shield', size: 13, color: p.subtle),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                      '${deviceName.isEmpty ? 'This computer' : deviceName}  ·  '
                      '${approvalRequired ? 'Incoming sessions need your approval' : 'Password or approval'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: InnoType.support(p.muted)),
                ),
              ]),
            ],
          ),
        ),
        if (oneTimePassword != null) ...[
          divider(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('ONE-TIME PASSWORD', style: InnoType.overline(p.subtle)),
              Text(oneTimePassword!,
                  style: InnoType.labelStrong(p.text)
                      .copyWith(fontFeatures: InnoType.tabular)),
            ],
          ),
          if (onCopyPassword != null)
            InnoIconButton(
                icon: 'copy',
                tooltip: 'Copy password',
                onPressed: onCopyPassword),
          if (onRefreshPassword != null)
            InnoIconButton(
                icon: 'refresh',
                tooltip: 'New password',
                onPressed: onRefreshPassword),
        ],
      ]),
    );
  }
}

/// Segmented control with a sliding filled thumb (connection mode).
class InnoModeSegment extends StatelessWidget {
  final InnoConnectMode mode;
  final ValueChanged<InnoConnectMode> onChanged;
  final double height;
  const InnoModeSegment(
      {super.key,
      required this.mode,
      required this.onChanged,
      this.height = 40});

  static const _items = [
    (InnoConnectMode.control, 'mouse', 'Control', 'Mouse and keyboard'),
    (InnoConnectMode.viewOnly, 'eye', 'View only', 'Screen only'),
    (InnoConnectMode.fileTransfer, 'folder', 'Files', 'Transfer files only'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final idx = _items.indexWhere((e) => e.$1 == mode);
    return Container(
      height: height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.surfaceSunken,
        borderRadius: BorderRadius.circular(InnoRadius.control + 1),
        border: Border.all(color: p.border),
      ),
      child: Stack(children: [
        AnimatedAlign(
          duration: InnoMotionSpec.medium,
          curve: InnoMotionSpec.ease,
          alignment: Alignment(-1 + idx * 1.0, 0),
          child: FractionallySizedBox(
            widthFactor: 1 / 3,
            heightFactor: 1,
            child: Container(
              decoration: BoxDecoration(
                color: p.dark ? p.primary : InnoColors.ink2,
                borderRadius: BorderRadius.circular(InnoRadius.control - 1),
              ),
            ),
          ),
        ),
        Positioned.fill(
            child: Row(children: [
          for (final it in _items)
            Expanded(
              child: Tooltip(
                message: it.$4,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(it.$1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InnoIcon(it.$2,
                            size: 14,
                            color: it.$1 == mode ? Colors.white : p.muted),
                        const SizedBox(width: 6),
                        AnimatedDefaultTextStyle(
                          duration: InnoMotionSpec.fast,
                          style: InnoType.labelStrong(
                                  it.$1 == mode ? Colors.white : p.muted)
                              .copyWith(fontSize: 12.5),
                          child: Text(it.$3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ])),
      ]),
    );
  }
}

/// "Start a support session" panel: ID, mode and Connect in one row.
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
    return InnoCard(
      title: 'Start a support session',
      subtitle: 'Enter the ID from the customer\'s InnoDesk screen',
      icon: 'headset',
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        InnoIcon('lock', size: 13, color: p.subtle),
        const SizedBox(width: 5),
        Text('Customer approves every session',
            style: InnoType.support(p.subtle)),
      ]),
      child: LayoutBuilder(builder: (context, c) {
        final segment = SizedBox(
            width: 300,
            child: InnoModeSegment(mode: mode, onChanged: onModeChanged));
        final button = InnoPrimaryButton(
            label: 'Connect',
            icon: 'arrow-right',
            height: 40,
            onPressed: onConnect);
        if (c.maxWidth >= 680) {
          return Row(children: [
            Expanded(child: InnoIdInputFrame(child: idField)),
            const SizedBox(width: 10),
            segment,
            const SizedBox(width: 10),
            button,
          ]);
        }
        return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InnoIdInputFrame(child: idField),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: segment),
                const SizedBox(width: 10),
                button
              ]),
            ]);
      }),
    );
  }
}

/// Input frame (AgroPOS style): white, 1 px border, prefix icon; the border turns cobalt with a
/// soft ring on focus. The field itself draws no border.
class InnoFocusFrame extends StatefulWidget {
  final Widget child;
  final String icon;
  final double height;
  final Widget? trailing;
  const InnoFocusFrame(
      {super.key,
      required this.child,
      required this.icon,
      this.height = 40,
      this.trailing});

  @override
  State<InnoFocusFrame> createState() => _InnoFocusFrameState();
}

class _InnoFocusFrameState extends State<InnoFocusFrame> {
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (f) => setState(() => _focus = f),
      child: AnimatedContainer(
        duration: InnoMotionSpec.fast,
        height: widget.height,
        padding: const EdgeInsets.only(left: 12, right: 4),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(InnoRadius.control),
          border: Border.all(
              color: _focus ? p.primary : p.border, width: _focus ? 1.4 : 1),
          boxShadow: _focus
              ? [
                  BoxShadow(
                      color: p.primary.withOpacity(0.12),
                      blurRadius: 0,
                      spreadRadius: 3)
                ]
              : null,
        ),
        child: Row(children: [
          InnoIcon(widget.icon, size: 16, color: _focus ? p.primary : p.subtle),
          const SizedBox(width: 10),
          Expanded(
            child: Theme(
              data: Theme.of(context).copyWith(
                inputDecorationTheme: const InputDecorationTheme(
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
              ),
              child: widget.child,
            ),
          ),
          if (widget.trailing != null) widget.trailing!,
        ]),
      ),
    );
  }
}

/// The ID input on the connect panel.
class InnoIdInputFrame extends StatelessWidget {
  final Widget child;
  const InnoIdInputFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) =>
      InnoFocusFrame(icon: 'monitor', height: 40, child: child);
}

/// Text style for the remote ID field (upstream's TextField in connection_page.dart).
TextStyle innoIdFieldStyle(BuildContext context) =>
    InnoType.deviceId(InnoPalette.of(context).text, size: 15)
        .copyWith(letterSpacing: 0.3, height: 1.3, fontWeight: FontWeight.w600);

enum InnoNavTarget { home, settings, about }

/// Support edition shell: solid navy sidebar (AgroPOS layout) + page.
class InnoSupportShell extends StatelessWidget {
  final InnoNavTarget selected;
  final ValueChanged<InnoNavTarget> onNavigate;
  final String version;
  final Widget child;

  /// Staff account card (inno_account_views.dart); replaces the version card when given.
  final Widget? account;

  const InnoSupportShell({
    super.key,
    required this.selected,
    required this.onNavigate,
    required this.version,
    required this.child,
    this.account,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    Widget section(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 6, 6),
          child: Row(children: [
            Text(t, style: InnoType.overline(InnoColors.onInkSubtle)),
            const SizedBox(width: 8),
            const Expanded(child: Divider(color: Color(0x1FFFFFFF), height: 1)),
          ]),
        );
    return Container(
      color: p.background,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [InnoColors.ink2, InnoColors.ink],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.centerLeft,
                  color: const Color(0x14000000),
                  child: const InnoLogo(height: 30, onDark: true),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        section('WORKSPACE'),
                        InnoNavItem(
                            icon: 'home',
                            label: 'Remote support',
                            selected: selected == InnoNavTarget.home,
                            onTap: () => onNavigate(InnoNavTarget.home)),
                        section('SYSTEM'),
                        InnoNavItem(
                            icon: 'settings',
                            label: 'Settings',
                            selected: selected == InnoNavTarget.settings,
                            onTap: () => onNavigate(InnoNavTarget.settings)),
                        InnoNavItem(
                            icon: 'info',
                            label: 'About',
                            selected: selected == InnoNavTarget.about,
                            onTap: () => onNavigate(InnoNavTarget.about)),
                        const Spacer(),
                        if (account != null)
                          account!
                        else
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0x0FFFFFFF),
                              borderRadius:
                                  BorderRadius.circular(InnoRadius.control + 2),
                            ),
                            child: Row(children: [
                              const InnoIcon('shield',
                                  size: 15, color: InnoColors.onInkMuted),
                              const SizedBox(width: 8),
                              Text('Private network · $version',
                                  style:
                                      InnoType.support(InnoColors.onInkMuted)),
                            ]),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// Page header bar (white, bottom border): title, subtitle, trailing chips.
class InnoPageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? trailing;
  const InnoPageHeader(
      {super.key, required this.title, required this.subtitle, this.trailing});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: InnoType.pageTitle(p.text)),
              Text(subtitle, style: InnoType.support(p.muted)),
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

/// Support edition home page: header, session panel, device strip, recent devices table.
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
    final p = InnoPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InnoPageHeader(
          title: 'Remote support',
          subtitle: 'Connect to Innobrains customers over the private network',
          trailing:
              InnoChip('Encrypted sessions', icon: 'lock', color: p.primary),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (notices != null) notices!,
                InnoEntrance(child: connectCard),
                const SizedBox(height: 12),
                InnoEntrance(
                    delay: const Duration(milliseconds: 60), child: deviceCard),
                const SizedBox(height: 12),
                Expanded(
                  child: InnoEntrance(
                    delay: const Duration(milliseconds: 120),
                    child: Container(
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(InnoRadius.card),
                        border: Border.all(color: p.border),
                        boxShadow: p.softShadow,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            child: Row(children: [
                              Text('Recent devices',
                                  style: InnoType.cardTitle(p.text)),
                              const Spacer(),
                              Text(
                                  'Click to fill the ID  ·  double-click to connect',
                                  style: InnoType.support(p.subtle)),
                            ]),
                          ),
                          Container(
                            height: 32,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            color: p.surfaceSunken,
                            child: Row(children: [
                              const SizedBox(width: 40),
                              Expanded(flex: 5, child: _th(context, 'DEVICE')),
                              Expanded(flex: 3, child: _th(context, 'ID')),
                              Expanded(
                                  flex: 2, child: _th(context, 'PLATFORM')),
                              SizedBox(
                                  width: 86, child: _th(context, 'STATUS')),
                              const SizedBox(width: 78),
                            ]),
                          ),
                          Expanded(child: peers),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _th(BuildContext context, String t) =>
      Text(t, style: InnoType.overline(InnoPalette.of(context).subtle));
}

/// Recent devices as table rows, or an empty state.
class InnoPeerGrid extends StatelessWidget {
  final List<Widget> tiles;
  const InnoPeerGrid({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    if (tiles.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          InnoIconTile('history', size: 40, color: p.subtle),
          const SizedBox(height: 10),
          Text('No recent devices yet', style: InnoType.labelStrong(p.text)),
          const SizedBox(height: 2),
          Text('Customers you connect to appear here.',
              style: InnoType.support(p.muted)),
        ]),
      );
    }
    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: tiles.length,
      itemBuilder: (context, i) => InnoEntrance(
          delay: Duration(milliseconds: 150 + 35 * i),
          offset: 6,
          child: tiles[i]),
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
    return Container(
      width: 380,
      color: p.background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Navy header band (AgroPOS "Order Summary" style).
          InnoAurora(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const InnoLogo(height: 24, onDark: true),
                    const Spacer(),
                    InnoStatusPill(state, onHero: true),
                  ]),
                  const SizedBox(height: 12),
                  Text('Remote support by Innobrains',
                      style: InnoType.cardTitle(Colors.white)
                          .copyWith(fontSize: 15)),
                  const SizedBox(height: 1),
                  Text(
                      'Share your ID with the technician. You approve everything.',
                      style: InnoType.support(InnoColors.onInkMuted)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
            child: InnoEntrance(
              child: InnoCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(children: [
                  Text('YOUR SUPPORT ID', style: InnoType.overline(p.subtle)),
                  const SizedBox(height: 4),
                  InnoRollingId(id,
                      align: TextAlign.center,
                      style: InnoType.deviceId(p.text, size: 32)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: InnoCopyButton(
                        label: 'Copy ID',
                        primary: true,
                        height: 38,
                        onCopy: onCopyId),
                  ),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: InnoEntrance(
              delay: const Duration(milliseconds: 80),
              child: InnoCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: const _InnoSteps(steps: [
                  (
                    'copy',
                    'Share your ID',
                    'Tell this ID to your Innobrains technician.'
                  ),
                  (
                    'shield',
                    'Approve the request',
                    'You choose what they can do. Nothing is shared before you accept.'
                  ),
                  ('power', 'Stay in control', 'End the session at any time.'),
                ]),
              ),
            ),
          ),
          if (notices != null)
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: notices!),
          if (phone != null && phone!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Row(children: [
                if (onCall != null)
                  Expanded(
                    child: InnoSoftButton(
                        label: phone!,
                        icon: 'phone',
                        color: p.primary,
                        onPressed: onCall),
                  ),
                if (onCall != null && onWhatsApp != null)
                  const SizedBox(width: 8),
                if (onWhatsApp != null)
                  Expanded(
                    child: InnoSoftButton(
                        label: 'WhatsApp',
                        icon: 'whatsapp',
                        color: InnoColors.whatsapp,
                        onPressed: onWhatsApp),
                  ),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
            child: Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('InnoDesk $version', style: InnoType.support(p.subtle)),
                if (footer != null) footer!,
              ]),
              const Spacer(),
              if (onQuit != null)
                Tooltip(
                  message:
                      'Closes InnoDesk. This computer stops accepting support requests.',
                  child: InnoSoftButton(
                      label: 'Close InnoDesk',
                      icon: 'power',
                      height: 32,
                      onPressed: onQuit),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _InnoSteps extends StatelessWidget {
  final List<(String, String, String)> steps;
  const _InnoSteps({required this.steps});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i < steps.length - 1 ? 10 : 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              InnoIconTile(steps[i].$1, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(steps[i].$2, style: InnoType.labelStrong(p.text)),
                      Text(steps[i].$3,
                          style: InnoType.support(p.muted)
                              .copyWith(fontSize: 11.5)),
                    ]),
              ),
            ]),
          ),
      ],
    );
  }
}
