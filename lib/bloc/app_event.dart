import 'package:equatable/equatable.dart';

sealed class AppEvent extends Equatable {
  const AppEvent();

  @override
  List<Object?> get props => [];
}

class AppStarted extends AppEvent {
  const AppStarted();
}

class AppTicked extends AppEvent {
  const AppTicked(this.now);

  final DateTime now;

  @override
  List<Object?> get props => [now];
}

class AppDayOffsetChanged extends AppEvent {
  const AppDayOffsetChanged(this.offsetDays);

  final int offsetDays;

  @override
  List<Object?> get props => [offsetDays];
}
