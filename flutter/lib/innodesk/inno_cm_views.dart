// Incoming request and active session panels for the connection manager window (the window the
// customer sees). Pure views; live wiring is in desktop/pages/server_page.dart.
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';
import 'inno_widgets.dart';

/// One permission: key used with cmSwitchPermission, icon, label, explanation.
class InnoPermission {
  final String key;
  final String icon;
  final String label;
  final String detail;
  final bool enabled;
  const InnoPermission(
      this.key, this.icon, this.label, this.detail, this.enabled);
}

/// Permissions as a grid of toggle tiles.
class InnoPermissionGrid extends StatelessWidget {
  final List<InnoPermission> permissions;
  final bool canModify;
  final void Function(String key, bool enabled) onToggle;
  const InnoPermissionGrid(
      {super.key,
      required this.permissions,
      required this.canModify,
      required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: permissions
          .map((perm) => Padding(
                padding: const EdgeInsets.only(bottom: InnoSpace.sm),
                child: InnoChoiceTile(
                  icon: perm.icon,
                  label: perm.label,
                  detail: perm.detail,
                  selected: perm.enabled,
                  enabled: canModify,
                  checkmark: true,
                  onCanvas: true,
                  onTap: () => onToggle(perm.key, !perm.enabled),
                ),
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
  final int totalSeconds;
  final List<InnoPermission> permissions;
  final bool canModifyPermissions;
  final void Function(String key, bool enabled) onToggle;
  final bool canAccept; // false when the device only allows password access
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final InnoVerifyState verify;
  final String verifiedName;
  final String verifiedRole;

  const InnoIncomingRequestView({
    super.key,
    required this.requesterName,
    required this.requesterId,
    required this.accessType,
    required this.receivedAt,
    required this.secondsLeft,
    this.totalSeconds = 60,
    required this.permissions,
    required this.canModifyPermissions,
    required this.onToggle,
    required this.canAccept,
    required this.onAccept,
    required this.onReject,
    this.verify = InnoVerifyState.notVerified,
    this.verifiedName = '',
    this.verifiedRole = '',
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final verified = verify == InnoVerifyState.verified;
    final shownName =
        verified && verifiedName.isNotEmpty ? verifiedName : requesterName;
    final mm = (secondsLeft ~/ 60).toString();
    final ss = (secondsLeft % 60).toString().padLeft(2, '0');
    final verb = switch (accessType) {
      'File transfer' => 'wants to transfer files with this computer',
      'View camera' => 'wants to view this computer\'s camera',
      'Terminal' => 'wants to open a terminal on this computer',
      'TCP tunnel' => 'wants to open a network tunnel to this computer',
      _ => 'wants to connect to this computer',
    };
    return Container(
      color: p.background,
      padding: const EdgeInsets.fromLTRB(
          InnoSpace.lg, InnoSpace.lg, InnoSpace.lg, InnoSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(
                InnoSpace.lg, InnoSpace.lg, InnoSpace.lg, InnoSpace.md),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(InnoRadius.card),
              border: verified
                  ? Border.all(color: p.success.withOpacity(0.45), width: 1.4)
                  : (p.dark ? Border.all(color: p.hairline) : null),
              boxShadow: p.softShadow,
            ),
            child: Column(children: [
              Stack(clipBehavior: Clip.none, children: [
                InnoCountdownAvatar(
                    name: shownName,
                    fraction: secondsLeft / totalSeconds,
                    size: 48),
                if (verified)
                  Positioned(
                    right: -2,
                    bottom: -2,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                          color: p.surface, shape: BoxShape.circle),
                      child: InnoIcon('verified', size: 20, color: p.success),
                    ),
                  ),
              ]),
              const SizedBox(height: InnoSpace.sm),
              Text(shownName,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.cardTitle(p.text).copyWith(fontSize: 16)),
              Text(
                  verified && verifiedRole.isNotEmpty
                      ? '$verifiedRole  ·  $verb'
                      : verb,
                  textAlign: TextAlign.center,
                  style: InnoType.support(p.muted)),
              const SizedBox(height: InnoSpace.sm),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  switch (verify) {
                    InnoVerifyState.verified => InnoChip(
                        'Verified Innobrains staff',
                        icon: 'verified',
                        color: p.success),
                    InnoVerifyState.checking => InnoChip(
                        'Checking with Innobrains',
                        icon: 'spinner',
                        color: p.primary),
                    InnoVerifyState.unavailable => InnoChip('Could not verify',
                        icon: 'shield-warning', color: p.warning),
                    InnoVerifyState.notVerified => InnoChip('Not verified',
                        icon: 'shield-warning', color: p.warning),
                  },
                  InnoChip('ID $requesterId', color: p.muted),
                  InnoChip(receivedAt, icon: 'clock', color: p.muted),
                ],
              ),
              const SizedBox(height: InnoSpace.sm),
              Text(
                  switch (verify) {
                    InnoVerifyState.verified =>
                      'The Innobrains server confirmed this request comes from a signed-in staff member.',
                    InnoVerifyState.checking =>
                      'Confirming with the Innobrains server…',
                    _ =>
                      'Innobrains could not confirm who this is. Accept only if you are expecting them.',
                  },
                  textAlign: TextAlign.center,
                  style: InnoType.support(switch (verify) {
                    InnoVerifyState.verified => p.success,
                    InnoVerifyState.checking => p.muted,
                    _ => p.warning,
                  })
                      .copyWith(fontWeight: FontWeight.w600)),
            ]),
          ),
          const SizedBox(height: InnoSpace.md),
          Row(children: [
            Text('ALLOW', style: InnoType.overline(p.muted)),
            const Spacer(),
            Text('Screen view is always included',
                style: InnoType.support(p.subtle).copyWith(fontSize: 11)),
          ]),
          const SizedBox(height: InnoSpace.sm),
          Expanded(
            child: SingleChildScrollView(
              child: InnoPermissionGrid(
                  permissions: permissions,
                  canModify: canModifyPermissions,
                  onToggle: onToggle),
            ),
          ),
          const SizedBox(height: InnoSpace.xs),
          Row(children: [
            Expanded(
              child: InnoSoftButton(
                  label: 'Decline',
                  color: p.error,
                  height: 44,
                  onPressed: onReject),
            ),
            if (canAccept) ...[
              const SizedBox(width: InnoSpace.sm),
              Expanded(
                child: InnoPrimaryButton(
                    label: 'Accept', icon: 'check', onPressed: onAccept),
              ),
            ],
          ]),
          const SizedBox(height: InnoSpace.sm),
          Text('Declines automatically in $mm:$ss',
              textAlign: TextAlign.center,
              style: InnoType.support(p.subtle)
                  .copyWith(fontSize: 11, fontFeatures: InnoType.tabular)),
        ],
      ),
    );
  }
}

