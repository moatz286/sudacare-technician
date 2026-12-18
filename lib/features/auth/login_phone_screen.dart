import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/technician_auth_api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/auth_errors.dart';
import '../../core/utils/phone.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/generated/app_localizations.dart';

class LoginPhoneScreen extends StatefulWidget {
  const LoginPhoneScreen({super.key});

  @override
  State<LoginPhoneScreen> createState() => _LoginPhoneScreenState();
}

class _LoginPhoneScreenState extends State<LoginPhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _authApi = TechnicianAuthApi();
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final phone = normalizePhone(_phoneController.text)!;
    try {
      await _authApi.requestOtp(phone);
      if (!mounted) return;
      context.push('/otp', extra: phone);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = authErrorMessage(e, l10n));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AuthScaffold(
      title: l10n.loginTitle,
      subtitle: l10n.loginSubtitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.phoneHint, prefixIcon: const Icon(Icons.phone_outlined)),
              validator: (value) => (value == null || normalizePhone(value) == null) ? l10n.invalidPhone : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: AppTheme.danger)),
            ],
            const SizedBox(height: 24),
            BusyButton(busy: _submitting, onPressed: _submit, label: l10n.sendCode),
            const SizedBox(height: 12),
            TextButton(onPressed: () => context.push('/signup'), child: Text(l10n.needAccount)),
          ],
        ),
      ),
    );
  }
}
