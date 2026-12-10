// InnoDesk screens as pure views (soft style). Live data is wired in inno_live.dart; widget tests
// render these views with sample data to produce design previews.
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';
import 'inno_widgets.dart';

enum InnoConnectMode { control, viewOnly, fileTransfer }

/// Hero card: this device's real ID registered with the private server.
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
    final white70 = Colors.white.withOpacity(0.72);
    return InnoHero(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text('YOUR DEVICE ID', style: InnoType.overline(white70)),
            const Spacer(),
            InnoStatusPill(state, onHero: true),
          ]),
          const SizedBox(height: InnoSpace.md),
          SelectableText(id,
              maxLines: 1, style: InnoType.deviceId(Colors.white, size: 34)),
          const SizedBox(height: InnoSpace.xs),
          Text(deviceName.isEmpty ? 'This computer' : deviceName,
              style: InnoType.label(white70)),
          const SizedBox(height: InnoSpace.lg),
          Row(children: [
            InnoSoftButton(
                label: 'Copy ID',
                icon: 'copy',
                onHero: true,
                height: 36,
                onPressed: onCopyId),
            const SizedBox(width: InnoSpace.sm),
            if (state == InnoConnState.serviceStopped && onStartService != null)
              InnoSoftButton(
                  label: 'Start service',
                  onHero: true,
                  height: 36,
                  onPressed: onStartService),
          ]),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: InnoSpace.md, vertical: InnoSpace.sm),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(InnoRadius.control),
            ),
            child: Row(children: [
              const InnoIcon('shield', size: 15, color: Colors.white),
              const SizedBox(width: InnoSpace.sm),
              Expanded(
                child: Text(
                    approvalRequired
                        ? 'Incoming sessions need your approval'
                        : 'Incoming sessions use a password or approval',
                    style: InnoType.support(Colors.white)),
              ),
            ]),
          ),
          if (oneTimePassword != null) ...[
            const SizedBox(height: InnoSpace.sm),
            Row(children: [
              Text('One-time password', style: InnoType.support(white70)),
              const SizedBox(width: InnoSpace.sm),
              Text(oneTimePassword!,
                  style: InnoType.labelStrong(Colors.white)
                      .copyWith(fontFeatures: InnoType.tabular)),
              const Spacer(),
              if (onCopyPassword != null)
                InnoIconButton(
                    icon: 'copy',
                    tooltip: 'Copy password',
                    size: 28,
                    onHero: true,
                    onPressed: onCopyPassword),
              if (onRefreshPassword != null)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: InnoIconButton(
                      icon: 'refresh',
                      tooltip: 'New password',
                      size: 28,
                      onHero: true,
                      onPressed: onRefreshPassword),
                ),
            ]),
          ],
        ],
      ),
    );
  }
}

/// "Start a support session" card. [idField] is upstream's ID input with peer autocomplete.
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
    Widget tile(InnoConnectMode m, String icon, String label, String detail) =>
        Expanded(
          child: Tooltip(
            message: detail,
            child: InnoChoiceTile(
              icon: icon,
              label: label,
              vertical: true,
              selected: mode == m,
              onTap: () => onModeChanged(m),
            ),
          ),
        );
    return InnoCard(
      title: 'Start a support session',
      subtitle: 'Enter the ID shown on the customer\'s InnoDesk screen.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InnoIdInputFrame(child: idField),
          const SizedBox(height: InnoSpace.md),
          Row(children: [
            tile(InnoConnectMode.control, 'mouse', 'Control', 'Mouse and keyboard'),
            const SizedBox(width: InnoSpace.sm),
            tile(InnoConnectMode.viewOnly, 'eye', 'View only', 'Screen only'),
            const SizedBox(width: InnoSpace.sm),
            tile(InnoConnectMode.fileTransfer, 'folder', 'Files', 'Transfer files only'),
          ]),
          const SizedBox(height: InnoSpace.lg),
          Row(children: [
            InnoIcon('lock', size: 15, color: p.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text('The customer approves every session.',
                  style: InnoType.support(p.muted)),
            ),
            InnoPrimaryButton(
                label: 'Connect', icon: 'arrow-right', onPressed: onConnect),
          ]),
        ],
      ),
    );
  }
}

