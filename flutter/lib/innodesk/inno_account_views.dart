// Staff account views for the Support edition (pure: no FFI, rendered in preview tests).
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_motion.dart';
import 'inno_tokens.dart';
import 'inno_views.dart';
import 'inno_widgets.dart';

/// Result of a sign-in attempt as the dialog needs it.
typedef InnoSignInCall = Future<({bool ok, bool needsCode, String? message})>
    Function(String email, String password, String code);

/// Sidebar footer (on navy): the signed-in staff member, or a sign-in prompt.
class InnoAccountCard extends StatelessWidget {
  final String? name; // null: signed out
  final String role;
  final String version;
  final VoidCallback onSignIn;
  final VoidCallback onSignOut;
  const InnoAccountCard({
    super.key,
    required this.name,
    required this.role,
    required this.version,
    required this.onSignIn,
    required this.onSignOut,
  });

  @override
  Widget build(BuildContext context) {
    final deco = BoxDecoration(
      color: const Color(0x12FFFFFF),
      borderRadius: BorderRadius.circular(InnoRadius.control + 2),
    );
    return AnimatedSwitcher(
      duration: InnoMotionSpec.medium,
      child: name == null
          ? Container(
              key: const ValueKey('out'),
              padding: const EdgeInsets.all(10),
              decoration: deco,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    const InnoIcon('staff',
                        size: 15, color: InnoColors.onInkMuted),
                    const SizedBox(width: 8),
                    Text('Not signed in',
                        style: InnoType.labelStrong(Colors.white)
                            .copyWith(fontSize: 12.5)),
                  ]),
                  const SizedBox(height: 8),
                  InnoPrimaryButton(
                      label: 'Staff sign-in',
                      icon: 'sign-in',
                      height: 32,
                      onPressed: onSignIn),
                ],
              ),
            )
          : Container(
              key: const ValueKey('in'),
              padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
              decoration: deco,
              child: Row(children: [
                InnoAvatar(name!, size: 32, onDark: true),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(children: [
                        Flexible(
                          child: Text(name!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: InnoType.labelStrong(Colors.white)
                                  .copyWith(fontSize: 12.5)),
                        ),
                        const SizedBox(width: 4),
                        const InnoIcon('verified',
                            size: 13, color: InnoColors.successBright),
                      ]),
                      Text(role.isEmpty ? 'Innobrains staff' : role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: InnoType.support(InnoColors.onInkMuted)
                              .copyWith(fontSize: 11)),
                    ],
                  ),
                ),
                InnoIconButton(
                    icon: 'sign-out',
                    tooltip: 'Sign out',
                    size: 30,
                    onHero: true,
                    onPressed: onSignOut),
              ]),
            ),
    );
  }
}

/// Home notice while signed out.
class InnoSignInNotice extends StatelessWidget {
  final VoidCallback onSignIn;
  const InnoSignInNotice({super.key, required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return InnoEntrance(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
        decoration: BoxDecoration(
          color: p.warning.withOpacity(p.dark ? 0.12 : 0.07),
          borderRadius: BorderRadius.circular(InnoRadius.control + 2),
          border: Border.all(color: p.warning.withOpacity(0.30)),
        ),
        child: Row(children: [
          InnoIcon('shield-warning', size: 16, color: p.warning),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
                'You are not signed in. Customers will see your requests as "Not verified".',
                style: InnoType.label(p.dark ? p.text : p.warningText)
                    .copyWith(fontWeight: FontWeight.w500, fontSize: 12.5)),
          ),
          InnoSoftButton(
              label: 'Sign in',
              icon: 'sign-in',
              color: p.primary,
              height: 30,
              onPressed: onSignIn),
        ]),
      ),
    );
  }
}

/// Sign-in dialog (AgroPOS login style): email, password, authenticator code when the account
/// uses one.
class InnoSignInPanel extends StatefulWidget {
  final InnoSignInCall onSubmit;
  final VoidCallback onDone;
  final VoidCallback onCancel;
  final String portalHost;
  const InnoSignInPanel({
    super.key,
    required this.onSubmit,
    required this.onDone,
    required this.onCancel,
    required this.portalHost,
  });

  @override
  State<InnoSignInPanel> createState() => _InnoSignInPanelState();
}

