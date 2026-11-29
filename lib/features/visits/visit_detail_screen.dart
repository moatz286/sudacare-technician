import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/home_visits_api.dart';
import '../../core/models/home_visit.dart';
import '../../core/services/location_ping_service.dart';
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
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                request.serviceType == 'ULTRASOUND' ? l10n.serviceTypeUltrasound : l10n.serviceTypeCatheterPlacement,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                              ),
                              if (request.ultrasoundArea != null) Text(request.ultrasoundArea!),
                              const SizedBox(height: 8),
                              Text(_statusLabel(l10n, request.status)),
                            ],
                          ),
                        ),
                      ),
                      if (request.address != null) ...[
                        const SizedBox(height: 12),
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.location_on_outlined),
                            subtitle: Text(l10n.openInMaps),
                            title: Text(request.address!),
                            trailing: const Icon(Icons.directions_outlined),
                            onTap: () => _openInMaps(request),
                          ),
                        ),
                      ],
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!, style: const TextStyle(color: Colors.red)),
                      ],
                      const SizedBox(height: 24),
                      if (request.status == 'MATCHED')
                        ElevatedButton(onPressed: _busy ? null : () => _advanceStatus('EN_ROUTE'), child: Text(l10n.startEnRoute)),
                      if (request.status == 'EN_ROUTE')
                        ElevatedButton(onPressed: _busy ? null : () => _advanceStatus('IN_PROGRESS'), child: Text(l10n.startVisit)),
                      if (request.status == 'IN_PROGRESS') ...[
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _uploadResults,
                          icon: const Icon(Icons.upload_file_outlined),
                          label: Text(request.resultsUploadedAt != null ? l10n.resultsUploaded : l10n.uploadResults),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(onPressed: _busy ? null : () => _advanceStatus('COMPLETED'), child: Text(l10n.completeVisit)),
                      ],
                      if (request.status == 'MATCHED' || request.status == 'EN_ROUTE') ...[
                        const SizedBox(height: 12),
                        OutlinedButton(onPressed: _busy ? null : _cancel, child: Text(l10n.cancelVisit)),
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
