import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/technician_auth_api.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/auth_errors.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/generated/app_localizations.dart';

class OtpVerifyScreen extends ConsumerStatefulWidget {
  final String phone;
  const OtpVerifyScreen({super.key, required this.phone});

  @override
  ConsumerState<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends ConsumerState<OtpVerifyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _authApi = TechnicianAuthApi();
  bool _submitting = false;
  bool _resending = false;
  int _failures = 0;
  String? _error;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(authProvider.notifier).verifyOtp(widget.phone, _codeController.text.trim());
    } catch (e) {
      if (!mounted) return;
      // A wrong code and an unregistered number look identical to the server
      // (by design), so a repeat failure points at the number / signup.
      _failures++;
      // 400 = wrong/expired code (or unknown number); 429 = lockout; no response = offline.
      final isCodeError = e is! DioException || e.response?.statusCode == 400;
      setState(() => _error = isCodeError ? l10n.invalidOtp : authErrorMessage(e, l10n));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _resending = true);
    try {
      await _authApi.requestOtp(widget.phone);
    } catch (_) {
      // Non-enumerating on the backend either way — nothing useful to show.
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AuthScaffold(
      title: l10n.otpTitle,
      subtitle: l10n.otpSentTo,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: StatusPill(text: widget.phone, color: AppTheme.primary, icon: Icons.phone_iphone),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _codeController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 28, letterSpacing: 12, fontWeight: FontWeight.w800),
              maxLength: 6,
              decoration: const InputDecoration(counterText: '', contentPadding: EdgeInsets.symmetric(vertical: 20)),
              validator: (value) => (value == null || value.trim().length != 6) ? l10n.invalidOtp : null,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.danger)),
            ],
            if (_failures >= 2) ...[
              const SizedBox(height: 8),
              Text(l10n.otpCheckNumberHint, textAlign: TextAlign.center, style: TextStyle(color: AppTheme.mutedInk)),
            ],
            const SizedBox(height: 24),
            BusyButton(busy: _submitting, onPressed: _submit, label: l10n.verify),
            const SizedBox(height: 12),
            TextButton(onPressed: _resending ? null : _resend, child: Text(l10n.resendCode)),
            TextButton(onPressed: () => context.pop(), child: Text(l10n.changeNumber)),
            TextButton(onPressed: () => context.go('/signup'), child: Text(l10n.notRegisteredSignup)),
          ],
        ),
      ),
    );
  }
}
