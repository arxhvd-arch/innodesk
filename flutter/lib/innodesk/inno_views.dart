// InnoDesk screens as pure views. Live data is wired in inno_live.dart; widget tests render these
// views with sample data to produce design previews.
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';
import 'inno_widgets.dart';

enum InnoConnectMode { control, viewOnly, fileTransfer }

/// "This device" card: the real device ID registered with the private server.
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
    return InnoCard(
      title: 'This device',
      trailing: InnoStatusPill(state),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('DEVICE ID', style: InnoType.overline(p.muted)),
          const SizedBox(height: InnoSpace.xs),
          Row(children: [
            Expanded(
              child: SelectableText(
                id,
                maxLines: 1,
                style: InnoType.deviceId(p.text, size: 30),
              ),
            ),
            InnoIconButton(
                icon: 'copy', tooltip: 'Copy device ID', onPressed: onCopyId),
          ]),
          const SizedBox(height: InnoSpace.md),
          Divider(color: p.border, height: 1),
          const SizedBox(height: InnoSpace.sm),
          InnoKeyValue('Device name', deviceName),
          InnoKeyValue(
              'Incoming access',
              approvalRequired
                  ? 'Approval required'
                  : 'Password or approval'),
          if (oneTimePassword != null)
            InnoKeyValue(
              'One-time password',
              oneTimePassword!,
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                if (onCopyPassword != null)
                  InnoIconButton(
                      icon: 'copy',
                      tooltip: 'Copy password',
                      size: 28,
                      onPressed: onCopyPassword),
                if (onRefreshPassword != null)
                  InnoIconButton(
                      icon: 'refresh',
                      tooltip: 'New password',
                      size: 28,
                      onPressed: onRefreshPassword),
              ]),
            ),
          if (state == InnoConnState.serviceStopped && onStartService != null)
            Padding(
              padding: const EdgeInsets.only(top: InnoSpace.sm),
              child: Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton(
                    onPressed: onStartService,
                    child: const Text('Start service')),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Connect to a remote device" card. [idField] is upstream's ID input with peer autocomplete.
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
      title: 'Connect to a remote device',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Remote device ID', style: InnoType.label(p.muted)),
          const SizedBox(height: InnoSpace.xs),
          idField,
          const SizedBox(height: InnoSpace.md),
          InnoSegmented<InnoConnectMode>(
            value: mode,
            onChanged: onModeChanged,
            options: const [
              (InnoConnectMode.control, 'mouse', 'Remote control'),
              (InnoConnectMode.viewOnly, 'eye', 'View only'),
              (InnoConnectMode.fileTransfer, 'folder', 'File transfer'),
            ],
          ),
          const SizedBox(height: InnoSpace.md),
          Row(children: [
            InnoIcon('shield', size: 16, color: p.muted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                  'The person at the remote device must approve the session.',
                  style: InnoType.support(p.muted)),
            ),
            const SizedBox(width: InnoSpace.md),
            SizedBox(
              height: 36,
              child: ElevatedButton.icon(
                onPressed: onConnect,
                icon: const InnoIcon('connect', size: 16, color: Colors.white),
                label: const Text('Connect'),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

enum InnoNavTarget { home, settings, about }

/// Support edition shell: side navigation + page.
class InnoSupportShell extends StatelessWidget {
  final InnoNavTarget selected;
  final ValueChanged<InnoNavTarget> onNavigate;
  final String version;
  final Widget child;

  const InnoSupportShell({
    super.key,
    required this.selected,
    required this.onNavigate,
    required this.version,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: 208,
          decoration: BoxDecoration(
            color: p.sidebar,
            border: Border(right: BorderSide(color: p.border)),
          ),
          padding: const EdgeInsets.fromLTRB(
              InnoSpace.md, InnoSpace.lg, InnoSpace.md, InnoSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: InnoSpace.xl),
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: InnoLogo(height: 34)),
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
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text('Version $version',
                    style: InnoType.support(p.muted)),
              ),
            ],
          ),
        ),
        Expanded(child: Container(color: p.background, child: child)),
      ],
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
          InnoSpace.xl, InnoSpace.xl, InnoSpace.xl, InnoSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Home', style: InnoType.pageTitle(p.text)),
          const SizedBox(height: 2),
          Text('Provide remote support to Innobrains customers.',
              style: InnoType.label(p.muted)),
          if (notices != null) notices!,
          const SizedBox(height: InnoSpace.lg),
          LayoutBuilder(builder: (context, c) {
            // Side by side when there is room, stacked in a narrow window.
            if (c.maxWidth >= 680) {
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: 330, child: deviceCard),
                    const SizedBox(width: InnoSpace.lg),
                    Expanded(child: connectCard),
                  ],
                ),
              );
            }
            return Column(children: [
              deviceCard,
              const SizedBox(height: InnoSpace.lg),
              connectCard,
            ]);
          }),
          const SizedBox(height: InnoSpace.lg),
          Expanded(
            child: InnoCard(
              title: 'Recent and saved devices',
              padding: const EdgeInsets.fromLTRB(
                  InnoSpace.lg, InnoSpace.lg, InnoSpace.sm, InnoSpace.sm),
              child: Expanded(child: peers),
            ),
          ),
        ],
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
  final List<(String, String, String)> contacts; // icon, label, value (non-empty only)
  final Widget? footer;
  final Widget? notices;

  const InnoQuickSupportView({
    super.key,
    required this.id,
    required this.state,
    required this.onCopyId,
    required this.version,
    this.contacts = const [],
    this.footer,
    this.notices,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      width: 360,
      color: p.background,
      padding: const EdgeInsets.fromLTRB(
          InnoSpace.xl, InnoSpace.lg, InnoSpace.xl, InnoSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
              alignment: Alignment.centerLeft, child: InnoLogo(height: 34)),
          const SizedBox(height: InnoSpace.lg),
          InnoCard(
            padding: const EdgeInsets.all(InnoSpace.xl),
            child: Column(children: [
              Text('YOUR SUPPORT ID', style: InnoType.overline(p.muted)),
              const SizedBox(height: InnoSpace.sm),
              SelectableText(id,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  style: InnoType.deviceId(p.text, size: 34)),
              const SizedBox(height: InnoSpace.lg),
              SizedBox(
                width: double.infinity,
                height: 38,
                child: ElevatedButton.icon(
                  onPressed: onCopyId,
                  icon: const InnoIcon('copy', size: 16, color: Colors.white),
                  label: const Text('Copy ID'),
                ),
              ),
              const SizedBox(height: InnoSpace.md),
              InnoStatusPill(state),
            ]),
          ),
          const SizedBox(height: InnoSpace.lg),
          _step(p, '1', 'Give this ID to your Innobrains support technician.'),
          _step(p, '2',
              'When they connect, you will see a request. Nothing is shared until you accept it.'),
          _step(p, '3',
              'You can end the session at any time from the session window.'),
          if (notices != null) notices!,
          if (contacts.isNotEmpty) ...[
            const SizedBox(height: InnoSpace.md),
            InnoCard(
              title: 'Contact Innobrains support',
              padding: const EdgeInsets.all(InnoSpace.md),
              child: Column(
                children: contacts
                    .map((c) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(children: [
                            InnoIcon(c.$1, size: 16, color: p.muted),
                            const SizedBox(width: InnoSpace.sm),
                            SizedBox(
                                width: 72,
                                child: Text(c.$2,
                                    style: InnoType.support(p.muted))),
                            Expanded(
                                child: SelectableText(c.$3,
                                    style: InnoType.label(p.text))),
                          ]),
                        ))
                    .toList(),
              ),
            ),
          ],
          const SizedBox(height: InnoSpace.lg),
          Row(children: [
            Text('Version $version', style: InnoType.support(p.muted)),
            const Spacer(),
            if (footer != null) footer!,
          ]),
        ],
      ),
    );
  }

  Widget _step(InnoPalette p, String n, String text) => Padding(
        padding: const EdgeInsets.only(bottom: InnoSpace.sm),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: p.primarySurface, shape: BoxShape.circle),
            child: Text(n,
                style: InnoType.support(p.primary)
                    .copyWith(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: InnoSpace.sm),
          Expanded(child: Text(text, style: InnoType.label(p.text))),
        ]),
      );
}
