import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/report_provider.dart';
import '../models/report_model.dart';

class DetailReportScreen extends ConsumerWidget {
  final int reportId;
  const DetailReportScreen({super.key, required this.reportId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<ReportModel?>(
      future: ref.read(reportProvider.notifier).findById(reportId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final r = snapshot.data!;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Laporan'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => Navigator.pushNamed(context, '/edit', arguments: r.id),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Hapus Laporan'),
                      content: const Text('Yakin menghapus laporan ini?'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
                        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await ref.read(reportProvider.notifier).delete(r.id!);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan dihapus')));
                    }
                  }
                },
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _ImageBlock(path: r.photoPath, title: 'Foto Bukti'),
                const SizedBox(height: 12),
                Text(r.description),
                const SizedBox(height: 8),
                Text('Status: ${r.status}', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Koordinat: Lat ${r.latitude} | Long ${r.longitude}'),
                const Divider(height: 24),
                if (r.afterPhotoPath != null || (r.workNotes?.isNotEmpty ?? false)) ...[
                  Text('Pekerjaan Selesai', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (r.afterPhotoPath != null) _ImageBlock(path: r.afterPhotoPath!, title: 'Foto Setelah'),
                  if (r.workNotes?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 8),
                    Text('Catatan: ${r.workNotes}'),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ImageBlock extends StatelessWidget {
  final String path;
  final String title;
  const _ImageBlock({required this.path, required this.title});

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        file.existsSync()
            ? Image.file(file, height: 240, fit: BoxFit.cover)
            : Container(height: 240, color: Colors.grey.shade200, child: const Center(child: Text('Foto tidak ditemukan'))),
      ],
    );
  }
}
