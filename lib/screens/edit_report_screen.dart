import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/report_provider.dart';
import '../models/report_model.dart';

class EditReportScreen extends ConsumerStatefulWidget {
  final int reportId;
  const EditReportScreen({super.key, required this.reportId});

  @override
  ConsumerState<EditReportScreen> createState() => _EditReportScreenState();
}

class _EditReportScreenState extends ConsumerState<EditReportScreen> {
  final _notes = TextEditingController();
  XFile? _afterPhoto;
  ReportModel? _report;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await ref.read(reportProvider.notifier).findById(widget.reportId);
    setState(() {
      _report = r;
      _notes.text = r?.workNotes ?? '';
      _loading = false;
    });
  }

  Future<void> _pickAfterPhoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
    if (img != null) {
      setState(() => _afterPhoto = img);
    }
  }

  Future<void> _markDone() async {
    if (_report == null) return;
    final updated = _report!.copyWith(
      status: 'Selesai',
      workNotes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
      afterPhotoPath: _afterPhoto?.path ?? _report!.afterPhotoPath,
    );
    await ref.read(reportProvider.notifier).update(updated);
    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan ditandai selesai')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_report == null) {
      return const Scaffold(body: Center(child: Text('Laporan tidak ditemukan')));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit / Selesaikan Laporan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(_report!.title),
              subtitle: Text(_report!.description),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Foto Setelah'),
                    onPressed: _pickAfterPhoto,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_afterPhoto != null)
              Image.file(File(_afterPhoto!.path), height: 200, fit: BoxFit.cover),
            const SizedBox(height: 12),
            TextField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Catatan Pekerjaan (opsional)'),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.check_circle),
                label: const Text('Tandai Selesai'),
                onPressed: _markDone,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
