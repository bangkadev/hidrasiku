import 'package:shared_preferences/shared_preferences.dart';

class HydrationStorage {
  static const String _progressKey = 'hidrasiku_daily_progress';

  Future<int> loadToday(DateTime today) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String todayKey = dayKey(today);
    final String? savedProgress = preferences.getString(_progressKey);

    if (savedProgress == null) {
      await _saveProgress(preferences, todayKey, 0);
      return 0;
    }

    final List<String> parts = savedProgress.split('|');
    if (parts.length != 2) {
      throw const FormatException('Format catatan minum tidak valid.');
    }

    if (parts[0] != todayKey) {
      await _saveProgress(preferences, todayKey, 0);
      return 0;
    }

    final int? amountMl = int.tryParse(parts[1]);
    if (amountMl == null || amountMl < 0) {
      throw const FormatException('Jumlah catatan minum tidak valid.');
    }

    return amountMl;
  }

  Future<bool> saveToday(int amountMl, DateTime today) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String todayKey = dayKey(today);
    return preferences.setString(_progressKey, '$todayKey|$amountMl');
  }

  Future<void> _saveProgress(
    SharedPreferences preferences,
    String day,
    int amountMl,
  ) async {
    final bool saved =
        await preferences.setString(_progressKey, '$day|$amountMl');
    if (!saved) {
      throw StateError('Catatan hari ini tidak dapat disimpan.');
    }
  }

  String dayKey(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }
}
