import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/api/technician_documents_api.dart';
import '../../core/models/technician_document.dart';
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
                    Text(l10n.documentsSubtitle, style: TextStyle(color: Colors.grey[600])),
                    const SizedBox(height: 16),
                    for (final type in requiredDocumentTypes) _DocumentTile(
                      label: _typeLabel(l10n, type),
                      document: _latestFor(type),
                      uploading: _uploadingType == type,
                      onUpload: () => _showUploadOptions(type),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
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
      null => (Icons.upload_file_outlined, Colors.grey, l10n.documentStatusMissing),
      'PENDING' => (Icons.hourglass_top, Colors.orange, l10n.documentStatusPending),
      'APPROVED' => (Icons.check_circle_outline, Colors.green, l10n.documentStatusApproved),
      'REJECTED' => (Icons.cancel_outlined, Colors.red, l10n.documentStatusRejected),
      _ => (Icons.help_outline, Colors.grey, document!.status),
    };
    final canUpload = document == null || document!.status == 'REJECTED';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(label),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(statusLabel, style: TextStyle(color: color)),
            if (document?.status == 'REJECTED' && document?.rejectionReason != null)
              Text(document!.rejectionReason!, style: const TextStyle(fontSize: 12)),
          ],
        ),
        trailing: canUpload
            ? uploading
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : TextButton(onPressed: onUpload, child: Text(l10n.uploadDocument))
            : null,
      ),
    );
  }
}
