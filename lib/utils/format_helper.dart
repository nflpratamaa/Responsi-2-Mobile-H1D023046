import 'package:intl/intl.dart';

class FormatHelper {
  /// Format angka ke format rupiah
  /// Contoh: 15000000 -> Rp 15.000.000
  static String formatRupiah(int amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  /// Format tanggal ke format Indonesia
  /// Contoh: 2024-12-06 -> 06 Desember 2024
  static String formatTanggal(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final formatter = DateFormat('dd MMMM yyyy', 'id_ID');
      return formatter.format(date);
    } catch (e) {
      return dateString;
    }
  }

  /// Format tanggal untuk input (yyyy-MM-dd)
  static String formatTanggalInput(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Parse tanggal dari string
  static DateTime? parseTanggal(String dateString) {
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      return null;
    }
  }
}
