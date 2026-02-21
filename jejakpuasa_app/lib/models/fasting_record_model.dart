class FastingRecord {
  final int id;
  final int userId;
  final String fastingDate;
  final String fastingType;
  final String status;
  final String? notes;
  final String? createdAt;

  FastingRecord({
    required this.id,
    required this.userId,
    required this.fastingDate,
    required this.fastingType,
    required this.status,
    this.notes,
    this.createdAt,
  });

  factory FastingRecord.fromJson(Map<String, dynamic> json) => FastingRecord(
        id: json['id'],
        userId: json['user_id'],
        fastingDate: json['fasting_date'] ?? '',
        fastingType: json['fasting_type'] ?? 'other',
        status: json['status'] ?? 'planned',
        notes: json['notes'],
        createdAt: json['created_at'],
      );

  Map<String, dynamic> toJson() => {
        'fasting_date': fastingDate,
        'fasting_type': fastingType,
        'status': status,
        'notes': notes,
      };

  // Kembalikan DateTime dari string tanggal
  DateTime get date => DateTime.parse(fastingDate);

  // Label dan warna berdasarkan status
  String get statusLabel {
    switch (status) {
      case 'completed':
        return 'Selesai';
      case 'broken':
        return 'Batal';
      case 'planned':
        return 'Direncanakan';
      default:
        return status;
    }
  }

  // Label jenis puasa
  String get typeLabel {
    const labels = {
      'ramadhan': 'Ramadhan',
      'senin-kamis': 'Senin & Kamis',
      'daud': 'Puasa Daud',
      'ayyamul-bidh': 'Ayyamul Bidh',
      'qadha': 'Qadha',
      'other': 'Lainnya',
    };
    return labels[fastingType] ?? fastingType;
  }
}
