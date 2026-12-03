import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/technician_documents_api.dart';
import '../../core/models/technician_document.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/ui.dart';
import '../../l10n/generated/app_localizations.dart';

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final _api = TechnicianDocumentsApi();
  final _picker = ImagePicker();
  bool _loading = true;
  List<TechnicianDocument> _documents = [];
  String? _uploadingType;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final documents = await _api.listMine();
      if (!mounted) return;
      setState(() {
        _documents = documents;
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

  /// Only the current, latest attempt per type is meaningful — a rejected
  /// document is re-uploaded under the same type, not kept alongside old
  /// attempts in this view.
  TechnicianDocument? _latestFor(String type) {
    final matches = _documents.where((d) => d.documentType == type).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return matches.isEmpty ? null : matches.first;
  }

  Future<void> _pickAndUpload(String documentType, ImageSource source) async {
    final l10n = AppLocalizations.of(context)!;
    final picked = await _picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;
    setState(() => _uploadingType = documentType);
    try {
      await _api.upload(documentType: documentType, file: File(picked.path));
      await _load();
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.genericError);
    } finally {
      if (mounted) setState(() => _uploadingType = null);
    }
  }

  void _showUploadOptions(String documentType) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l10n.chooseFromCamera),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpload(documentType, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chooseFromGallery),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpload(documentType, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(AppLocalizations l10n, String type) => switch (type) {
        'LICENSE' => l10n.documentTypeLicense,
        'DIPLOMA' => l10n.documentTypeDiploma,
        'EXPERIENCE_CERTIFICATE' => l10n.documentTypeExperienceCertificate,
        _ => type,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final approved = requiredDocumentTypes.where((t) => _latestFor(t)?.status == 'APPROVED').length;
    final total = requiredDocumentTypes.length;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.documentsTitle)),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(l10n.documentsSubtitle, style: Theme.of(context).textTheme.bodyMedium)),
                                const SizedBox(width: 12),
                                Text('$approved/$total', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : approved / total,
                                minHeight: 8,
                                backgroundColor: AppTheme.border,
                                color: approved == total ? AppTheme.success : AppTheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final type in requiredDocumentTypes)
                      _DocumentTile(
                        label: _typeLabel(l10n, type),
                        document: _latestFor(type),
                        uploading: _uploadingType == type,
                        onUpload: () => _showUploadOptions(type),
                      ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: AppTheme.danger)),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  final String label;
  final TechnicianDocument? document;
  final bool uploading;
  final VoidCallback onUpload;

  const _DocumentTile({required this.label, required this.document, required this.uploading, required this.onUpload});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, color, statusLabel) = switch (document?.status) {
      null => (Icons.upload_file_outlined, AppTheme.mutedInk, l10n.documentStatusMissing),
      'PENDING' => (Icons.hourglass_top, AppTheme.warning, l10n.documentStatusPending),
      'APPROVED' => (Icons.check_circle_outline, AppTheme.success, l10n.documentStatusApproved),
      'REJECTED' => (Icons.cancel_outlined, AppTheme.danger, l10n.documentStatusRejected),
      _ => (Icons.help_outline, AppTheme.mutedInk, document!.status),
    };
    final canUpload = document == null || document!.status == 'REJECTED';
    final reason = document?.status == 'REJECTED' ? document?.rejectionReason : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(radius: 22, backgroundColor: color.withValues(alpha: 0.12), child: Icon(icon, color: color)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                      const SizedBox(height: 5),
                      StatusPill(text: statusLabel, color: color),
                    ],
                  ),
                ),
                if (canUpload)
                  uploading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4))
                      : FilledButton.tonal(
                          style: FilledButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 14)),
                          onPressed: onUpload,
                          child: Text(l10n.uploadDocument),
                        ),
              ],
            ),
            if (reason != null) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppTheme.danger.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
                child: Text(reason, style: const TextStyle(fontSize: 12.5, color: AppTheme.danger)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
