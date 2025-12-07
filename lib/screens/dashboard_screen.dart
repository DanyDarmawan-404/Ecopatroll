import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/report_provider.dart';
import '../widgets/summary_card.dart';
import '../models/report_model.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(reportProvider);
    final controller = ref.read(reportProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('EcoPatrol Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        label: const Text('Tambah'),
        icon: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SummaryCard(
              total: controller.totalCount,
              selesai: controller.selesaiCount,
            ),
          ),
          Expanded(
            child: reportsAsync.when(
              data: (list) {
                if (list.isEmpty) {
                  return const Center(child: Text('Belum ada laporan'));
                }
                return ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final r = list[index];
                    return ListTile(
                      leading: _Thumb(path: r.photoPath),
                      title: Text(r.title),
                      subtitle: Text('${r.description}\nLat: ${r.latitude} | Long: ${r.longitude}'),
                      isThreeLine: true,
                      trailing: _StatusBadge(status: r.status),
                      onTap: () => Navigator.pushNamed(context, '/detail', arguments: r.id),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status == 'Selesai' ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(12), border: Border.all(color: color)),
      child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );
  }
}

class _Thumb extends StatelessWidget {
  final String path;
  const _Thumb({required this.path});

  @override
  Widget build(BuildContext context) {
    final file = File(path);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: file.existsSync()
          ? Image.file(file, width: 56, height: 56, fit: BoxFit.cover)
          : Container(width: 56, height: 56, color: Colors.grey.shade200, child: const Icon(Icons.image_not_supported)),
    );
  }
}
