import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final int total;
  final int selesai;

  const SummaryCard({
    super.key,
    required this.total,
    required this.selesai,
  });

  @override
  Widget build(BuildContext context) {
    final pending = total - selesai;
    return Card(
      elevation: 0,
      color: Colors.green.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _Item(label: 'Total', value: '$total', color: Colors.blue),
            const SizedBox(width: 16),
            _Item(label: 'Selesai', value: '$selesai', color: Colors.green),
            const SizedBox(width: 16),
            _Item(label: 'Pending', value: '$pending', color: Colors.red),
          ],
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Item({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 18, color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
