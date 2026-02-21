import 'package:flutter/foundation.dart';
import 'package:jejakpuasa_app/models/fasting_record_model.dart';
import 'package:jejakpuasa_app/services/fasting_service.dart';

/// FastingProvider: Mengelola state daftar catatan puasa secara reaktif.
class FastingProvider extends ChangeNotifier {
  List<FastingRecord> _records = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<FastingRecord> get records => _records;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool v) { _isLoading = v; notifyListeners(); }
  void _setError(String? v) { _errorMessage = v; notifyListeners(); }

  /// Muat semua catatan puasa dari API (bisa filter bulan/tahun).
  Future<void> loadRecords({int? month, int? year}) async {
    _setLoading(true);
    _setError(null);
    try {
      _records = await FastingService.getRecords(month: month, year: year);
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
    } finally {
      _setLoading(false);
    }
  }

  /// Tambah catatan puasa baru (reaktif: langsung update state).
  Future<bool> addRecord({
    required String fastingDate,
    required String fastingType,
    required String status,
    String? notes,
  }) async {
    try {
      final newRecord = await FastingService.createRecord(
        fastingDate: fastingDate,
        fastingType: fastingType,
        status: status,
        notes: notes,
      );
      _records.insert(0, newRecord); // Tambah di depan agar terlihat lebih baru
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  /// Update catatan puasa (reaktif: langsung update item di daftar).
  Future<bool> updateRecord({
    required int id,
    String? fastingDate,
    String? fastingType,
    String? status,
    String? notes,
  }) async {
    try {
      final updated = await FastingService.updateRecord(
        id: id,
        fastingDate: fastingDate,
        fastingType: fastingType,
        status: status,
        notes: notes,
      );
      final index = _records.indexWhere((r) => r.id == id);
      if (index != -1) {
        _records[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  /// Hapus catatan puasa.
  Future<bool> deleteRecord(int id) async {
    try {
      await FastingService.deleteRecord(id);
      _records.removeWhere((r) => r.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      return false;
    }
  }

  /// Cari catatan untuk tanggal tertentu (untuk kalender).
  FastingRecord? getRecordForDate(DateTime date) {
    try {
      return _records.firstWhere(
        (r) => r.date.year == date.year &&
               r.date.month == date.month &&
               r.date.day == date.day,
      );
    } catch (_) {
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
