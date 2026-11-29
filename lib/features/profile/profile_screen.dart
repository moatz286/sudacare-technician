import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api/technician_profile_api.dart';
import '../../core/models/technician_profile.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/locale_provider.dart';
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
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(profile.fullName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
                              const SizedBox(height: 4),
                              Text(profile.email, style: TextStyle(color: Colors.grey[600])),
                              const SizedBox(height: 4),
                              Text(profile.licenseNumber, style: TextStyle(color: Colors.grey[600])),
                              const SizedBox(height: 12),
                              Text('${l10n.rating}: ${profile.rating.toStringAsFixed(1)} (${profile.totalReviews})'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: SwitchListTile(
                          title: Text(l10n.hasPortableScanner),
                          value: profile.hasPortableScanner,
                          onChanged: _toggleEquipment,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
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
                      OutlinedButton(
                        onPressed: () => ref.read(authProvider.notifier).logout(),
                        child: Text(l10n.logout),
                      ),
                    ],
                  ),
      ),
    );
  }
}
