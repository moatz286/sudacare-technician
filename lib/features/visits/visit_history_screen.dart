import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/api/home_visits_api.dart';
import '../../core/models/home_visit.dart';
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
                        padding: const EdgeInsets.only(top: 32),
                        child: Center(child: Text(l10n.noPastVisits, style: TextStyle(color: Colors.grey[600]))),
                      )
                    else
                      for (final v in _visits)
                        Card(
                          child: ListTile(
                            leading: Icon(
                              v.status == 'COMPLETED' ? Icons.check_circle_outline : Icons.cancel_outlined,
                              color: v.status == 'COMPLETED' ? Colors.green : Colors.grey,
                            ),
                            title: Text(v.serviceType == 'ULTRASOUND' ? l10n.serviceTypeUltrasound : l10n.serviceTypeCatheterPlacement),
                            subtitle: Text('${_statusLabel(l10n, v.status)} · ${_date(v.createdAt)}'),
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
