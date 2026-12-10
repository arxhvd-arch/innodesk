// Incoming request and active session panels for the connection manager window (the window the
// customer sees). Pure views; live wiring is in desktop/pages/server_page.dart.
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';
import 'inno_widgets.dart';

/// One permission row: key used with cmSwitchPermission, icon, label, explanation.
class InnoPermission {
  final String key;
  final String icon;
  final String label;
  final String detail;
  final bool enabled;
  const InnoPermission(this.key, this.icon, this.label, this.detail, this.enabled);
}

class InnoPermissionList extends StatelessWidget {
  final List<InnoPermission> permissions;
  final bool canModify;
  final void Function(String key, bool enabled) onToggle;
  const InnoPermissionList(
      {super.key,
      required this.permissions,
      required this.canModify,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Column(
      children: permissions
          .map((perm) => Container(
                padding: const EdgeInsets.symmetric(vertical: 2),
                decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: p.border))),
                child: Row(children: [
                  InnoIcon(perm.icon,
                      size: 18, color: perm.enabled ? p.primary : p.muted),
                  const SizedBox(width: InnoSpace.md),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(perm.label,
                              style: InnoType.label(p.text)
                                  .copyWith(fontWeight: FontWeight.w500)),
                          Text(perm.detail, style: InnoType.support(p.muted)),
                        ]),
                  ),
                  Semantics(
                    label: perm.label,
                    toggled: perm.enabled,
                    child: Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: perm.enabled,
                        activeColor: Colors.white,
                        activeTrackColor: p.primary,
                        onChanged: canModify
                            ? (v) => onToggle(perm.key, v)
                            : null,
                      ),
                    ),
                  ),
                ]),
              ))
          .toList(),
    );
  }
}

/// Shown while a technician waits for the customer's decision.
class InnoIncomingRequestView extends StatelessWidget {
  final String requesterName;
  final String requesterId;
  final String accessType;
  final String receivedAt;
  final int secondsLeft;
  final List<InnoPermission> permissions;
  final bool canModifyPermissions;
  final void Function(String key, bool enabled) onToggle;
  final bool canAccept; // false when the device only allows password access
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const InnoIncomingRequestView({
    super.key,
    required this.requesterName,
    required this.requesterId,
    required this.accessType,
    required this.receivedAt,
    required this.secondsLeft,
    required this.permissions,
    required this.canModifyPermissions,
    required this.onToggle,
    required this.canAccept,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final mm = (secondsLeft ~/ 60).toString();
    final ss = (secondsLeft % 60).toString().padLeft(2, '0');
    return Container(
      color: p.background,
      padding: const EdgeInsets.fromLTRB(
          InnoSpace.lg, InnoSpace.md, InnoSpace.lg, InnoSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: p.primarySurface,
                  borderRadius: BorderRadius.circular(InnoRadius.card)),
              child: InnoIcon('monitor', size: 20, color: p.primary),
            ),
            const SizedBox(width: InnoSpace.md),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Remote support request',
                        style: InnoType.cardTitle(p.text)),
                    Text('Someone wants to access this computer.',
                        style: InnoType.support(p.muted)),
                  ]),
            ),
          ]),
          const SizedBox(height: InnoSpace.md),
          InnoCard(
            padding: const EdgeInsets.symmetric(
                horizontal: InnoSpace.md, vertical: InnoSpace.sm),
            child: Column(children: [
              InnoKeyValue('Requested by', requesterName),
              InnoKeyValue('Their device ID', requesterId),
              InnoKeyValue('Access type', accessType),
              InnoKeyValue('Received', receivedAt),
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 2),
                child: Row(children: [
                  InnoIcon('warning', size: 15, color: p.warning),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                        'Identity not verified. Accept only if you are expecting Innobrains support.',
                        style: InnoType.support(p.text)),
                  ),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: InnoSpace.md),
          Text('PERMISSIONS', style: InnoType.overline(p.muted)),
          const SizedBox(height: InnoSpace.xs),
          Expanded(
            child: SingleChildScrollView(
              child: InnoPermissionList(
                  permissions: permissions,
                  canModify: canModifyPermissions,
                  onToggle: onToggle),
            ),
          ),
          const SizedBox(height: InnoSpace.sm),
          Text('This request expires in $mm:$ss if you do nothing.',
              textAlign: TextAlign.center,
              style: InnoType.support(p.muted)
                  .copyWith(fontFeatures: InnoType.tabular)),
          const SizedBox(height: InnoSpace.sm),
          Row(children: [
            Expanded(
              child: SizedBox(
                height: 38,
                child: OutlinedButton(
                    onPressed: onReject, child: const Text('Reject')),
              ),
            ),
            if (canAccept) ...[
              const SizedBox(width: InnoSpace.sm),
              Expanded(
                child: SizedBox(
                  height: 38,
                  child: ElevatedButton(
                      onPressed: onAccept, child: const Text('Accept')),
                ),
              ),
            ],
          ]),
        ],
      ),
    );
  }
}

/// Header for an accepted (or ended) session in the customer's window.
class InnoSessionHeader extends StatelessWidget {
  final String requesterName;
  final String requesterId;
  final String accessType;
  final bool ended;
  final Widget? trailing;
  const InnoSessionHeader({
    super.key,
    required this.requesterName,
    required this.requesterId,
    required this.accessType,
    required this.ended,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final c = ended ? p.muted : p.success;
    return Container(
      padding: const EdgeInsets.all(InnoSpace.md),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.border)),
      ),
      child: Row(children: [
        InnoStatusDot(c, size: 10),
        const SizedBox(width: InnoSpace.sm),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ended ? 'Session ended' : 'Remote session active',
                style: InnoType.labelStrong(p.text)),
            Text('$requesterName  ·  $requesterId  ·  $accessType',
                overflow: TextOverflow.ellipsis,
                style: InnoType.support(p.muted)),
          ]),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}
