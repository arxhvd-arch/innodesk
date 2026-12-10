// Staff account views for the Support edition (pure: no FFI, rendered in preview tests).
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';
import 'inno_widgets.dart';

/// Result of a sign-in attempt as the dialog needs it.
typedef InnoSignInCall = Future<({bool ok, bool needsCode, String? message})>
    Function(String email, String password, String code);

/// Sidebar card: the signed-in staff member, or a sign-in prompt.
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
    final p = InnoPalette.of(context);
    if (name == null) {
      return Container(
        padding: const EdgeInsets.all(InnoSpace.md),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(InnoRadius.card - 2),
          border: p.dark ? Border.all(color: p.hairline) : null,
          boxShadow: p.softShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              InnoIcon('staff', size: 18, color: p.primary),
              const SizedBox(width: InnoSpace.sm),
              Expanded(
                child: Text('Staff sign-in',
                    style:
                        InnoType.labelStrong(p.text).copyWith(fontSize: 12.5)),
              ),
            ]),
            const SizedBox(height: 4),
            Text(
                'Customers see you as verified, and your sessions are recorded.',
                style: InnoType.support(p.muted).copyWith(fontSize: 11)),
            const SizedBox(height: InnoSpace.sm + 2),
            InnoPrimaryButton(
                label: 'Sign in',
                icon: 'sign-in',
                height: 36,
                onPressed: onSignIn),
            const SizedBox(height: InnoSpace.sm),
            Text('Version $version',
                textAlign: TextAlign.center,
                style: InnoType.support(p.subtle).copyWith(fontSize: 10.5)),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(
          InnoSpace.md, InnoSpace.md, InnoSpace.xs, InnoSpace.md),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.card - 2),
        border: p.dark ? Border.all(color: p.hairline) : null,
        boxShadow: p.softShadow,
      ),
      child: Row(children: [
        Stack(clipBehavior: Clip.none, children: [
          InnoAvatar(name!, size: 36),
          Positioned(
            right: -4,
            bottom: -4,
            child: Container(
              padding: const EdgeInsets.all(1.5),
              decoration:
                  BoxDecoration(color: p.surface, shape: BoxShape.circle),
              child: InnoIcon('verified', size: 15, color: p.success),
            ),
          ),
        ]),
        const SizedBox(width: InnoSpace.sm + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.labelStrong(p.text).copyWith(fontSize: 12.5)),
              Text(role.isEmpty ? 'Innobrains staff' : role,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.support(p.muted).copyWith(fontSize: 11)),
            ],
          ),
        ),
        InnoIconButton(
            icon: 'sign-out',
            tooltip: 'Sign out',
            size: 30,
            onPressed: onSignOut),
      ]),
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
    return Container(
      margin: const EdgeInsets.only(top: InnoSpace.md),
      padding: const EdgeInsets.fromLTRB(
          InnoSpace.lg, InnoSpace.sm + 2, InnoSpace.sm + 2, InnoSpace.sm + 2),
      decoration: BoxDecoration(
        color: p.warning.withOpacity(p.dark ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(InnoRadius.control + 2),
      ),
      child: Row(children: [
        InnoIcon('shield-warning', size: 18, color: p.warning),
        const SizedBox(width: InnoSpace.sm + 2),
        Expanded(
          child: Text(
              'You are not signed in. Customers will see your requests as "Not verified".',
              style: InnoType.label(p.text)),
        ),
        InnoSoftButton(
            label: 'Sign in',
            icon: 'sign-in',
            color: p.primary,
            height: 34,
            onPressed: onSignIn),
      ]),
    );
  }
}

/// Sign-in dialog body (email, password, authenticator code when the account uses one).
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

class _InnoSignInPanelState extends State<InnoSignInPanel> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _needsCode = false;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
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
      _error = r.message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    Widget field(TextEditingController c, String label, String icon,
            {bool obscure = false, Widget? suffix, bool autofocus = false}) =>
        Container(
          height: 48,
          padding: const EdgeInsets.only(left: InnoSpace.md, right: 4),
          decoration: BoxDecoration(
            color: p.surfaceSunken,
            borderRadius: BorderRadius.circular(InnoRadius.control + 2),
          ),
          child: Row(children: [
            InnoIcon(icon, size: 18, color: p.primary),
            const SizedBox(width: InnoSpace.sm + 2),
            Expanded(
              child: TextField(
                controller: c,
                autofocus: autofocus,
                obscureText: obscure,
                enabled: !_busy,
                onSubmitted: (_) => _submit(),
                style: InnoType.label(p.text).copyWith(fontSize: 14),
                decoration: InputDecoration(
                  hintText: label,
                  hintStyle: InnoType.label(p.subtle).copyWith(fontSize: 14),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                ),
              ),
            ),
            if (suffix != null) suffix,
          ]),
        );

    return Container(
      width: 400,
      padding: const EdgeInsets.all(InnoSpace.xl),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(InnoRadius.dialog + 4),
        boxShadow: p.liftShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: p.hero,
                borderRadius: BorderRadius.circular(13),
                boxShadow: p.primaryGlow,
              ),
              child: const InnoIcon('staff', size: 22, color: Colors.white),
            ),
            const SizedBox(width: InnoSpace.md),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Staff sign-in',
                        style:
                            InnoType.pageTitle(p.text).copyWith(fontSize: 18)),
                    Text('Use your InnoDesk admin panel account.',
                        style: InnoType.support(p.muted)),
                  ]),
            ),
          ]),
          const SizedBox(height: InnoSpace.xl - 4),
          field(_email, 'Email', 'email', autofocus: true),
          const SizedBox(height: InnoSpace.sm + 2),
          field(_password, 'Password', 'key',
              obscure: !_showPassword,
              suffix: InnoIconButton(
                  icon: 'eye',
                  tooltip: _showPassword ? 'Hide password' : 'Show password',
                  size: 34,
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword))),
          if (_needsCode) ...[
            const SizedBox(height: InnoSpace.sm + 2),
            field(_code, '6-digit authenticator code', 'lock', autofocus: true),
          ],
          if (_error != null) ...[
            const SizedBox(height: InnoSpace.md),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              InnoIcon('warning', size: 16, color: p.error),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(_error!,
                      style: InnoType.support(p.error)
                          .copyWith(fontWeight: FontWeight.w600))),
            ]),
          ],
          const SizedBox(height: InnoSpace.xl - 4),
          Row(children: [
            Expanded(
              child: Text(widget.portalHost,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: InnoType.support(p.subtle).copyWith(fontSize: 11)),
            ),
            InnoSoftButton(
                label: 'Cancel',
                height: 40,
                onPressed: _busy ? null : widget.onCancel),
            const SizedBox(width: InnoSpace.sm),
            InnoPrimaryButton(
                label: _busy ? 'Signing in…' : 'Sign in',
                icon: _busy ? null : 'sign-in',
                onPressed: _busy ? null : _submit),
          ]),
        ],
      ),
    );
  }
}
