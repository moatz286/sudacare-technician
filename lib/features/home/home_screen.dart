import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/home_visits_api.dart';
import '../../core/api/technician_profile_api.dart';
import '../../core/models/home_visit.dart';
import '../../core/models/technician_profile.dart';
import '../../core/services/location_ping_service.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _profileApi = TechnicianProfileApi();
  final _homeVisitsApi = HomeVisitsApi();
  bool _loading = true;
  TechnicianProfile? _profile;
  List<HomeVisitOffer> _offers = [];
  List<HomeVisitRequest> _activeVisits = [];
  String? _error;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _load();
    // Offers expire on a short window (see HOME_VISIT_RESPONSE_WINDOW_MINUTES
    // on the backend) — polled fairly tightly so a stale, already-expired
    // offer doesn't sit in the list looking actionable.
    _refreshTimer = Timer.periodic(const Duration(seconds: 20), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) setState(() => _loading = true);
    try {
      final results = await Future.wait([
        _profileApi.getSelf(),
        _homeVisitsApi.listPendingOffers(),
        _homeVisitsApi.listMine(),
      ]);
      if (!mounted) return;
      setState(() {
        _profile = results[0] as TechnicianProfile;
        _offers = results[1] as List<HomeVisitOffer>;
        _activeVisits = (results[2] as List<HomeVisitRequest>).where((r) => r.isActive).toList();
        _loading = false;
        _error = null;
      });
      // Dispatch only offers to technicians with a known location, so keep
      // it fresh while available (not just while EN_ROUTE). Stay running if
      // a visit is EN_ROUTE — the visit screen manages that case.
      final p = _profile!;
      if (p.isActive && p.isAvailable) {
        LocationPingService.instance.start();
      } else if (!_activeVisits.any((v) => v.status == 'EN_ROUTE')) {
        LocationPingService.instance.stop();
      }
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        _loading = false;
        _error = l10n.genericError;
      });
    }
  }

  Future<void> _toggleAvailability(bool value) async {
    setState(() => _profile = null);
    try {
      await _profileApi.updateAvailability(value);
    } finally {
      _load(silent: true);
    }
  }

  Future<void> _respond(HomeVisitOffer offer, bool accept) async {
    try {
      await _homeVisitsApi.respondToOffer(offer.offerId, accept);
      await _load();
      if (accept && mounted) context.push('/visits/${offer.requestId}');
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() => _error = l10n.genericError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final profile = _profile;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: l10n.visitHistoryTitle,
            onPressed: () => context.push('/history'),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading && profile == null
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  children: [
                    if (profile != null) _HeroCard(profile: profile, onToggle: _toggleAvailability),
                    if (profile != null && !profile.isActive) ...[
                      const SizedBox(height: 12),
                      Card(
                        color: const Color(0xFFFFF6E0),
                        child: ListTile(
                          leading: const Icon(Icons.hourglass_top, color: AppTheme.warning),
                          title: Text(l10n.statusPendingVerification, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(l10n.statusPendingVerificationSubtitle),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/documents'),
                        ),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: AppTheme.danger)),
                    ],
                    const SizedBox(height: 22),
                    _SectionHeader(title: l10n.pendingOffersTitle, count: _offers.length),
                    if (_offers.isEmpty)
                      _EmptyState(icon: Icons.notifications_none, title: l10n.noPendingOffers, hint: l10n.offersEmptyHint)
                    else
                      for (final offer in _offers)
                        _OfferCard(offer: offer, onAccept: () => _respond(offer, true), onDecline: () => _respond(offer, false)),
                    const SizedBox(height: 22),
                    _SectionHeader(title: l10n.activeVisitsTitle, count: _activeVisits.length),
                    if (_activeVisits.isEmpty)
                      _EmptyState(icon: Icons.medical_services_outlined, title: l10n.noActiveVisits, hint: l10n.activeEmptyHint)
                    else
                      for (final visit in _activeVisits) _ActiveVisitCard(visit: visit),
                  ],
                ),
              ),
      ),
    );
  }
}

IconData _serviceIcon(String serviceType) =>
    serviceType == 'ULTRASOUND' ? Icons.graphic_eq : Icons.vaccines_outlined;

