import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';
import '../db/db_helper.dart';
import '../models/report_model.dart';

final reportProvider = StateNotifierProvider<ReportController, AsyncValue<List<ReportModel>>>((ref) {
  return ReportController();
});

class ReportController extends StateNotifier<AsyncValue<List<ReportModel>>> {
  ReportController() : super(const AsyncValue.loading()) {
    fetchAll();
  }

  Database? _db;

  Future<void> _ensureDb() async {
    _db ??= await DBHelper().database;
  }

  Future<void> fetchAll() async {
    try {
      await _ensureDb();
      final rows = await _db!.query('reports', orderBy: 'id DESC');
      final reports = rows.map((m) => ReportModel.fromMap(m)).toList();
      state = AsyncValue.data(reports);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<int> insert(ReportModel report) async {
    await _ensureDb();
    final id = await _db!.insert('reports', report.toMap());
    await fetchAll();
    return id;
  }

  Future<void> update(ReportModel report) async {
    await _ensureDb();
    await _db!.update('reports', report.toMap(), where: 'id = ?', whereArgs: [report.id]);
    await fetchAll();
  }

  Future<void> delete(int id) async {
    await _ensureDb();
    await _db!.delete('reports', where: 'id = ?', whereArgs: [id]);
    await fetchAll();
  }

  Future<ReportModel?> findById(int id) async {
    await _ensureDb();
    final rows = await _db!.query('reports', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return ReportModel.fromMap(rows.first);
  }

  int get totalCount => state.maybeWhen(data: (list) => list.length, orElse: () => 0);
  int get selesaiCount => state.maybeWhen(
    data: (list) => list.where((e) => e.status == 'Selesai').length,
    orElse: () => 0,
  );
}
