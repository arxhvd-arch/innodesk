// Incoming request and session status for the connection manager window (the window the customer
// sees), per the Navy Desktop kit (request-*.png, session-*.png). Pure views; live wiring is in
// desktop/pages/server_page.dart.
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

/// Permissions as checkboxes (one accessible checkbox per option).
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
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final perm in permissions)
            Tooltip(
              message: perm.detail,
              waitDuration: const Duration(milliseconds: 600),
              child: InnoCheckOption(
                label: perm.label,
                value: perm.enabled,
                onChanged: canModify ? (v) => onToggle(perm.key, v) : null,
              ),
            ),
        ],
      );
}

/// The verification message: server-confirmed staff, checking, or an identity warning.
class InnoVerifyMessage extends StatelessWidget {
  final InnoVerifyState verify;
  final String name;
  final String role;
  const InnoVerifyMessage(
      {super.key, required this.verify, this.name = '', this.role = ''});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final who = name.isEmpty
        ? 'a staff member'
        : (role.isEmpty ? name : '$name ($role)');
    final (
      Color fg,
      Color fill,
      Color line,
      String icon,
      String strong,
      String rest
    ) = switch (verify) {
      InnoVerifyState.verified => (
          p.success,
          p.success.withOpacity(p.dark ? 0.14 : 0.08),
          p.success.withOpacity(0.40),
          'shield',
          'Verified Innobrains staff.',
          ' The Innobrains server confirmed this request comes from $who.'
        ),
      InnoVerifyState.checking => (
          p.muted,
          p.surface,
          p.border,
          'clock',
          'Checking identity…',
          ' Asking the Innobrains server who is connecting.'
        ),
      InnoVerifyState.unavailable => (
          p.warningText,
          p.warningFill,
          p.warningBorder,
          'warning',
          'Identity could not be checked.',
          ' Accept only if you are expecting this technician.'
        ),
      InnoVerifyState.notVerified => (
          p.warningText,
          p.warningFill,
          p.warningBorder,
          'warning',
          'Identity unverified.',
          ' Accept only if you are expecting this technician.'
        ),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(InnoRadius.control),
          border: Border.all(color: line),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: const EdgeInsets.only(top: 1),
              child: InnoIcon(icon, size: 20, color: fg)),
          const SizedBox(width: 12),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(
                    text: strong,
                    style: InnoType.bodyStrong(
                        verify == InnoVerifyState.verified
                            ? p.success
                            : p.text)),
                TextSpan(text: rest, style: InnoType.body(p.text)),
              ]),
            ),
          ),
        ]),
      ),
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

  /// True after Accept or Decline was pressed: both commands are disabled.
  final bool submitting;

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
    this.submitting = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final verified =
        verify == InnoVerifyState.verified && verifiedName.isNotEmpty;
    final (String ask, String scopeIcon, String scope) = switch (accessType) {
      'File transfer' => (
          'A technician wants to transfer files with this computer.',
          'files',
          'No screen is shared. The technician can send and receive files only.'
        ),
      'View camera' => (
          'A technician is requesting to see this computer\'s camera.',
          'view',
          'Your camera picture is shared when you accept.'
        ),
      'Terminal' => (
          'A technician is requesting a command terminal on this computer.',
          'control',
          'No screen is shared. The technician can run commands.'
        ),
      'TCP tunnel' => (
          'A technician is requesting a network tunnel to this computer.',
          'network',
          'No screen is shared. The technician can reach a network port.'
        ),
      _ => (
          'A technician is requesting access to this computer.',
          'view',
          'Screen viewing is included when you accept.'
        ),
    };
    final name = verified ? verifiedName : requesterName;
    return Container(
      color: p.background,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                      header: true,
                      child: Text('Allow remote access?',
                          style: InnoType.title(p.heading))),
                  const SizedBox(height: 4),
                  Text(ask,
                      style: InnoType.body(p.muted).copyWith(fontSize: 14.5)),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: p.border),
                  const SizedBox(height: 12),
                  Row(children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(InnoRadius.control),
                        border: Border.all(color: p.border),
                      ),
                      child: InnoIcon('screen', size: 18, color: p.text),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                verified && verifiedRole.isNotEmpty
                                    ? '$name · $verifiedRole'
                                    : name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: InnoType.bodyStrong(p.text)
                                    .copyWith(fontSize: 15)),
                            Text('$requesterId   ·   $receivedAt',
                                style: InnoType.body(p.muted)
                                    .copyWith(fontFeatures: InnoType.tabular)),
                          ]),
                    ),
                  ]),
                  const SizedBox(height: 12),
                  Divider(height: 1, color: p.border),
                  const SizedBox(height: 12),
                  InnoVerifyMessage(
                      verify: verify, name: verifiedName, role: verifiedRole),
                  const SizedBox(height: 16),
                  Text('Session permissions',
                      style:
                          InnoType.subheading(p.text).copyWith(fontSize: 15)),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    InnoIcon(scopeIcon, size: 18, color: p.muted),
                    const SizedBox(width: 12),
                    Expanded(child: Text(scope, style: InnoType.body(p.muted))),
                  ]),
                  if (permissions.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Divider(height: 1, color: p.divider),
                    const SizedBox(height: 4),
                    InnoPermissionGrid(
                        permissions: permissions,
                        canModify: canModifyPermissions && !submitting,
                        onToggle: onToggle),
                  ],
                ]),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 11, 20, 11),
          decoration: BoxDecoration(
            color: p.headerFill,
            border: Border(top: BorderSide(color: p.border)),
          ),
          child: Row(children: [
            Expanded(
              child: Semantics(
                liveRegion: secondsLeft <= 10,
                child: Text(
                    secondsLeft > 0 ? 'Expires in ${secondsLeft}s' : 'Expired',
                    style: InnoType.body(
                            secondsLeft <= 10 ? p.warningText : p.muted)
                        .copyWith(fontFeatures: InnoType.tabular)),
              ),
            ),
            InnoSoftButton(
                label: 'Decline', onPressed: submitting ? null : onReject),
            if (canAccept) ...[
              const SizedBox(width: 10),
              InnoPrimaryButton(
                  label: 'Accept', onPressed: submitting ? null : onAccept),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// Session status in the customer's window: one active or ended header.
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
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.card),
        border: Border.all(color: p.border),
      ),
      child: Row(children: [
        InnoIcon('screen', size: 20, color: p.text),
        const SizedBox(width: 14),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              InnoStatusDot(ended ? p.muted : p.success, size: 7),
              const SizedBox(width: 9),
              Text(ended ? 'Session ended' : 'Session active',
                  style: InnoType.bodyStrong(p.text).copyWith(fontSize: 15)),
              if (verified) ...[
                const SizedBox(width: 10),
                InnoIcon('shield', size: 15, color: p.success),
                const SizedBox(width: 4),
                Text('Verified staff', style: InnoType.label(p.success)),
              ],
            ]),
            Text('$requesterName   |   $accessType',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: InnoType.body(p.muted)),
          ]),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}
