// Staff account views for the Support edition (pure: no FFI, rendered in preview tests). Styled to
// the Navy Desktop kit: command-bar control, a warning strip and a plain sign-in dialog.
import 'package:flutter/material.dart';

import 'inno_assets.dart';
import 'inno_tokens.dart';
import 'inno_widgets.dart';

/// Result of a sign-in attempt as the dialog needs it.
typedef InnoSignInCall = Future<({bool ok, bool needsCode, String? message})>
    Function(String email, String password, String code);

/// Right end of the command bar: the signed-in staff member, or "Staff sign-in".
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
    if (name == null) {
      return TextButton.icon(
        onPressed: onSignIn,
        style: TextButton.styleFrom(
            foregroundColor: InnoColors.commandBarText,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
        icon: const InnoIcon('key', size: 16, color: InnoColors.commandBarText),
        label: Text('Staff sign-in',
            style: InnoType.body(InnoColors.commandBarText)
                .copyWith(fontSize: 14)),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const InnoIcon('shield', size: 16, color: Color(0xFF9FD3B1)),
      const SizedBox(width: 8),
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(name!,
              style: InnoType.bodyStrong(InnoColors.commandBarText)
                  .copyWith(height: 1.15)),
          Text(role.isEmpty ? 'Innobrains staff' : role,
              style: InnoType.label(InnoColors.commandBarMuted)
                  .copyWith(height: 1.15)),
        ],
      ),
      const SizedBox(width: 6),
      InnoIconButton(
          icon: 'sign-out',
          tooltip: 'Sign out',
          size: 32,
          onHero: true,
          onPressed: onSignOut),
    ]);
  }
}

/// Strip above the panes while signed out.
class InnoSignInNotice extends StatelessWidget {
  final VoidCallback onSignIn;
  const InnoSignInNotice({super.key, required this.onSignIn});

  @override
  Widget build(BuildContext context) {
    final p = InnoPalette.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
      decoration: BoxDecoration(
        color: p.warningFill,
        borderRadius: BorderRadius.circular(InnoRadius.control),
        border: Border.all(color: p.warningBorder),
      ),
      child: Row(children: [
        InnoIcon('warning', size: 18, color: p.warningText),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(TextSpan(children: [
            TextSpan(
                text: 'You are not signed in. ',
                style: InnoType.bodyStrong(p.text)),
            TextSpan(
                text: 'Customers will see your requests as unverified.',
                style: InnoType.body(p.text)),
          ])),
        ),
        TextButton(onPressed: onSignIn, child: const Text('Sign in')),
      ]),
    );
  }
}

/// Sign-in dialog: email, password, authenticator code when the account uses one.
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
    return Container(
      width: 400,
      decoration: BoxDecoration(
        color: p.background,
        borderRadius: BorderRadius.circular(InnoRadius.dialog),
        border: Border.all(color: p.border),
        boxShadow: const [
          BoxShadow(
              color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 6),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                        header: true,
                        child: Text('Staff sign-in',
                            style: InnoType.title(p.heading))),
                    const SizedBox(height: 4),
                    Text(
                        'Use your InnoDesk admin panel account. Customers then see your '
                        'requests as verified, and your sessions are recorded.',
                        style: InnoType.body(p.muted)),
                    const SizedBox(height: 16),
                    InnoLabeled(
                        label: 'Email',
                        child: InnoTextField(
                            controller: _email,
                            autofocus: true,
                            enabled: !_busy,
                            hint: 'name@innobrains.pk',
                            onSubmitted: (_) => _submit())),
                    const SizedBox(height: 12),
                    InnoLabeled(
                        label: 'Password',
                        child: InnoTextField(
                            controller: _password,
                            obscure: !_showPassword,
                            enabled: !_busy,
                            onSubmitted: (_) => _submit(),
                            suffix: IconButton(
                              tooltip: _showPassword
                                  ? 'Hide password'
                                  : 'Show password',
                              iconSize: 18,
                              visualDensity: VisualDensity.compact,
                              icon: InnoIcon('view', size: 18, color: p.muted),
                              onPressed: () => setState(
                                  () => _showPassword = !_showPassword),
                            ))),
                    if (_needsCode) ...[
                      const SizedBox(height: 12),
                      InnoLabeled(
                          label: 'Authenticator code',
                          child: InnoTextField(
                              controller: _code,
                              autofocus: true,
                              enabled: !_busy,
                              hint: '6-digit code',
                              onSubmitted: (_) => _submit())),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              InnoIcon('warning', size: 16, color: p.error),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: Text(_error!,
                                      style: InnoType.body(p.error))),
                            ]),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ]),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(22, 11, 22, 11),
              decoration: BoxDecoration(
                color: p.headerFill,
                border: Border(top: BorderSide(color: p.border)),
              ),
              child: Row(children: [
                Expanded(
                  child: Row(children: [
                    InnoIcon('lock', size: 14, color: p.muted),
                    const SizedBox(width: 6),
                    Flexible(
                        child: Text(widget.portalHost,
                            overflow: TextOverflow.ellipsis,
                            style: InnoType.label(p.muted))),
                  ]),
                ),
                InnoSoftButton(
                    label: 'Cancel', onPressed: _busy ? null : widget.onCancel),
                const SizedBox(width: 10),
                InnoPrimaryButton(
                    label: _busy ? 'Signing in…' : 'Sign in',
                    onPressed: _busy ? null : _submit),
              ]),
            ),
          ]),
    );
  }
}