/// Banner for an accepted (or ended) session in the customer's window.
class InnoSessionHeader extends StatelessWidget {
  final String requesterName;
  final String requesterId;
  final String accessType;
  final bool ended;
  final bool verified;
  final Widget? trailing;
  const InnoSessionHeader({
    super.key,
    required this.requesterName,
    required this.requesterId,
    required this.accessType,
    required this.ended,
    this.verified = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final c = ended ? p.muted : p.success;
    return Container(
      margin: const EdgeInsets.only(bottom: InnoSpace.sm),
      padding: const EdgeInsets.all(InnoSpace.md),
      decoration: BoxDecoration(
        color: c.withOpacity(p.dark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(InnoRadius.card - 4),
      ),
      child: Row(children: [
        InnoAvatar(requesterName, size: 36),
        const SizedBox(width: InnoSpace.md),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              InnoStatusDot(c, size: 8, halo: !ended),
              const SizedBox(width: 6),
              Text(ended ? 'Session ended' : 'Session active',
                  style: InnoType.labelStrong(p.text)),
              if (verified) ...[
                const SizedBox(width: 8),
                InnoChip('Verified staff', icon: 'verified', color: p.success),
              ],
            ]),
            const SizedBox(height: 2),
            Text('$requesterName  ·  $accessType',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: InnoType.support(p.muted)),
          ]),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}