class _InnoSignInPanelState extends State<InnoSignInPanel>
    with SingleTickerProviderStateMixin {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  late final AnimationController _shake = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 380));
  bool _needsCode = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _fail(String? message) {
    setState(() => _error = message);
    if (!InnoMotion.reduced(context)) _shake.forward(from: 0);
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      _fail('Enter your email and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await widget.onSubmit(_email.text, _password.text, _code.text);
    if (!mounted) return;
    if (r.ok) {
      widget.onDone();
      return;
    }
    setState(() {
      _busy = false;
      _needsCode = _needsCode || r.needsCode;
    });
    _fail(r.message);
  }

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    Widget field(
            String label, TextEditingController c, String hint, String icon,
            {bool obscure = false, Widget? trailing, bool autofocus = false}) =>
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: InnoType.labelStrong(p.text).copyWith(fontSize: 12.5)),
          const SizedBox(height: 5),
          InnoFocusFrame(
            icon: icon,
            height: 42,
            trailing: trailing,
            child: TextField(
              controller: c,
              autofocus: autofocus,
              obscureText: obscure,
              enabled: !_busy,
              onSubmitted: (_) => _submit(),
              style: InnoType.label(p.text).copyWith(fontSize: 13.5),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: InnoType.label(p.subtle).copyWith(fontSize: 13.5),
              ),
            ),
          ),
        ]);

    return AnimatedBuilder(
      animation: _shake,
      builder: (context, child) => Transform.translate(
          offset: Offset(
              math.sin(_shake.value * math.pi * 6) * 7 * (1 - _shake.value), 0),
          child: child),
      child: Container(
        width: 380,
        padding: const EdgeInsets.fromLTRB(26, 26, 26, 20),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(InnoRadius.dialog),
          border: Border.all(color: p.border),
          boxShadow: p.liftShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: InnoColors.ink2, shape: BoxShape.circle),
                child: const InnoIcon('lock', size: 22, color: Colors.white),
              ),
            ),
            const SizedBox(height: 12),
            Text('Staff sign-in',
                textAlign: TextAlign.center, style: InnoType.pageTitle(p.text)),
            const SizedBox(height: 2),
            Text('Use your InnoDesk admin panel account',
                textAlign: TextAlign.center, style: InnoType.support(p.muted)),
            const SizedBox(height: 20),
            field('Email', _email, 'name@innobrains.pk', 'email',
                autofocus: true),
            const SizedBox(height: 12),
            field('Password', _password, 'Enter your password', 'lock',
                obscure: !_showPassword,
                trailing: InnoIconButton(
                    icon: 'eye',
                    tooltip: _showPassword ? 'Hide password' : 'Show password',
                    size: 32,
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword))),
            AnimatedSize(
              duration: InnoMotionSpec.medium,
              curve: InnoMotionSpec.ease,
              child: _needsCode
                  ? Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: field(
                          'Authenticator code', _code, '6-digit code', 'key',
                          autofocus: true),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            AnimatedSize(
              duration: InnoMotionSpec.medium,
              curve: InnoMotionSpec.ease,
              child: _error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                        decoration: BoxDecoration(
                          color: p.error.withOpacity(0.07),
                          borderRadius:
                              BorderRadius.circular(InnoRadius.control),
                          border: Border.all(color: p.error.withOpacity(0.25)),
                        ),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InnoIcon('warning', size: 15, color: p.error),
                              const SizedBox(width: 7),
                              Expanded(
                                  child: Text(_error!,
                                      style: InnoType.support(p.error).copyWith(
                                          fontWeight: FontWeight.w600))),
                            ]),
                      ),
                    ),
            ),
            const SizedBox(height: 18),
            InnoPrimaryButton(
                label: _busy ? 'Signing in' : 'Sign in',
                icon: 'sign-in',
                brand: true,
                busy: _busy,
                height: 42,
                onPressed: _busy ? null : _submit),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _busy ? null : widget.onCancel,
                child: Text('Cancel', style: InnoType.labelStrong(p.muted)),
              ),
            ),
            Center(
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                InnoIcon('lock', size: 12, color: p.subtle),
                const SizedBox(width: 5),
                Text(widget.portalHost,
                    style: InnoType.support(p.subtle).copyWith(fontSize: 11)),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
