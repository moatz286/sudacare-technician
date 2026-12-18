import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/technician_auth_api.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/auth_errors.dart';
import '../../core/utils/phone.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/generated/app_localizations.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _licenseController = TextEditingController();
  final _authApi = TechnicianAuthApi();
  bool _hasPortableScanner = false;
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _licenseController.dispose();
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
      await _authApi.signup(
        fullName: _fullNameController.text.trim(),
        phone: phone,
        email: _emailController.text.trim(),
        licenseNumber: _licenseController.text.trim(),
        hasPortableScanner: _hasPortableScanner,
      );
      // Signup only creates the record — log in the same way an existing
      // technician would, via phone OTP (see TechniciansService.signup).
      await _authApi.requestOtp(phone);
      if (!mounted) return;
      context.push('/otp', extra: phone);
    } on TechnicianAlreadyRegisteredException {
      if (!mounted) return;
      context.push('/login');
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
      title: l10n.signupTitle,
      subtitle: l10n.signupSubtitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _fullNameController,
              decoration: InputDecoration(labelText: l10n.fullName, prefixIcon: const Icon(Icons.person_outline)),
              validator: (v) => (v == null || v.trim().length < 2) ? l10n.genericError : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l10n.phoneHint, prefixIcon: const Icon(Icons.phone_outlined)),
              validator: (v) => (v == null || normalizePhone(v) == null) ? l10n.invalidPhone : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l10n.emailHint, prefixIcon: const Icon(Icons.alternate_email)),
              validator: (v) => (v == null || !v.contains('@')) ? l10n.genericError : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _licenseController,
              decoration: InputDecoration(labelText: l10n.licenseNumber, prefixIcon: const Icon(Icons.badge_outlined)),
              validator: (v) => (v == null || v.trim().length < 2) ? l10n.genericError : null,
            ),
            const SizedBox(height: 14),
            Card(
              margin: EdgeInsets.zero,
              child: SwitchListTile(
                secondary: const Icon(Icons.monitor_heart_outlined),
                value: _hasPortableScanner,
                onChanged: (v) => setState(() => _hasPortableScanner = v),
                title: Text(l10n.hasPortableScanner),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: AppTheme.danger)),
            ],
            const SizedBox(height: 24),
            BusyButton(busy: _submitting, onPressed: _submit, label: l10n.signupSubmit),
            const SizedBox(height: 12),
            TextButton(onPressed: () => context.push('/login'), child: Text(l10n.alreadyHaveAccount)),
          ],
        ),
      ),
    );
  }
}