/// Large, soft input frame around the ID field (the field itself draws no border).
class InnoIdInputFrame extends StatelessWidget {
  final Widget child;
  const InnoIdInputFrame({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      height: 54,
      padding: const EdgeInsets.only(left: InnoSpace.md),
      decoration: BoxDecoration(
        color: p.surfaceSunken,
        borderRadius: BorderRadius.circular(InnoRadius.control + 2),
      ),
      child: Row(children: [
        InnoIcon('monitor', size: 20, color: p.primary),
        const SizedBox(width: InnoSpace.sm),
        Expanded(
          child: Theme(
            data: Theme.of(context).copyWith(
              inputDecorationTheme: const InputDecorationTheme(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
              ),
            ),
            child: child,
          ),
        ),
      ]),
    );
  }
}

enum InnoNavTarget { home, settings, about }

/// Support edition shell: soft side navigation on the canvas + page.
class InnoSupportShell extends StatelessWidget {
  final InnoNavTarget selected;
  final ValueChanged<InnoNavTarget> onNavigate;
  final String version;
  final Widget child;
  /// Staff account card (inno_account_views.dart); replaces the network card when given.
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
    return Container(
      color: p.background,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 216,
            color: p.sidebar,
            padding: const EdgeInsets.fromLTRB(
                InnoSpace.lg, InnoSpace.xl, InnoSpace.md, InnoSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 6, bottom: InnoSpace.xxl),
                  child: Align(
                      alignment: Alignment.centerLeft,
                      child: InnoLogo(height: 38)),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8, bottom: InnoSpace.sm),
                  child: Text('WORKSPACE', style: InnoType.overline(p.subtle)),
                ),
                InnoNavItem(
                    icon: 'home',
                    label: 'Home',
                    selected: selected == InnoNavTarget.home,
                    onTap: () => onNavigate(InnoNavTarget.home)),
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
                if (account != null) account! else Container(
                  padding: const EdgeInsets.all(InnoSpace.md),
                  decoration: BoxDecoration(
                    color: p.primarySurface,
                    borderRadius: BorderRadius.circular(InnoRadius.control + 2),
                  ),
                  child: Row(children: [
                    InnoIcon('shield', size: 16, color: p.primary),
                    const SizedBox(width: InnoSpace.sm),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Private network',
                                style: InnoType.labelStrong(p.text)
                                    .copyWith(fontSize: 12)),
                            Text('Version $version',
                                style: InnoType.support(p.muted)
                                    .copyWith(fontSize: 11)),
                          ]),
                    ),
                  ]),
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

/// Support edition home page.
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(
          InnoSpace.sm, InnoSpace.xl, InnoSpace.xl, InnoSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Remote support', style: InnoType.pageTitle(p.text)),
          const SizedBox(height: 2),
          Text('Connect to Innobrains customers over the private network.',
              style: InnoType.label(p.muted)),
          if (notices != null) notices!,
          const SizedBox(height: InnoSpace.xl - 4),
          LayoutBuilder(builder: (context, c) {
            if (c.maxWidth >= 680) {
              return SizedBox(
                height: 306,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 318, child: deviceCard),
                    const SizedBox(width: InnoSpace.lg + 2),
                    Expanded(child: connectCard),
                  ],
                ),
              );
            }
            return Column(children: [
              SizedBox(height: 306, child: deviceCard),
              const SizedBox(height: InnoSpace.lg),
              connectCard,
            ]);
          }),
          const SizedBox(height: InnoSpace.xl),
          Row(children: [
            Text('Recent devices', style: InnoType.cardTitle(p.text)),
            const SizedBox(width: InnoSpace.sm),
            Text('Click to fill the ID · double-click to connect',
                style: InnoType.support(p.subtle)),
          ]),
          const SizedBox(height: InnoSpace.md),
          Expanded(child: peers),
        ],
      ),
    );
  }
}

