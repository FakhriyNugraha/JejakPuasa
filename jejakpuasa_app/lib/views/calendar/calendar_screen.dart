import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:jejakpuasa_app/config/app_theme.dart';
import 'package:jejakpuasa_app/models/fasting_record_model.dart';
import 'package:jejakpuasa_app/providers/fasting_provider.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _loadRecords());
  }

  void _loadRecords() {
    context.read<FastingProvider>().loadRecords(
      month: _focusedDay.month,
      year: _focusedDay.year,
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed': return AppTheme.primaryGreen;
      case 'broken': return AppTheme.errorRed;
      case 'planned': return AppTheme.greyLight;
      default: return Colors.transparent;
    }
  }

  void _showFastingBottomSheet(BuildContext context, DateTime selectedDate, FastingRecord? existing) {
    final fastingProvider = context.read<FastingProvider>();
    String selectedType = existing?.fastingType ?? 'ramadhan';
    String selectedStatus = existing?.status ?? 'planned';
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');
    final dateStr = DateFormat('yyyy-MM-dd').format(selectedDate);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24, right: 24, top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 16),
              Text(
                existing != null ? 'Perbarui Catatan Puasa' : 'Tambah Catatan Puasa',
                style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(selectedDate),
                style: GoogleFonts.inter(color: AppTheme.primaryGreen, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              // Pilih jenis puasa
              Text('Jenis Puasa', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                items: const [
                  DropdownMenuItem(value: 'ramadhan', child: Text('Ramadhan')),
                  DropdownMenuItem(value: 'senin-kamis', child: Text('Senin & Kamis')),
                  DropdownMenuItem(value: 'daud', child: Text('Puasa Daud')),
                  DropdownMenuItem(value: 'ayyamul-bidh', child: Text('Ayyamul Bidh')),
                  DropdownMenuItem(value: 'qadha', child: Text('Qadha')),
                  DropdownMenuItem(value: 'other', child: Text('Lainnya')),
                ],
                onChanged: (v) => setModalState(() => selectedType = v!),
              ),
              const SizedBox(height: 16),
              // Pilih status
              Text('Status', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: ['planned', 'completed', 'broken'].map((status) {
                  final isSelected = selectedStatus == status;
                  final labels = {'planned': 'Direncanakan', 'completed': 'Selesai', 'broken': 'Batal'};
                  return ChoiceChip(
                    label: Text(labels[status]!),
                    selected: isSelected,
                    selectedColor: _getStatusColor(status).withOpacity(0.2),
                    labelStyle: GoogleFonts.inter(
                      color: isSelected ? _getStatusColor(status) : Colors.grey,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                    ),
                    onSelected: (_) => setModalState(() => selectedStatus = status),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              // Catatan
              TextFormField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Catatan (opsional)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  if (existing != null)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          Navigator.pop(ctx);
                          await fastingProvider.deleteRecord(existing.id);
                        },
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        label: const Text('Hapus', style: TextStyle(color: Colors.red)),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                      ),
                    ),
                  if (existing != null) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        if (existing != null) {
                          await fastingProvider.updateRecord(
                            id: existing.id,
                            fastingType: selectedType,
                            status: selectedStatus,
                            notes: notesCtrl.text.isEmpty ? null : notesCtrl.text,
                          );
                        } else {
                          await fastingProvider.addRecord(
                            fastingDate: dateStr,
                            fastingType: selectedType,
                            status: selectedStatus,
                            notes: notesCtrl.text.isEmpty ? null : notesCtrl.text,
                          );
                        }
                      },
                      child: Text(existing != null ? 'Perbarui' : 'Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Kalender Puasa')),
      body: Consumer<FastingProvider>(
        builder: (ctx, fastingProvider, _) {
          return Column(
            children: [
              // Kalender
              Container(
                decoration: const BoxDecoration(color: Colors.white),
                child: TableCalendar(
                  locale: 'id_ID',
                  firstDay: DateTime(2020),
                  lastDay: DateTime(2030),
                  focusedDay: _focusedDay,
                  selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                  onDaySelected: (selected, focused) {
                    setState(() {
                      _selectedDay = selected;
                      _focusedDay = focused;
                    });
                    final record = fastingProvider.getRecordForDate(selected);
                    _showFastingBottomSheet(context, selected, record);
                  },
                  onPageChanged: (focused) {
                    setState(() => _focusedDay = focused);
                    context.read<FastingProvider>().loadRecords(
                      month: focused.month,
                      year: focused.year,
                    );
                  },
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (ctx, day, events) {
                      final record = fastingProvider.getRecordForDate(day);
                      if (record == null) return const SizedBox();
                      return Positioned(
                        bottom: 1,
                        child: Container(
                          width: 32, height: 6,
                          decoration: BoxDecoration(
                            color: _getStatusColor(record.status),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      );
                    },
                  ),
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: AppTheme.accentGold.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: const BoxDecoration(
                      color: AppTheme.primaryGreen,
                      shape: BoxShape.circle,
                    ),
                    weekendTextStyle: const TextStyle(color: Colors.red),
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),
              ),
              // Loading indicator
              if (fastingProvider.isLoading)
                const LinearProgressIndicator(color: AppTheme.primaryGreen),
              const SizedBox(height: 8),
              // Legenda
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLegend('Selesai', AppTheme.primaryGreen),
                    const SizedBox(width: 16),
                    _buildLegend('Batal', AppTheme.errorRed),
                    const SizedBox(width: 16),
                    _buildLegend('Direncanakan', AppTheme.greyLight),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              // Daftar catatan bulan ini
              Expanded(
                child: fastingProvider.records.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('🌙', style: TextStyle(fontSize: 48)),
                            const SizedBox(height: 12),
                            Text('Belum ada catatan puasa bulan ini', style: GoogleFonts.inter(color: Colors.grey)),
                            const SizedBox(height: 8),
                            Text('Ketuk tanggal di kalender untuk menambah', style: GoogleFonts.inter(color: Colors.grey.shade400, fontSize: 13)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: fastingProvider.records.length,
                        itemBuilder: (ctx, i) {
                          final record = fastingProvider.records[i];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _getStatusColor(record.status).withOpacity(0.2),
                                child: Icon(Icons.wb_sunny_outlined, color: _getStatusColor(record.status)),
                              ),
                              title: Text(record.typeLabel, style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                              subtitle: Text(DateFormat('d MMMM yyyy').format(record.date)),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(record.status).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  record.statusLabel,
                                  style: GoogleFonts.inter(
                                    color: _getStatusColor(record.status),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              onTap: () => _showFastingBottomSheet(context, record.date, record),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showFastingBottomSheet(context, DateTime.now(), null),
        backgroundColor: AppTheme.primaryGreen,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Tambah', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
    return Row(
      children: [
        Container(width: 12, height: 6, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(label, style: GoogleFonts.inter(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }
}
