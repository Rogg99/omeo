import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:omeo/core/l10n/gen/app_localizations.dart';
import 'package:omeo/features/subscription/data/subscription_repository.dart';
import 'package:omeo_ui/theme/omeo_theme.dart';
import 'package:omeo_ui/theme/tokens.g.dart';
import 'package:omeo_ui/widgets/widgets.dart';

/// Pays du mobile money proposés par Chariow, avec leur indicatif.
const checkoutCountries = <({String code, String dial})>[
  (code: 'CI', dial: '225'),
  (code: 'SN', dial: '221'),
  (code: 'CM', dial: '237'),
  (code: 'BJ', dial: '229'),
  (code: 'TG', dial: '228'),
  (code: 'BF', dial: '226'),
  (code: 'ML', dial: '223'),
  (code: 'NE', dial: '227'),
  (code: 'GN', dial: '224'),
  (code: 'CG', dial: '242'),
  (code: 'CD', dial: '243'),
  (code: 'GA', dial: '241'),
];

/// Même règle que le contrat (`^[0-9]{6,15}$`).
final _number = RegExp(r'^[0-9]{6,15}$');

String _flag(String code) => String.fromCharCodes(
  code.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 0x41),
);

/// Demande le numéro du payeur, exigé par Chariow. Null : abandon.
Future<CheckoutPhone?> askCheckoutPhone(BuildContext context) {
  final l = AppLocalizations.of(context);
  return showOmeoSheet<CheckoutPhone>(
    context: context,
    title: l.appPlusCheckoutPhoneTitle,
    closeLabel: l.commonActionClose,
    builder: (_) => const _PhoneForm(),
  );
}

class _PhoneForm extends StatefulWidget {
  const _PhoneForm();

  @override
  State<_PhoneForm> createState() => _PhoneFormState();
}

class _PhoneFormState extends State<_PhoneForm> {
  final _controller = TextEditingController();
  String? _country;
  bool _showError = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _country ??= _defaultCountry();
  }

  String _defaultCountry() {
    final device = Localizations.localeOf(context).countryCode?.toUpperCase();
    return checkoutCountries.any((c) => c.code == device)
        ? device!
        : checkoutCountries.first.code;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final number = _controller.text.trim();
    if (!_number.hasMatch(number)) {
      setState(() => _showError = true);
      return;
    }
    Navigator.of(context).pop<CheckoutPhone>((
      number: number,
      countryCode: _country!,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = context.omeo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l.appPlusCheckoutPhoneHint,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: t.text2),
        ),
        const SizedBox(height: OmeoTokens.space4),
        DropdownButtonFormField<String>(
          initialValue: _country,
          decoration: InputDecoration(labelText: l.appPlusCheckoutPhoneCountry),
          items: [
            for (final c in checkoutCountries)
              DropdownMenuItem(
                value: c.code,
                child: Text('${_flag(c.code)}  ${c.code}  +${c.dial}'),
              ),
          ],
          onChanged: (code) => setState(() => _country = code),
        ),
        const SizedBox(height: OmeoTokens.space3),
        OmeoTextField(
          controller: _controller,
          label: l.appPlusCheckoutPhoneNumber,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.telephoneNumberNational],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(15),
          ],
          error: _showError ? l.appPlusCheckoutPhoneInvalid : null,
          state: _showError ? OmeoFieldState.error : OmeoFieldState.normal,
          onChanged: (_) {
            if (_showError) setState(() => _showError = false);
          },
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: OmeoTokens.space4),
        OmeoButton(label: l.appPlusCheckoutPhoneSubmit, onPressed: _submit),
      ],
    );
  }
}
