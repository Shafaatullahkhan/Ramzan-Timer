import 'package:equatable/equatable.dart';

class DayEvent extends Equatable {
  const DayEvent({
    required this.label,
    required this.time,
  });

  final String label;
  final DateTime time;

  @override
  List<Object?> get props => [label, time];
}
