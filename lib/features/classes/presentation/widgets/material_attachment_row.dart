import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/errors/api_exception.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../data/models/class_material.dart';
import '../classes_scope.dart';

class MaterialAttachmentRow extends StatefulWidget {
  const MaterialAttachmentRow({
    super.key,
    required this.classId,
    required this.materialId,
    required this.attachment,
  });

  final String classId;
  final String materialId;
  final MaterialAttachment attachment;

  @override
  State<MaterialAttachmentRow> createState() => _MaterialAttachmentRowState();
}

class _MaterialAttachmentRowState extends State<MaterialAttachmentRow> {
  bool _isDownloading = false;

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openLink() async {
    final rawUrl = widget.attachment.url?.trim();

    if (rawUrl == null || rawUrl.isEmpty) {
      _showMessage('Tautan lampiran tidak tersedia.');
      return;
    }

    final uri = Uri.tryParse(rawUrl);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https')) {
      _showMessage('Tautan lampiran tidak valid.');
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) _showMessage('Tautan tidak dapat dibuka.');
    } catch (_) {
      _showMessage('Gagal membuka tautan lampiran.');
    }
  }

  Future<void> _downloadFile() async {
    if (_isDownloading) return;
    setState(() => _isDownloading = true);

    try {
      final bytes = await ClassesScope.read(context).downloadAttachment(
        classId: widget.classId,
        materialId: widget.materialId,
        attachmentId: widget.attachment.id,
      );

      var safeName = widget.attachment.name
          .replaceAll(RegExp(r'[\\/:*?"<>|]'), '_')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      if (safeName.isEmpty) safeName = 'lampiran';

      String? extension;
      final lastDot = safeName.lastIndexOf('.');
      if (lastDot > 0 && lastDot < safeName.length - 1) {
        extension = safeName.substring(lastDot + 1);
        safeName = safeName.substring(0, lastDot);
      }

      await FileSaver.instance.saveFile(
        name: safeName,
        bytes: bytes,
        fileExtension: extension ?? 'bin',
        mimeType: MimeType.other,
      );

      _showMessage('Lampiran berhasil disimpan.');
    } on ApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Gagal mengunduh atau menyimpan lampiran.');
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  String _fileMetadata(MaterialAttachment attachment) {
    final parts = <String>[];

    if (attachment.mimeType != null && attachment.mimeType!.isNotEmpty) {
      parts.add(attachment.mimeType!);
    }

    final size = attachment.sizeBytes;
    if (size != null) {
      if (size >= 1024 * 1024) {
        parts.add('${(size / (1024 * 1024)).toStringAsFixed(1)} MB');
      } else if (size >= 1024) {
        parts.add('${(size / 1024).toStringAsFixed(1)} KB');
      } else {
        parts.add('$size B');
      }
    }

    return parts.isEmpty ? 'File' : parts.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final attachment = widget.attachment;
    final isLink = attachment.isLink;

    final VoidCallback? onTap = _isDownloading
        ? null
        : isLink
        ? _openLink
        : attachment.isFile
        ? _downloadFile
        : null;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isDownloading)
                const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else
                Icon(
                  isLink ? Icons.link_rounded : Icons.attach_file_rounded,
                  size: 19,
                  color: AppColors.primary,
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      attachment.name,
                      style: body(12.5, weight: FontWeight.w800),
                    ),
                    if (isLink && attachment.url != null) ...[
                      const SizedBox(height: 3),
                      SelectableText(
                        attachment.url!,
                        style: body(11.5, color: AppColors.primary),
                      ),
                    ],
                    if (attachment.isFile) ...[
                      const SizedBox(height: 3),
                      Text(
                        _isDownloading
                            ? 'Mengunduh lampiran...'
                            : _fileMetadata(attachment),
                        style: body(11.5, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (attachment.isFile && !_isDownloading)
                const Icon(
                  Icons.download_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
              if (isLink)
                const Icon(
                  Icons.open_in_new_rounded,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
