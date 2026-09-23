import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/technician_auth_api.dart';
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
    final phone = _phoneController.text.trim();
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
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.signupTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.signupSubtitle, style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _fullNameController,
                  decoration: InputDecoration(labelText: l10n.fullName),
                  validator: (v) => (v == null || v.trim().length < 2) ? l10n.genericError : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: l10n.phoneHint),
                  validator: (v) => (v == null || v.trim().length < 6) ? l10n.invalidPhone : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: l10n.emailHint),
                  validator: (v) => (v == null || !v.contains('@')) ? l10n.genericError : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _licenseController,
                  decoration: InputDecoration(labelText: l10n.licenseNumber),
                  validator: (v) => (v == null || v.trim().length < 2) ? l10n.genericError : null,
                ),
                const SizedBox(height: 8),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _hasPortableScanner,
                  onChanged: (v) => setState(() => _hasPortableScanner = v ?? false),
                  title: Text(l10n.hasPortableScanner),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!, style: const TextStyle(color: Colors.red)),
                ],
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(l10n.signupSubmit),
                ),
                const SizedBox(height: 12),
                TextButton(onPressed: () => context.push('/login'), child: Text(l10n.alreadyHaveAccount)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
