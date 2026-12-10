// Incoming request and active session panels for the connection manager window (the window the
// customer sees). Pure views; live wiring is in desktop/pages/server_page.dart.
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_motion.dart';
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

/// Permissions as rows with switches.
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
      children: [
        for (var i = 0; i < permissions.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: InnoEntrance(
              delay: Duration(milliseconds: 120 + 50 * i),
              offset: 8,
              child: InnoChoiceTile(
                icon: permissions[i].icon,
                label: permissions[i].label,
                detail: permissions[i].detail,
                selected: permissions[i].enabled,
                enabled: canModify,
                checkmark: true,
                onCanvas: true,
                onTap: () =>
                    onToggle(permissions[i].key, !permissions[i].enabled),
              ),
            ),
          ),
      ],
    );
  }
}

/// The verification banner: checking / verified staff / not verified.
class _VerifyBanner extends StatelessWidget {
  final InnoVerifyState verify;
  final String name;
  final String role;
  const _VerifyBanner(
      {required this.verify, required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    final (Color c, String icon, String title, String detail) =
        switch (verify) {
      InnoVerifyState.verified => (
          p.success,
          'verified',
          'Verified Innobrains staff',
          'The Innobrains server confirmed ${name.isEmpty ? 'this person' : name}${role.isEmpty ? '' : ' ($role)'} is signed in and connecting to you.'
        ),
      InnoVerifyState.checking => (
          p.primary,
          'spinner',
          'Checking with Innobrains',
          'Confirming who is asking to connect…'
        ),
      InnoVerifyState.unavailable => (
          p.warning,
          'shield-warning',
          'Could not verify',
          'The Innobrains server could not be reached. Accept only if you are expecting this person.'
        ),
      InnoVerifyState.notVerified => (
          p.warning,
          'shield-warning',
          'Not verified',
          'Innobrains could not confirm who this is. Accept only if you are expecting them.'
        ),
    };
    final fg = c == p.warning ? p.warningText : c;
    Widget ic = InnoIcon(icon, size: 18, color: c);
    if (verify == InnoVerifyState.checking) ic = InnoSpin(child: ic);
    return AnimatedSwitcher(
      duration: InnoMotionSpec.medium,
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: SizeTransition(sizeFactor: a, axisAlignment: -1, child: child),
      ),
      child: Container(
        key: ValueKey(verify),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: c.withOpacity(p.dark ? 0.12 : 0.07),
          borderRadius: BorderRadius.circular(InnoRadius.control + 2),
          border: Border.all(color: c.withOpacity(0.25)),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: ic),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: InnoType.labelStrong(fg)),
              const SizedBox(height: 1),
              Text(detail,
                  style:
                      InnoType.support(p.dark ? p.muted : fg.withOpacity(0.85))
                          .copyWith(fontSize: 11.5)),
            ]),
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
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            duration: InnoMotionSpec.slow,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(InnoRadius.card),
              border: Border.all(
                  color: verified ? p.success.withOpacity(0.5) : p.border,
                  width: verified ? 1.4 : 1),
              boxShadow: p.softShadow,
            ),
            child: Column(children: [
              Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    InnoCountdownAvatar(
                        name: shownName,
                        fraction: secondsLeft / totalSeconds,
                        accent: verified ? p.success : null,
                        size: 44),
                    if (verified)
                      Positioned(
                        right: 9,
                        bottom: 9,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 650),
                          curve: Curves.elasticOut,
                          builder: (context, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                                color: p.surface, shape: BoxShape.circle),
                            child: InnoIcon('verified',
                                size: 19, color: p.success),
                          ),
                        ),
                      ),
                  ]),
              Text(shownName,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.cardTitle(p.text).copyWith(fontSize: 15)),
              const SizedBox(height: 2),
              Text(
                  verified && verifiedRole.isNotEmpty
                      ? '$verifiedRole  ·  $verb'
                      : verb,
                  textAlign: TextAlign.center,
                  style: InnoType.support(p.muted)),
              const SizedBox(height: 10),
              _VerifyBanner(
                  verify: verify, name: verifiedName, role: verifiedRole),
              const SizedBox(height: 10),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 6,
                runSpacing: 6,
                children: [
                  InnoChip('ID $requesterId', icon: 'desktop', color: p.muted),
                  InnoChip(receivedAt, icon: 'clock', color: p.muted),
                ],
              ),
            ]),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Text('ALLOW', style: InnoType.overline(p.muted)),
            const Spacer(),
            Text('Screen view is always included',
                style: InnoType.support(p.subtle).copyWith(fontSize: 11)),
          ]),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              child: InnoPermissionGrid(
                  permissions: permissions,
                  canModify: canModifyPermissions,
                  onToggle: onToggle),
            ),
          ),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
              child: InnoSoftButton(
                  label: 'Decline',
                  icon: 'close',
                  color: p.error,
                  height: 38,
                  onPressed: onReject),
            ),
            if (canAccept) ...[
              const SizedBox(width: InnoSpace.sm),
              Expanded(
                child: InnoPrimaryButton(
                    label: 'Accept',
                    icon: 'check',
                    height: 38,
                    onPressed: onAccept),
              ),
            ],
          ]),
          const SizedBox(height: 8),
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
    return AnimatedContainer(
      duration: InnoMotionSpec.medium,
      margin: const EdgeInsets.only(bottom: InnoSpace.sm),
      padding: const EdgeInsets.all(InnoSpace.md),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.card - 4),
        border: Border.all(color: ended ? p.border : c.withOpacity(0.35)),
        boxShadow: p.softShadow,
      ),
      child: Row(children: [
        InnoAvatar(requesterName, size: 38),
        const SizedBox(width: InnoSpace.md),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              InnoPulseDot(c, size: 7, pulse: !ended),
              const SizedBox(width: 7),
              Text(ended ? 'Session ended' : 'Session active',
                  style: InnoType.labelStrong(p.text)),
              if (verified) ...[
                const SizedBox(width: 8),
                InnoChip('Verified staff', icon: 'verified', color: p.success),
              ],
            ]),
            const SizedBox(height: 3),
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
