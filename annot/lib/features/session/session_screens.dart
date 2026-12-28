import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omeo_annot/app/failures.dart';
import 'package:omeo_annot/features/session/session.dart';
import 'package:omeo_annot/l10n/gen/app_localizations.dart';
import 'package:omeo_client/api_failure.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/widgets/buttons.dart';
import 'package:omeo_ui/widgets/feedback.dart';
import 'package:omeo_ui/widgets/inputs.dart';
import 'package:omeo_ui/widgets/omeo_icon.dart';

/// Pendant la lecture de la session ; en cas d'échec, propose de réessayer.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(sessionProvider);
    return Scaffold(
      body: Center(
        child: session.hasError
            ? EmptyState(
                icon: OmeoIcons.wifiOff,
                title: failureMessage(l10n, session.error!),
                actionLabel: l10n.commonActionRetry,
                onAction: () => ref.read(sessionProvider.notifier).retry(),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}

/// Mise en page commune : titre, sous-titre, champs, bouton en bas.
class _EntryLayout extends StatelessWidget {
  const _EntryLayout({
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
              children: [
                Text(title, style: text.headlineMedium),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: text.bodyLarge?.copyWith(color: context.omeo.text2),
                ),
                const SizedBox(height: 32),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _email.text.trim().isEmpty || _password.text.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(sessionProvider.notifier)
          .login(email: _email.text.trim(), password: _password.text);
      TextInput.finishAutofillContext();
    } on ApiFailure catch (e) {
      if (mounted) setState(() => _error = failureMessage(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EntryLayout(
      title: l10n.annotLoginTitle,
      subtitle: l10n.annotLoginSubtitle,
      children: [
        AutofillGroup(
          child: Column(
            children: [
              OmeoTextField(
                controller: _email,
                label: l10n.annotLoginEmail,
                icon: OmeoIcons.mail,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 16),
              OmeoTextField(
                controller: _password,
                label: l10n.annotLoginPassword,
                icon: OmeoIcons.lock,
                obscure: _obscure,
                error: _error,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
                trailing: ObscureToggle(
                  obscured: _obscure,
                  showLabel: l10n.annotLoginShowPassword,
                  hideLabel: l10n.annotLoginHidePassword,
                  onToggle: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        OmeoButton(
          label: l10n.annotLoginSubmit,
          loading: _busy,
          onPressed: _submit,
        ),
      ],
    );
  }
}

class InviteScreen extends ConsumerStatefulWidget {
  const InviteScreen({super.key});

  @override
  ConsumerState<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends ConsumerState<InviteScreen> {
  final _code = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.replaceAll(RegExp(r'[\s-]'), '');
    if (_busy || code.length < 6) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sessionProvider.notifier).acceptInvitation(code);
    } on ProblemFailure catch (e) {
      if (mounted) {
        setState(
          () => _error = e.code == ProblemCodes.validationError
              ? l10n.annotInviteInvalid
              : failureMessage(l10n, e),
        );
      }
    } on ApiFailure catch (e) {
      if (mounted) setState(() => _error = failureMessage(l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _EntryLayout(
      title: l10n.annotInviteTitle,
      subtitle: l10n.annotInviteSubtitle,
      children: [
        OmeoTextField(
          controller: _code,
          label: l10n.annotInviteField,
          icon: OmeoIcons.key,
          error: _error,
          maxLength: 20,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9 -]')),
          ],
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 28),
        OmeoButton(
          label: l10n.annotInviteSubmit,
          loading: _busy,
          onPressed: _submit,
        ),
        const SizedBox(height: 12),
        OmeoButton(
          label: l10n.annotInviteLogout,
          variant: OmeoButtonVariant.ghost,
          onPressed: () => ref.read(sessionProvider.notifier).logout(),
        ),
      ],
    );
  }
}
