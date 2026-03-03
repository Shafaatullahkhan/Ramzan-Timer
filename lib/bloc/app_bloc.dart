import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/ramadan_schedule.dart';
import '../models/day_event.dart';
import '../services/notification_service.dart';
import '../services/settings_repository.dart';
import 'app_event.dart';
import 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  AppBloc(this._notificationService, this._settings)
      : super(
          AppState(
            now: DateTime.now(),
            events: const [],
            nextEvent: DayEvent(label: 'Fajr', time: DateTime.now()),
            countdown: Duration.zero,
            maghribCountdown: Duration.zero,
            maghribTime: DateTime.now(),
            isDaytime: false,
            sunProgress: 0,
            ramadanDay: 1,
            dayOffset: 0,
          ),
        ) {
    on<AppStarted>(_onStarted);
    on<AppTicked>(_onTicked);
    on<AppDayOffsetChanged>(_onDayOffsetChanged);
  }

  StreamSubscription<DateTime>? _ticker;
  final NotificationService _notificationService;
  final SettingsRepository _settings;
  DateTime? _scheduledMaghribDate;

  @override
  Future<void> close() async {
    await _ticker?.cancel();
    return super.close();
  }

  void _onStarted(AppStarted event, Emitter<AppState> emit) {
    final now = DateTime.now();
    emit(_computeState(now));
    _ticker?.cancel();
    _ticker = Stream<DateTime>.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now(),
    ).listen((now) => add(AppTicked(now)));
  }

  void _onTicked(AppTicked event, Emitter<AppState> emit) {
    emit(_computeState(event.now));
  }

  void _onDayOffsetChanged(AppDayOffsetChanged event, Emitter<AppState> emit) {
    emit(state.copyWith(dayOffset: event.offsetDays));
    emit(_computeState(DateTime.now()));
  }

  AppState _computeState(DateTime now) {
    final effectiveNow = now.add(Duration(days: state.dayOffset));
    final effectiveDate = DateTime(
      effectiveNow.year,
      effectiveNow.month,
      effectiveNow.day,
    );
    final events = _buildSchedule(effectiveDate);
    final ramadanDay = RamadanSchedule.ramadanDayForDate(effectiveDate);
    final nextEvent = _findNextEvent(effectiveNow, events);
    final countdown = nextEvent.time.difference(effectiveNow);

    final fajr = events.firstWhere((e) => e.label == 'Fajr').time;
    final maghrib = events.firstWhere((e) => e.label == 'Maghrib').time;
    final maghribTime = _nextMaghribTime(effectiveNow, effectiveDate);
    final maghribCountdown = maghribTime.difference(effectiveNow);

    final isDaytime = effectiveNow.isAfter(fajr) && effectiveNow.isBefore(maghrib);
    final sunProgress = _progressBetween(effectiveNow, fajr, maghrib);

    if (state.dayOffset == 0) {
      _scheduleMaghribIfNeeded(maghribTime);
    }

    return AppState(
      now: effectiveNow,
      events: events,
      nextEvent: nextEvent,
      countdown: countdown.isNegative ? Duration.zero : countdown,
      maghribCountdown: maghribCountdown.isNegative ? Duration.zero : maghribCountdown,
      maghribTime: maghribTime,
      isDaytime: isDaytime,
      sunProgress: sunProgress,
      ramadanDay: ramadanDay,
      dayOffset: state.dayOffset,
    );
  }

  List<DayEvent> _buildSchedule(DateTime now) {
    final date = DateTime(now.year, now.month, now.day);
    final schedule = RamadanSchedule.scheduleForDate(date);

    return [
      DayEvent(label: 'Fajr', time: RamadanSchedule.atTime(date, schedule.fajr)),
      DayEvent(label: 'Dhuhr', time: RamadanSchedule.atTime(date, schedule.dhuhr)),
      DayEvent(label: 'Asr', time: RamadanSchedule.atTime(date, schedule.asr)),
      DayEvent(label: 'Maghrib', time: RamadanSchedule.atTime(date, schedule.maghrib)),
      DayEvent(label: 'Isha', time: RamadanSchedule.atTime(date, schedule.isha)),
    ];
  }

  DayEvent _findNextEvent(DateTime now, List<DayEvent> events) {
    for (final event in events) {
      if (event.time.isAfter(now)) {
        return event;
      }
    }

    final tomorrow = now.add(const Duration(days: 1));
    final tomorrowEvents = _buildSchedule(tomorrow);
    return tomorrowEvents.first;
  }

  DateTime _nextMaghribTime(DateTime now, DateTime effectiveDate) {
    final baseDate = DateTime(effectiveDate.year, effectiveDate.month, effectiveDate.day);
    final todayMaghrib = RamadanSchedule.maghribForDate(baseDate);
    if (todayMaghrib.isAfter(now)) {
      return todayMaghrib;
    }
    final tomorrow = baseDate.add(const Duration(days: 1));
    return RamadanSchedule.maghribForDate(tomorrow);
  }

  double _progressBetween(DateTime now, DateTime start, DateTime end) {
    if (now.isBefore(start)) return 0;
    if (now.isAfter(end)) return 1;
    final total = end.difference(start).inSeconds;
    final elapsed = now.difference(start).inSeconds;
    if (total == 0) return 0;
    return elapsed / total;
  }

  void _scheduleMaghribIfNeeded(DateTime maghribTime) {
    final scheduledDate = DateTime(maghribTime.year, maghribTime.month, maghribTime.day);
    if (_scheduledMaghribDate != null &&
        _scheduledMaghribDate!.isAtSameMomentAs(scheduledDate)) {
      return;
    }
    _scheduledMaghribDate = scheduledDate;
    if (_settings.backgroundAzanEnabled) {
      _notificationService.scheduleUpcomingMaghrib(maghribTime);
    } else {
      _notificationService.cancelMaghrib();
    }
  }

}