String _serviceLabel(AppLocalizations l10n, String serviceType) =>
    serviceType == 'ULTRASOUND' ? l10n.serviceTypeUltrasound : l10n.serviceTypeCatheterPlacement;

/// Greeting + availability on one teal card — the thing a technician checks
/// first, so it reads at a glance: green dot and "available" vs. grey "offline".
class _HeroCard extends StatelessWidget {
  final TechnicianProfile profile;
  final ValueChanged<bool> onToggle;
  const _HeroCard({required this.profile, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final firstName = profile.fullName.trim().split(RegExp(r'\s+')).first;
    final on = profile.isAvailable;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 14, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.primary, AppTheme.primaryDark],
        ),
        boxShadow: [BoxShadow(color: AppTheme.primaryDark.withValues(alpha: 0.25), blurRadius: 18, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.greetingHello(firstName),
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                ),
              ),
              if (profile.totalReviews > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(999)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.star_rounded, size: 16, color: AppTheme.accent),
                    const SizedBox(width: 4),
                    Text(profile.rating.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ]),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(16)),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? const Color(0xFF5BE3A4) : Colors.white54,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    on ? l10n.youAreAvailable : l10n.youAreOffline,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ),
                Switch(
                  value: on,
                  activeThumbColor: Colors.white,
                  activeTrackColor: const Color(0xFF3DBE86),
                  inactiveThumbColor: Colors.white70,
                  inactiveTrackColor: Colors.white24,
                  onChanged: profile.isActive ? onToggle : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          if (count > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
              decoration: BoxDecoration(color: AppTheme.accent, borderRadius: BorderRadius.circular(999)),
              child: Text('$count', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: AppTheme.ink)),
            ),
          ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  const _EmptyState({required this.icon, required this.title, required this.hint});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.primaryContainer, shape: BoxShape.circle),
            child: Icon(icon, color: AppTheme.primary),
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(hint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const _Pill({required this.text, required this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 4)],
        Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
      ]),
    );
  }
}

class _ActiveVisitCard extends StatelessWidget {
  final HomeVisitRequest visit;
  const _ActiveVisitCard({required this.visit});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (label, color) = switch (visit.status) {
      'MATCHED' => (l10n.visitStatusMatched, AppTheme.info),
      'EN_ROUTE' => (l10n.visitStatusEnRoute, AppTheme.warning),
      'IN_PROGRESS' => (l10n.visitStatusInProgress, AppTheme.success),
      _ => (visit.status, Colors.grey),
    };
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/visits/${visit.id}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(_serviceIcon(visit.serviceType), color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_serviceLabel(l10n, visit.serviceType), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 6),
                    _Pill(text: label, color: color),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.mutedInk),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final HomeVisitOffer offer;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _OfferCard({required this.offer, required this.onAccept, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remaining = offer.expiresAt.difference(DateTime.now()).inSeconds;
    final isEmergency = offer.urgency == 'EMERGENCY';
    final accent = isEmergency ? AppTheme.danger : AppTheme.primary;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: BoxDecoration(border: BorderDirectional(start: BorderSide(color: accent, width: 5))),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: accent.withValues(alpha: 0.12),
                  child: Icon(_serviceIcon(offer.serviceType), color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(_serviceLabel(l10n, offer.serviceType), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                _Pill(
                  text: isEmergency ? l10n.urgencyEmergency : l10n.urgencyRoutine,
                  color: isEmergency ? AppTheme.danger : AppTheme.mutedInk,
                  icon: isEmergency ? Icons.bolt : null,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                if (offer.distanceKm != null)
                  _Pill(text: l10n.distanceKm(offer.distanceKm!.toStringAsFixed(1)), color: AppTheme.info, icon: Icons.near_me_outlined),
                _Pill(
                  text: l10n.offerExpiresIn(remaining > 0 ? remaining : 0),
                  color: remaining < 60 ? AppTheme.danger : AppTheme.warning,
                  icon: Icons.timer_outlined,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: onDecline, child: Text(l10n.decline))),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(onPressed: onAccept, child: Text(l10n.accept))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
