import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/technician_profile_api.dart';
import '../../core/models/technician_profile.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/locale_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/generated/app_localizations.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _api = TechnicianProfileApi();
  TechnicianProfile? _profile;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final profile = await _api.getSelf();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _loading = false;
        _error = l10n.genericError;
      });
    }
  }

  Future<void> _toggleEquipment(bool value) async {
    setState(() => _profile = null);
    try {
      await _api.updateEquipment(value);
    } finally {
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = _profile;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : profile == null
                ? Center(child: Text(_error ?? l10n.genericError))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppTheme.primary, AppTheme.primaryDark]),
                          boxShadow: [BoxShadow(color: AppTheme.primaryDark.withValues(alpha: 0.22), blurRadius: 16, offset: const Offset(0, 8))],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: Colors.white.withValues(alpha: 0.18),
                              child: Text(
                                profile.fullName.trim().isEmpty ? '?' : profile.fullName.trim().substring(0, 1).toUpperCase(),
                                style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(profile.fullName, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    const Icon(Icons.star_rounded, size: 18, color: AppTheme.accent),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${profile.rating.toStringAsFixed(1)} (${profile.totalReviews})',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                    ),
                                  ]),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                          child: Column(
                            children: [
                              InfoRow(icon: Icons.alternate_email, label: l10n.emailHint, value: profile.email),
                              const Divider(),
                              InfoRow(icon: Icons.badge_outlined, label: l10n.licenseNumber, value: profile.licenseNumber),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: SwitchListTile(
                          secondary: const Icon(Icons.monitor_heart_outlined),
                          title: Text(l10n.hasPortableScanner),
                          value: profile.hasPortableScanner,
                          onChanged: _toggleEquipment,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.translate),
                          title: Text(l10n.languageLabel),
                          trailing: SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
                              ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
                            ],
                            selected: {ref.watch(localeProvider).languageCode},
                            onSelectionChanged: (s) => ref.read(localeProvider.notifier).setLocale(Locale(s.first)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: AppTheme.danger, side: const BorderSide(color: AppTheme.danger, width: 1.4)),
                        onPressed: () => ref.read(authProvider.notifier).logout(),
                        icon: const Icon(Icons.logout),
                        label: Text(l10n.logout),
                      ),
                    ],
                  ),
      ),
    );
  }
}
