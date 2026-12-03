import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/home_visits_api.dart';
import '../../core/models/home_visit.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/generated/app_localizations.dart';

class VisitHistoryScreen extends StatefulWidget {
  const VisitHistoryScreen({super.key});

  @override
  State<VisitHistoryScreen> createState() => _VisitHistoryScreenState();
}

class _VisitHistoryScreenState extends State<VisitHistoryScreen> {
  final _api = HomeVisitsApi();
  bool _loading = true;
  String? _error;
  List<HomeVisitRequest> _visits = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final all = await _api.listMine();
      if (!mounted) return;
      setState(() {
        _visits = all.where((v) => v.isPast).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = AppLocalizations.of(context)!.genericError;
      });
    }
  }

  String _statusLabel(AppLocalizations l10n, String status) =>
      status == 'COMPLETED' ? l10n.visitStatusCompleted : (status == 'CANCELLED' ? l10n.visitStatusCancelled : status);

  String _date(DateTime d) {
    final l = d.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${l.year}-${two(l.month)}-${two(l.day)} ${two(l.hour)}:${two(l.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.visitHistoryTitle)),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (_error != null)
                      Text(_error!, style: const TextStyle(color: Colors.red))
                    else if (_visits.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 48),
                        child: EmptyState(icon: Icons.history, title: l10n.noPastVisits, framed: false),
                      )
                    else
                      for (final v in _visits)
                        Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: (v.status == 'COMPLETED' ? AppTheme.success : AppTheme.mutedInk).withValues(alpha: 0.12),
                              child: Icon(
                                v.status == 'COMPLETED' ? Icons.check_circle_outline : Icons.cancel_outlined,
                                color: v.status == 'COMPLETED' ? AppTheme.success : AppTheme.mutedInk,
                              ),
                            ),
                            title: Text(
                              v.serviceType == 'ULTRASOUND' ? l10n.serviceTypeUltrasound : l10n.serviceTypeCatheterPlacement,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                spacing: 8,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  StatusPill(
                                    text: _statusLabel(l10n, v.status),
                                    color: v.status == 'COMPLETED' ? AppTheme.success : AppTheme.mutedInk,
                                  ),
                                  Text(_date(v.createdAt), style: Theme.of(context).textTheme.bodySmall),
                                ],
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push('/visits/${v.id}'),
                          ),
                        ),
                  ],
                ),
              ),
      ),
    );
  }
}
