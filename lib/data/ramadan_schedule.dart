class RamadanSchedule {
  static PrayerTimes scheduleForDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final index = _ramadanDates.indexWhere(
      (entry) => entry.date.isAtSameMomentAs(normalized),
    );
    if (index == -1) {
      if (normalized.isBefore(_ramadanDates.first.date)) {
        return _ramadanDates.first.schedule;
      }
      return _ramadanDates.last.schedule;
    }
    return _ramadanDates[index].schedule;
  }

  static int ramadanDayForDate(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    final index = _ramadanDates.indexWhere(
      (entry) => entry.date.isAtSameMomentAs(normalized),
    );
    if (index == -1) {
      if (normalized.isBefore(_ramadanDates.first.date)) {
        return 1;
      }
      return _ramadanDates.length;
    }
    return index + 1;
  }

  static DateTime atTime(DateTime date, ClockTime time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  static DateTime maghribForDate(DateTime date) {
    final schedule = scheduleForDate(date);
    return atTime(date, schedule.maghrib);
  }
}

class RamadanEntry {
  const RamadanEntry(this.date, this.schedule);

  final DateTime date;
  final PrayerTimes schedule;
}

class PrayerTimes {
  const PrayerTimes({
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final ClockTime fajr;
  final ClockTime dhuhr;
  final ClockTime asr;
  final ClockTime maghrib;
  final ClockTime isha;
}

class ClockTime {
  const ClockTime(this.hour, this.minute);

  final int hour;
  final int minute;
}

final List<RamadanEntry> _ramadanDates = [
  RamadanEntry(DateTime(2026, 2, 19), const PrayerTimes(fajr: ClockTime(5, 27), dhuhr: ClockTime(12, 24), asr: ClockTime(15, 31), maghrib: ClockTime(17, 57), isha: ClockTime(19, 21))),
  RamadanEntry(DateTime(2026, 2, 20), const PrayerTimes(fajr: ClockTime(5, 26), dhuhr: ClockTime(12, 24), asr: ClockTime(15, 32), maghrib: ClockTime(17, 58), isha: ClockTime(19, 22))),
  RamadanEntry(DateTime(2026, 2, 21), const PrayerTimes(fajr: ClockTime(5, 25), dhuhr: ClockTime(12, 24), asr: ClockTime(15, 33), maghrib: ClockTime(17, 59), isha: ClockTime(19, 23))),
  RamadanEntry(DateTime(2026, 2, 22), const PrayerTimes(fajr: ClockTime(5, 24), dhuhr: ClockTime(12, 24), asr: ClockTime(15, 33), maghrib: ClockTime(18, 0), isha: ClockTime(19, 24))),
  RamadanEntry(DateTime(2026, 2, 23), const PrayerTimes(fajr: ClockTime(5, 23), dhuhr: ClockTime(12, 23), asr: ClockTime(15, 34), maghrib: ClockTime(18, 1), isha: ClockTime(19, 24))),
  RamadanEntry(DateTime(2026, 2, 24), const PrayerTimes(fajr: ClockTime(5, 22), dhuhr: ClockTime(12, 24), asr: ClockTime(15, 34), maghrib: ClockTime(18, 2), isha: ClockTime(19, 25))),
  RamadanEntry(DateTime(2026, 2, 25), const PrayerTimes(fajr: ClockTime(5, 21), dhuhr: ClockTime(12, 24), asr: ClockTime(15, 35), maghrib: ClockTime(18, 3), isha: ClockTime(19, 26))),
  RamadanEntry(DateTime(2026, 2, 26), const PrayerTimes(fajr: ClockTime(5, 20), dhuhr: ClockTime(12, 24), asr: ClockTime(15, 36), maghrib: ClockTime(18, 3), isha: ClockTime(19, 26))),
  RamadanEntry(DateTime(2026, 2, 27), const PrayerTimes(fajr: ClockTime(5, 19), dhuhr: ClockTime(12, 23), asr: ClockTime(15, 36), maghrib: ClockTime(18, 4), isha: ClockTime(19, 27))),
  RamadanEntry(DateTime(2026, 2, 28), const PrayerTimes(fajr: ClockTime(5, 17), dhuhr: ClockTime(12, 23), asr: ClockTime(15, 37), maghrib: ClockTime(18, 5), isha: ClockTime(19, 28))),
  RamadanEntry(DateTime(2026, 3, 1), const PrayerTimes(fajr: ClockTime(5, 16), dhuhr: ClockTime(12, 22), asr: ClockTime(15, 37), maghrib: ClockTime(18, 6), isha: ClockTime(19, 29))),
  RamadanEntry(DateTime(2026, 3, 2), const PrayerTimes(fajr: ClockTime(5, 15), dhuhr: ClockTime(12, 22), asr: ClockTime(15, 37), maghrib: ClockTime(18, 7), isha: ClockTime(19, 30))),
  RamadanEntry(DateTime(2026, 3, 3), const PrayerTimes(fajr: ClockTime(5, 14), dhuhr: ClockTime(12, 22), asr: ClockTime(15, 38), maghrib: ClockTime(18, 8), isha: ClockTime(19, 31))),
  RamadanEntry(DateTime(2026, 3, 4), const PrayerTimes(fajr: ClockTime(5, 12), dhuhr: ClockTime(12, 22), asr: ClockTime(15, 38), maghrib: ClockTime(18, 9), isha: ClockTime(19, 32))),
  RamadanEntry(DateTime(2026, 3, 5), const PrayerTimes(fajr: ClockTime(5, 11), dhuhr: ClockTime(12, 22), asr: ClockTime(15, 39), maghrib: ClockTime(18, 9), isha: ClockTime(19, 33))),
  RamadanEntry(DateTime(2026, 3, 6), const PrayerTimes(fajr: ClockTime(5, 10), dhuhr: ClockTime(12, 21), asr: ClockTime(15, 39), maghrib: ClockTime(18, 10), isha: ClockTime(19, 34))),
  RamadanEntry(DateTime(2026, 3, 7), const PrayerTimes(fajr: ClockTime(5, 9), dhuhr: ClockTime(12, 21), asr: ClockTime(15, 40), maghrib: ClockTime(18, 11), isha: ClockTime(19, 35))),
  RamadanEntry(DateTime(2026, 3, 8), const PrayerTimes(fajr: ClockTime(5, 7), dhuhr: ClockTime(12, 21), asr: ClockTime(15, 40), maghrib: ClockTime(18, 12), isha: ClockTime(19, 36))),
  RamadanEntry(DateTime(2026, 3, 9), const PrayerTimes(fajr: ClockTime(5, 6), dhuhr: ClockTime(12, 21), asr: ClockTime(15, 41), maghrib: ClockTime(18, 13), isha: ClockTime(19, 37))),
  RamadanEntry(DateTime(2026, 3, 10), const PrayerTimes(fajr: ClockTime(5, 5), dhuhr: ClockTime(12, 20), asr: ClockTime(15, 41), maghrib: ClockTime(18, 13), isha: ClockTime(19, 38))),
  RamadanEntry(DateTime(2026, 3, 11), const PrayerTimes(fajr: ClockTime(5, 3), dhuhr: ClockTime(12, 20), asr: ClockTime(15, 42), maghrib: ClockTime(18, 14), isha: ClockTime(19, 39))),
  RamadanEntry(DateTime(2026, 3, 12), const PrayerTimes(fajr: ClockTime(5, 2), dhuhr: ClockTime(12, 20), asr: ClockTime(15, 42), maghrib: ClockTime(18, 15), isha: ClockTime(19, 40))),
  RamadanEntry(DateTime(2026, 3, 13), const PrayerTimes(fajr: ClockTime(5, 1), dhuhr: ClockTime(12, 20), asr: ClockTime(15, 43), maghrib: ClockTime(18, 16), isha: ClockTime(19, 41))),
  RamadanEntry(DateTime(2026, 3, 14), const PrayerTimes(fajr: ClockTime(4, 59), dhuhr: ClockTime(12, 20), asr: ClockTime(15, 43), maghrib: ClockTime(18, 17), isha: ClockTime(19, 42))),
  RamadanEntry(DateTime(2026, 3, 15), const PrayerTimes(fajr: ClockTime(4, 58), dhuhr: ClockTime(12, 20), asr: ClockTime(15, 43), maghrib: ClockTime(18, 17), isha: ClockTime(19, 43))),
  RamadanEntry(DateTime(2026, 3, 16), const PrayerTimes(fajr: ClockTime(4, 56), dhuhr: ClockTime(12, 19), asr: ClockTime(15, 44), maghrib: ClockTime(18, 18), isha: ClockTime(19, 44))),
  RamadanEntry(DateTime(2026, 3, 17), const PrayerTimes(fajr: ClockTime(4, 55), dhuhr: ClockTime(12, 19), asr: ClockTime(15, 44), maghrib: ClockTime(18, 19), isha: ClockTime(19, 45))),
  RamadanEntry(DateTime(2026, 3, 18), const PrayerTimes(fajr: ClockTime(4, 54), dhuhr: ClockTime(12, 19), asr: ClockTime(15, 45), maghrib: ClockTime(18, 20), isha: ClockTime(19, 46))),
  RamadanEntry(DateTime(2026, 3, 19), const PrayerTimes(fajr: ClockTime(4, 52), dhuhr: ClockTime(12, 19), asr: ClockTime(15, 45), maghrib: ClockTime(18, 21), isha: ClockTime(19, 47))),
  RamadanEntry(DateTime(2026, 3, 20), const PrayerTimes(fajr: ClockTime(4, 50), dhuhr: ClockTime(12, 18), asr: ClockTime(15, 46), maghrib: ClockTime(18, 22), isha: ClockTime(19, 48))),
];
