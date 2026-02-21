import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:jejakpuasa_app/config/app_theme.dart';

/// Model data statis untuk niat dan doa puasa.
class _DoaItem {
  final String judul;
  final String arab;
  final String latin;
  final String terjemahan;

  const _DoaItem({
    required this.judul,
    required this.arab,
    required this.latin,
    required this.terjemahan,
  });
}

/// Data statis niat dan doa (tidak perlu API karena data tetap).
const List<_DoaItem> _doaList = [
  _DoaItem(
    judul: 'Niat Puasa Ramadhan',
    arab: 'نَوَيْتُ صَوْمَ غَدٍ عَنْ أَدَاءِ فَرْضِ شَهْرِ رَمَضَانَ هَذِهِ السَّنَةِ لِلَّهِ تَعَالَى',
    latin: 'Nawaitu shauma ghadin 'an ada'i fardhi syahri ramadhana hadzihis sanati lillahi ta\'ala.',
    terjemahan: 'Aku berniat puasa esok hari untuk menunaikan kewajiban di bulan Ramadhan tahun ini karena Allah Ta\'ala.',
  ),
  _DoaItem(
    judul: 'Niat Puasa Senin & Kamis',
    arab: 'نَوَيْتُ صَوْمَ يَوْمِ الِاثْنَيْنِ سُنَّةً لِلَّهِ تَعَالَى',
    latin: 'Nawaitu shauma yaumil itsnaini sunnatan lillahi ta\'ala.',
    terjemahan: 'Aku berniat puasa hari Senin sebagai sunnah karena Allah Ta\'ala.',
  ),
  _DoaItem(
    judul: 'Niat Puasa Daud',
    arab: 'نَوَيْتُ صَوْمَ دَاوُدَ سُنَّةً لِلَّهِ تَعَالَى',
    latin: 'Nawaitu shauma dawuda sunnatan lillahi ta\'ala.',
    terjemahan: 'Aku berniat puasa Daud sebagai sunnah karena Allah Ta\'ala.',
  ),
  _DoaItem(
    judul: 'Niat Puasa Ayyamul Bidh',
    arab: 'نَوَيْتُ صَوْمَ أَيَّامِ الْبِيضِ سُنَّةً لِلَّهِ تَعَالَى',
    latin: 'Nawaitu shauma ayyamil bidhi sunnatan lillahi ta\'ala.',
    terjemahan: 'Aku berniat puasa Ayyamul Bidh (hari-hari putih) sebagai sunnah karena Allah Ta\'ala.',
  ),
  _DoaItem(
    judul: 'Niat Puasa Qadha Ramadhan',
    arab: 'نَوَيْتُ صَوْمَ غَدٍ عَنْ قَضَاءِ فَرْضِ رَمَضَانَ لِلَّهِ تَعَالَى',
    latin: 'Nawaitu shauma ghadin 'an qadha'i fardhi ramadhana lillahi ta\'ala.',
    terjemahan: 'Aku berniat puasa esok hari untuk mengganti kewajiban Ramadhan karena Allah Ta\'ala.',
  ),
  _DoaItem(
    judul: 'Doa Berbuka Puasa',
    arab: 'اللَّهُمَّ لَكَ صُمْتُ وَبِكَ آمَنْتُ وَعَلَى رِزْقِكَ أَفْطَرْتُ',
    latin: 'Allahumma laka shumtu wa bika aamantu wa 'ala rizqika afthartu.',
    terjemahan: 'Ya Allah, untuk-Mu aku berpuasa, kepada-Mu aku beriman, dan dengan rezeki-Mu aku berbuka puasa.',
  ),
  _DoaItem(
    judul: 'Doa Akhir Buka Puasa',
    arab: 'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
    latin: 'Dzahadza zhama\'u wabtallatil 'uruqu wa tsabatal ajru insyaallah.',
    terjemahan: 'Telah hilang dahaga, telah basah urat nadi, dan telah ditetapkan pahala, insyaAllah.',
  ),
  _DoaItem(
    judul: 'Doa Malam Lailatul Qadar',
    arab: 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
    latin: 'Allahumma innaka 'afuwwun tuhibbul 'afwa fa\'fu 'anni.',
    terjemahan: 'Ya Allah, sesungguhnya Engkau Maha Pemaaf dan menyukai maaf, maka maafkanlah aku.',
  ),
];

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(title: const Text('Pustaka Niat & Doa')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _doaList.length,
        itemBuilder: (ctx, i) {
          final doa = _doaList[i];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              leading: Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.menu_book_rounded, color: AppTheme.primaryGreen, size: 20),
              ),
              title: Text(
                doa.judul,
                style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 14, color: AppTheme.textDark),
              ),
              iconColor: AppTheme.primaryGreen,
              collapsedIconColor: AppTheme.primaryGreen,
              children: [
                // Teks Arab
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryGreen.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    doa.arab,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.notoSansArabic(
                      fontSize: 22,
                      height: 2.0,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Latin
                Text(
                  doa.latin,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                // Terjemahan
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.accentGold.withOpacity(0.4)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.format_quote, color: AppTheme.accentGold, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          doa.terjemahan,
                          style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textDark, height: 1.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
