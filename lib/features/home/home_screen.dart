import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/home_visits_api.dart';
import '../../core/api/technician_profile_api.dart';
import '../../core/models/home_visit.dart';
import '../../core/models/technician_profile.dart';
import '../../core/services/location_ping_service.dart';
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
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (profile != null)
                      Card(
                        child: SwitchListTile(
                          title: Text(l10n.availableToggle),
                          value: profile.isAvailable,
                          onChanged: profile.isActive ? _toggleAvailability : null,
                        ),
                      ),
                    if (profile != null && !profile.isActive) ...[
                      const SizedBox(height: 12),
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.hourglass_top, color: Colors.orange),
                          title: Text(l10n.statusPendingVerification),
                          subtitle: Text(l10n.statusPendingVerificationSubtitle),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push('/documents'),
                        ),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 20),
                    Text(l10n.pendingOffersTitle, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (_offers.isEmpty)
                      Text(l10n.noPendingOffers, style: TextStyle(color: Colors.grey[600]))
                    else
                      for (final offer in _offers)
                        _OfferCard(offer: offer, onAccept: () => _respond(offer, true), onDecline: () => _respond(offer, false)),
                    const SizedBox(height: 24),
                    Text(l10n.activeVisitsTitle, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    if (_activeVisits.isEmpty)
                      Text(l10n.noActiveVisits, style: TextStyle(color: Colors.grey[600]))
                    else
                      for (final visit in _activeVisits)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.medical_services_outlined),
                            title: Text(visit.serviceType == 'ULTRASOUND' ? l10n.serviceTypeUltrasound : l10n.serviceTypeCatheterPlacement),
                            subtitle: Text(visit.status),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/visits/${visit.id}'),
                          ),
                        ),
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
    final serviceLabel = offer.serviceType == 'ULTRASOUND' ? l10n.serviceTypeUltrasound : l10n.serviceTypeCatheterPlacement;
    final urgencyLabel = offer.urgency == 'EMERGENCY' ? l10n.urgencyEmergency : l10n.urgencyRoutine;
    final isEmergency = offer.urgency == 'EMERGENCY';

    return Card(
      color: isEmergency ? Colors.red.withValues(alpha: 0.05) : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(serviceLabel, style: const TextStyle(fontWeight: FontWeight.w600))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isEmergency ? Colors.red.withValues(alpha: 0.15) : Colors.grey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(urgencyLabel, style: TextStyle(fontSize: 12, color: isEmergency ? Colors.red : Colors.grey[700])),
                ),
              ],
            ),
            if (offer.distanceKm != null) ...[
              const SizedBox(height: 4),
              Text(l10n.distanceKm(offer.distanceKm!.toStringAsFixed(1)), style: TextStyle(color: Colors.grey[600])),
            ],
            const SizedBox(height: 4),
            Text(l10n.offerExpiresIn(remaining > 0 ? remaining : 0), style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            const SizedBox(height: 12),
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