/// Grid of recent devices, or an empty state.
class InnoPeerGrid extends StatelessWidget {
  final List<Widget> tiles;
  const InnoPeerGrid({super.key, required this.tiles});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    if (tiles.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const InnoIllustration('empty_sessions', width: 150),
          const SizedBox(height: InnoSpace.sm),
          Text('No recent devices yet', style: InnoType.labelStrong(p.text)),
          Text('Devices you connect to appear here.',
              style: InnoType.support(p.muted)),
        ]),
      );
    }
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
      return GridView.count(
        padding: const EdgeInsets.only(bottom: InnoSpace.lg, top: 2),
        crossAxisCount: cols,
        crossAxisSpacing: InnoSpace.md,
        mainAxisSpacing: InnoSpace.md,
        childAspectRatio: (c.maxWidth / cols) / 66,
        children: tiles,
      );
    });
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
          // Hero header with the ID card overlapping it.
          Stack(clipBehavior: Clip.none, children: [
            InnoHero(
              radius: const BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28)),
              padding: const EdgeInsets.fromLTRB(
                  InnoSpace.xl, InnoSpace.lg, InnoSpace.xl, 92),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const InnoLogo(height: 30, onDark: true),
                      const Spacer(),
                      InnoStatusPill(state, onHero: true),
                    ]),
                    const SizedBox(height: InnoSpace.lg),
                    Text('Remote support',
                        style: InnoType.pageTitle(Colors.white)
                            .copyWith(fontSize: 20)),
                    const SizedBox(height: 2),
                    Text(
                        'Let an Innobrains technician help you on this computer.',
                        style: InnoType.label(Colors.white.withOpacity(0.78))),
                  ]),
            ),
            Positioned(
              left: InnoSpace.lg,
              right: InnoSpace.lg,
              bottom: -70,
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                    InnoSpace.xl, InnoSpace.lg, InnoSpace.xl, InnoSpace.lg),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(InnoRadius.hero),
                  boxShadow: p.liftShadow,
                  border: p.dark ? Border.all(color: p.hairline) : null,
                ),
                child: Column(children: [
                  Text('YOUR SUPPORT ID', style: InnoType.overline(p.muted)),
                  const SizedBox(height: 6),
                  SelectableText(id,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: InnoType.deviceId(p.text, size: 34)),
                  const SizedBox(height: InnoSpace.md),
                  SizedBox(
                    width: double.infinity,
                    child: InnoPrimaryButton(
                        label: 'Copy ID', icon: 'copy', onPressed: onCopyId),
                  ),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 70 + InnoSpace.xl),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: InnoSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _InnoSteps(steps: [
                  ('Share your ID', 'Tell this ID to your Innobrains technician.'),
                  ('Approve the request',
                      'You choose what they can do. Nothing is shared before you accept.'),
                  ('Stay in control', 'End the session at any time.'),
                ]),
                if (notices != null) notices!,
                if (phone != null && phone!.isNotEmpty) ...[
                  const SizedBox(height: InnoSpace.lg),
                  Text('NEED HELP? CONTACT INNOBRAINS',
                      style: InnoType.overline(p.muted)),
                  const SizedBox(height: InnoSpace.sm),
                  Row(children: [
                    if (onCall != null)
                      Expanded(
                        child: InnoSoftButton(
                            label: phone!,
                            icon: 'phone',
                            color: p.primary,
                            onPressed: onCall),
                      ),
                    if (onCall != null && onWhatsApp != null)
                      const SizedBox(width: InnoSpace.sm),
                    if (onWhatsApp != null)
                      Expanded(
                        child: InnoSoftButton(
                            label: 'WhatsApp',
                            icon: 'whatsapp',
                            color: InnoColors.whatsapp,
                            onPressed: onWhatsApp),
                      ),
                  ]),
                ],
                const SizedBox(height: InnoSpace.lg),
                Row(children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('InnoDesk $version', style: InnoType.support(p.subtle)),
                    if (footer != null) footer!,
                  ]),
                  const Spacer(),
                  if (onQuit != null)
                    Tooltip(
                      message: 'Closes InnoDesk. This computer stops accepting support requests.',
                      child: InnoSoftButton(
                          label: 'Close InnoDesk',
                          icon: 'power',
                          height: 34,
                          onPressed: onQuit),
                    ),
                ]),
                const SizedBox(height: InnoSpace.lg),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InnoSteps extends StatelessWidget {
  final List<(String, String)> steps;
  const _InnoSteps({required this.steps});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child:
                Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Column(children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: p.primarySurface, shape: BoxShape.circle),
                  child: Text('${i + 1}',
                      style: InnoType.support(p.primary)
                          .copyWith(fontWeight: FontWeight.w700)),
                ),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        color: p.primarySurface),
                  ),
              ]),
              const SizedBox(width: InnoSpace.md),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                      bottom: i < steps.length - 1 ? InnoSpace.md : 0, top: 2),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].$1, style: InnoType.labelStrong(p.text)),
                        Text(steps[i].$2, style: InnoType.support(p.muted)),
                      ]),
                ),
              ),
            ]),
          ),
      ],
    );
  }
}
