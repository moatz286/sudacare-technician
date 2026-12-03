import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/home_visits_api.dart';
import '../../core/models/home_visit.dart';
import '../../core/services/location_ping_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/generated/app_localizations.dart';

class VisitDetailScreen extends StatefulWidget {
  final String requestId;
  const VisitDetailScreen({super.key, required this.requestId});

  @override
  State<VisitDetailScreen> createState() => _VisitDetailScreenState();
}

class _VisitDetailScreenState extends State<VisitDetailScreen> {
  final _api = HomeVisitsApi();
  final _picker = ImagePicker();
  HomeVisitRequest? _request;
  bool _loading = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    // Belt-and-suspenders: don't leave the location timer running if the
    // technician navigates away mid-visit — advanceStatus starts/stops it
    // by status, this just guarantees it's off if the screen itself is torn
    // down (e.g. after COMPLETED, once this screen closes).
    LocationPingService.instance.stop();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final request = await _api.getOne(widget.requestId);
      if (!mounted) return;
      setState(() {
        _request = request;
        _loading = false;
      });
      if (request.status == 'EN_ROUTE') {
        LocationPingService.instance.start();
      } else {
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

  Future<void> _advanceStatus(String nextStatus) async {
    setState(() => _busy = true);
    try {
      await _api.updateProgress(widget.requestId, nextStatus);
      await _load();
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Gallery/file only — never a camera capture option. "Results" is the
  /// scan device's own export, not a photo taken of the patient; see
  /// docs/PRIVACY_HOME_VISIT.md in patient-registry for the full rule.
  Future<void> _uploadResults() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;
    setState(() => _busy = true);
    try {
      await _api.uploadResults(widget.requestId, File(picked.path));
      await _load();
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.cancelVisitConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.ok)),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await _api.cancel(widget.requestId);
      await _load();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openInMaps(HomeVisitRequest r) async {
    final uri = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${r.lat},${r.lng}');
    var ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context)!.couldNotOpenMaps)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final request = _request;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.visitDetailTitle)),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : request == null
                ? Center(child: Text(_error ?? l10n.genericError))
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _VisitHero(request: request, statusLabel: _statusLabel(l10n, request.status)),
                      const SizedBox(height: 12),
                      if (request.status != 'CANCELLED')
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 16, 8, 12),
                            child: _StatusStepper(
                              status: request.status,
                              labels: [
                                l10n.visitStatusMatched,
                                l10n.visitStatusEnRoute,
                                l10n.visitStatusInProgress,
                                l10n.visitStatusCompleted,
                              ],
                            ),
                          ),
                        ),
                      if (request.address != null) ...[
                        const SizedBox(height: 4),
                        Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => _openInMaps(request),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Expanded(child: InfoRow(icon: Icons.location_on_outlined, label: l10n.openInMaps, value: request.address!)),
                                  const SizedBox(width: 8),
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: const BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle),
                                    child: const Icon(Icons.directions, color: Colors.white),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: const TextStyle(color: AppTheme.danger)),
                      ],
                      const SizedBox(height: 20),
                      if (request.status == 'MATCHED')
                        ElevatedButton.icon(
                          onPressed: _busy ? null : () => _advanceStatus('EN_ROUTE'),
                          icon: const Icon(Icons.navigation_outlined),
                          label: Text(l10n.startEnRoute),
                        ),
                      if (request.status == 'EN_ROUTE')
                        ElevatedButton.icon(
                          onPressed: _busy ? null : () => _advanceStatus('IN_PROGRESS'),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(l10n.startVisit),
                        ),
                      if (request.status == 'IN_PROGRESS') ...[
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _uploadResults,
                          icon: Icon(request.resultsUploadedAt != null ? Icons.check_circle_outline : Icons.upload_file_outlined),
                          label: Text(request.resultsUploadedAt != null ? l10n.resultsUploaded : l10n.uploadResults),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _busy ? null : () => _advanceStatus('COMPLETED'),
                          icon: const Icon(Icons.task_alt),
                          label: Text(l10n.completeVisit),
                        ),
                      ],
                      if (request.status == 'MATCHED' || request.status == 'EN_ROUTE') ...[
                        const SizedBox(height: 12),
                        TextButton(
                          style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                          onPressed: _busy ? null : _cancel,
                          child: Text(l10n.cancelVisit),
                        ),
                      ],
                    ],
                  ),
      ),
    );
  }

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
        'MATCHED' => l10n.visitStatusMatched,
        'EN_ROUTE' => l10n.visitStatusEnRoute,
        'IN_PROGRESS' => l10n.visitStatusInProgress,
        'COMPLETED' => l10n.visitStatusCompleted,
        'CANCELLED' => l10n.visitStatusCancelled,
        _ => status,
      };
}

class _VisitHero extends StatelessWidget {
  final HomeVisitRequest request;
  final String statusLabel;
  const _VisitHero({required this.request, required this.statusLabel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isUltrasound = request.serviceType == 'ULTRASOUND';
    final emergency = request.urgency == 'EMERGENCY';
    final (statusColor) = switch (request.status) {
      'COMPLETED' => AppTheme.success,
      'CANCELLED' => AppTheme.danger,
      'IN_PROGRESS' => AppTheme.success,
      'EN_ROUTE' => AppTheme.warning,
      _ => AppTheme.info,
    };
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppTheme.primary, AppTheme.primaryDark]),
        boxShadow: [BoxShadow(color: AppTheme.primaryDark.withValues(alpha: 0.22), blurRadius: 16, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), shape: BoxShape.circle),
            child: Icon(isUltrasound ? Icons.graphic_eq : Icons.vaccines_outlined, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isUltrasound ? l10n.serviceTypeUltrasound : l10n.serviceTypeCatheterPlacement,
                  style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800),
                ),
                if (request.ultrasoundArea != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(request.ultrasoundArea!, style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999)),
                      child: Text(statusLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: statusColor)),
                    ),
                    if (emergency)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: AppTheme.danger, borderRadius: BorderRadius.circular(999)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.bolt, size: 14, color: Colors.white),
                          const SizedBox(width: 2),
                          Text(l10n.urgencyEmergency, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                        ]),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Matched → En route → In progress → Completed, with the reached steps filled.
class _StatusStepper extends StatelessWidget {
  final String status;
  final List<String> labels;
  const _StatusStepper({required this.status, required this.labels});

  static const _order = ['MATCHED', 'EN_ROUTE', 'IN_PROGRESS', 'COMPLETED'];

  @override
  Widget build(BuildContext context) {
    final current = _order.indexOf(status).clamp(0, _order.length - 1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _order.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Container(height: 3, color: i == 0 ? Colors.transparent : (i <= current ? AppTheme.primary : AppTheme.border))),
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= current ? AppTheme.primary : Colors.white,
                        border: Border.all(color: i <= current ? AppTheme.primary : AppTheme.border, width: 2),
                      ),
                      child: i < current || (i == current && status == 'COMPLETED')
                          ? const Icon(Icons.check, size: 15, color: Colors.white)
                          : i == current
                              ? Center(child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)))
                              : null,
                    ),
                    Expanded(child: Container(height: 3, color: i == _order.length - 1 ? Colors.transparent : (i < current ? AppTheme.primary : AppTheme.border))),
                  ],
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.2,
                      fontWeight: i == current ? FontWeight.w800 : FontWeight.w500,
                      color: i <= current ? AppTheme.ink : AppTheme.mutedInk,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
