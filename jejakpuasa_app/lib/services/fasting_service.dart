import 'package:jejakpuasa_app/models/fasting_record_model.dart';
import 'package:jejakpuasa_app/services/api_service.dart';

/// FastingService: Mengelola semua operasi catatan puasa (CRUD).
class FastingService {
  /// Ambil semua catatan puasa (bisa difilter per bulan/tahun).
  static Future<List<FastingRecord>> getRecords({int? month, int? year}) async {
    String endpoint = '/fasting-records';
    List<String> params = [];
    if (month != null) params.add('month=$month');
    if (year != null) params.add('year=$year');
    if (params.isNotEmpty) endpoint += '?${params.join('&')}';

    final response = await ApiService.get(endpoint);
    final List<dynamic> data = response['data'];
    return data.map((json) => FastingRecord.fromJson(json)).toList();
  }

  /// Simpan catatan puasa baru.
  static Future<FastingRecord> createRecord({
    required String fastingDate,
    required String fastingType,
    required String status,
    String? notes,
  }) async {
    final response = await ApiService.post('/fasting-records', {
      'fasting_date': fastingDate,
      'fasting_type': fastingType,
      'status': status,
      if (notes != null) 'notes': notes,
    });
    return FastingRecord.fromJson(response['data']);
  }

  /// Perbarui status atau catatan puasa.
  static Future<FastingRecord> updateRecord({
    required int id,
    String? fastingDate,
    String? fastingType,
    String? status,
    String? notes,
  }) async {
    final body = <String, dynamic>{};
    if (fastingDate != null) body['fasting_date'] = fastingDate;
    if (fastingType != null) body['fasting_type'] = fastingType;
    if (status != null) body['status'] = status;
    if (notes != null) body['notes'] = notes;

    final response = await ApiService.put('/fasting-records/$id', body);
    return FastingRecord.fromJson(response['data']);
  }

  /// Hapus catatan puasa.
  static Future<void> deleteRecord(int id) async {
    await ApiService.delete('/fasting-records/$id');
  }
}
