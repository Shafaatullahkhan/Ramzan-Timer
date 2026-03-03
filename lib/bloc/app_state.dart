import 'package:equatable/equatable.dart';

import '../models/day_event.dart';

class AppState extends Equatable {
  const AppState({
    required this.now,
    required this.events,
    required this.nextEvent,
    required this.countdown,
    required this.maghribCountdown,
    required this.maghribTime,
    required this.isDaytime,
    required this.sunProgress,
    required this.ramadanDay,
    required this.dayOffset,
  });

  final DateTime now;
  final List<DayEvent> events;
  final DayEvent nextEvent;
  final Duration countdown;
  final Duration maghribCountdown;
  final DateTime maghribTime;
  final bool isDaytime;
  final double sunProgress;
  final int ramadanDay;
  final int dayOffset;

  AppState copyWith({
    DateTime? now,
    List<DayEvent>? events,
    DayEvent? nextEvent,
    Duration? countdown,
    Duration? maghribCountdown,
    DateTime? maghribTime,
    bool? isDaytime,
    double? sunProgress,
    int? ramadanDay,
    int? dayOffset,
  }) {
    return AppState(
      now: now ?? this.now,
      events: events ?? this.events,
      nextEvent: nextEvent ?? this.nextEvent,
      countdown: countdown ?? this.countdown,
      maghribCountdown: maghribCountdown ?? this.maghribCountdown,
      maghribTime: maghribTime ?? this.maghribTime,
      isDaytime: isDaytime ?? this.isDaytime,
      sunProgress: sunProgress ?? this.sunProgress,
      ramadanDay: ramadanDay ?? this.ramadanDay,
      dayOffset: dayOffset ?? this.dayOffset,
    );
  }

  @override
  List<Object?> get props => [
        now,
        events,
        nextEvent,
        countdown,
        maghribCountdown,
        maghribTime,
        isDaytime,
        sunProgress,
        ramadanDay,
        dayOffset,
      ];
}
