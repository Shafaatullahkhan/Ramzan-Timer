import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/app_bloc.dart';
import '../bloc/app_event.dart';
import '../bloc/app_state.dart';
import '../bloc/audio_cubit.dart';
import '../bloc/background_settings_cubit.dart';
import '../bloc/location_cubit.dart';
import '../models/day_event.dart';
import '../services/device_settings_service.dart';
import '../services/notification_service.dart';
import 'widgets/arc_clock.dart';
import 'widgets/gradient_background.dart';
import 'widgets/info_card.dart';
import 'widgets/pill_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<AppBloc, AppState>(
        builder: (context, state) {
          return Stack(
            children: [
              GradientBackground(isDaytime: state.isDaytime),
              SafeArea(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  children: [
                    _TopBar(location: context.watch<LocationCubit>().state),
                    const SizedBox(height: 12),
                    _Header(date: state.now, ramadanDay: state.ramadanDay),
                    const SizedBox(height: 22),
                    _DaySwitcher(
                      offset: state.dayOffset,
                      onChanged: (next) =>
                          context.read<AppBloc>().add(AppDayOffsetChanged(next)),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: ArcClock(
                        progress: state.sunProgress,
                        isDaytime: state.isDaytime,
                        label: _formatTime(state.now),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Center(
                      child: Column(
                        children: [
                          Text(
                            _formatClock(state.now),
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Next: ${state.nextEvent.label} ${_formatTime(state.nextEvent.time)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.75),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _formatDuration(state.maghribCountdown),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.2,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Iftar at ${_formatTime(state.maghribTime)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _EventStrip(events: state.events),
                    const SizedBox(height: 16),
                    _MetaCards(nextEvent: state.nextEvent, ramadanDay: state.ramadanDay),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: PillButton(
                            label: 'Prayer times',
                            isPrimary: true,
                            onTap: () => _showPrayerTimes(context, state.events),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PillButton(
                            label: context.select((AudioCubit cubit) => cubit.state) ? 'Stop Azan' : 'Azan',
                            isPrimary: false,
                            onTap: () => context.read<AudioCubit>().toggleAzan(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _IconPill(icon: Icons.arrow_back_ios_new_rounded),
        const SizedBox(width: 12),
        Text(
          location,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        const Spacer(),
        InkWell(
          onTap: () => _showSettingsSheet(context),
          borderRadius: BorderRadius.circular(12),
          child: _IconPill(icon: Icons.settings_outlined),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.date, required this.ramadanDay});

  final DateTime date;
  final int ramadanDay;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ramadan Day $ramadanDay',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _formatDate(date),
          style: TextStyle(color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }
}

class _DaySwitcher extends StatelessWidget {
  const _DaySwitcher({required this.offset, required this.onChanged});

  final int offset;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _DayChip(
          label: 'Yesterday',
          active: offset == -1,
          onTap: () => onChanged(offset == -1 ? 0 : -1),
        ),
        const SizedBox(width: 8),
        _DayChip(
          label: 'Today',
          active: offset == 0,
          onTap: () => onChanged(0),
        ),
        const SizedBox(width: 8),
        _DayChip(
          label: 'Tomorrow',
          active: offset == 1,
          onTap: () => onChanged(offset == 1 ? 0 : 1),
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFE7B15A) : Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? const Color(0xFF3B1C1C) : Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _EventStrip extends StatelessWidget {
  const _EventStrip({required this.events});

  final List<DayEvent> events;

  @override
  Widget build(BuildContext context) {
    if (events.length < 5) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: InfoCard(
                title: events[0].label,
                value: _formatTime(events[0].time),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InfoCard(
                title: events[1].label,
                value: _formatTime(events[1].time),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InfoCard(
                title: events[2].label,
                value: _formatTime(events[2].time),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InfoCard(
                title: events[3].label,
                value: _formatTime(events[3].time),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: InfoCard(
                title: events[4].label,
                value: _formatTime(events[4].time),
              ),
            ),
            const Spacer(),
          ],
        ),
      ],
    );
  }
}

class _MetaCards extends StatelessWidget {
  const _MetaCards({required this.nextEvent, required this.ramadanDay});

  final DayEvent nextEvent;
  final int ramadanDay;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: InfoCard(
            title: 'Ramadan Day',
            value: 'Day $ramadanDay',
            isWide: true,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: InfoCard(
            title: 'Next event',
            value: '${nextEvent.label} ${_formatTime(nextEvent.time)}',
            isWide: true,
          ),
        ),
      ],
    );
  }
}

class _BackgroundToggle extends StatelessWidget {
  const _BackgroundToggle({required this.enabled, required this.onToggle});

  final bool enabled;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Azan Notification',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  enabled ? 'Enabled' : 'Disabled',
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  'Battery optimization should be disabled for reliable alerts.',
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: enabled,
            onChanged: (_) => onToggle(),
            activeColor: const Color(0xFFE7B15A),
          ),
        ],
      ),
    );
  }
}

class _NotificationStatusCard extends StatelessWidget {
  const _NotificationStatusCard({required this.status});

  final NotificationDebugStatus status;

  String _boolLabel(bool value) => value ? 'Allowed' : 'Blocked';

  String _exactAlarmLabel(bool? value) {
    if (value == null) {
      return 'N/A';
    }
    return value ? 'Allowed' : 'Blocked';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Notification Status',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Notifications: ${_boolLabel(status.notificationsEnabled)}',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            'Exact alarms: ${_exactAlarmLabel(status.exactAlarmEnabled)}',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            'Pending scheduled: ${status.pendingScheduledCount}',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _NotificationTestDebugCard extends StatelessWidget {
  const _NotificationTestDebugCard({required this.info});

  final NotificationTestDebugInfo info;

  String _formatDateTime(DateTime? value) {
    if (value == null) {
      return '-';
    }
    final date =
        '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
    final time =
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}:${value.second.toString().padLeft(2, '0')}';
    return '$date $time';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Test Debug',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Last tap: ${_formatDateTime(info.lastTestTapAt)}',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            'Last scheduled for: ${_formatDateTime(info.lastScheduledFor)}',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _IconPill extends StatelessWidget {
  const _IconPill({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}

String _formatTime(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final suffix = time.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute $suffix';
}

String _formatClock(DateTime time) {
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  final second = time.second.toString().padLeft(2, '0');
  final suffix = time.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$minute:$second $suffix';
}

String _formatDate(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  return '${date.day} ${months[date.month - 1]} ${date.year}';
}

String _formatDuration(Duration duration) {
  final hours = duration.inHours.toString().padLeft(2, '0');
  final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
  final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
  return '$hours:$minutes:$seconds';
}

void _showPrayerTimes(BuildContext context, List<DayEvent> events) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1B183A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      final height = MediaQuery.of(context).size.height * 0.6;
      return SizedBox(
        height: height,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            const Text(
              'Prayer Times',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ...events.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InfoCard(
                  title: event.label,
                  value: _formatTime(event.time),
                  isWide: true,
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

void _showSettingsSheet(BuildContext context) {
  final location = context.read<LocationCubit>().state;
  final controller = TextEditingController(text: location);
  final settingsService = DeviceSettingsService();
  var statusRefreshTick = 0;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: const Color(0xFF1B183A),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(context).viewInsets.bottom + 32,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                const Text(
                  'Settings',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Location',
                    labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FutureBuilder<NotificationDebugStatus>(
                  key: ValueKey(statusRefreshTick),
                  future: context.read<BackgroundSettingsCubit>().fetchNotificationStatus(),
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      return _NotificationStatusCard(status: snapshot.data!);
                    }
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'Loading notification status...',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                _NotificationTestDebugCard(
                  info: context.read<BackgroundSettingsCubit>().fetchTestDebugInfo(),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () async {
                        final opened = await settingsService.openNotificationSettings();
                        if (context.mounted && !opened) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Could not open notification settings.')),
                          );
                        }
                      },
                      child: const Text('Notification settings'),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        final opened = await settingsService.openExactAlarmSettings();
                        if (context.mounted && !opened) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Could not open exact alarm settings.')),
                          );
                        }
                      },
                      child: const Text('Exact alarm settings'),
                    ),
                    OutlinedButton(
                      onPressed: () async {
                        final opened =
                            await settingsService.openBatteryOptimizationSettings();
                        if (context.mounted && !opened) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Could not open battery settings.')),
                          );
                        }
                      },
                      child: const Text('Battery settings'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setModalState(() => statusRefreshTick++),
                    child: const Text('Refresh status'),
                  ),
                ),
                const SizedBox(height: 8),
                BlocBuilder<BackgroundSettingsCubit, bool>(
                  builder: (context, enabled) {
                    return _BackgroundToggle(
                      enabled: enabled,
                      onToggle: () async {
                        await context
                            .read<BackgroundSettingsCubit>()
                            .toggle(context.read<AppBloc>().state.maghribTime);
                        if (context.mounted) {
                          setModalState(() => statusRefreshTick++);
                        }
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: PillButton(
                        label: 'Test alert',
                        isPrimary: false,
                        onTap: () async {
                          final scheduled = await context
                              .read<BackgroundSettingsCubit>()
                              .scheduleQuickTestNotification();
                          if (context.mounted) {
                            setModalState(() => statusRefreshTick++);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  scheduled
                                      ? 'Test alert scheduled for 15 seconds.'
                                      : 'Could not schedule test alert.',
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PillButton(
                        label: 'Save',
                        isPrimary: true,
                        onTap: () async {
                          await context.read<LocationCubit>().setLocation(controller.text);
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: PillButton(
                    label: 'Stop all alerts',
                    isPrimary: false,
                    onTap: () async {
                      await context.read<BackgroundSettingsCubit>().stopAllNotifications();
                      if (context.mounted) {
                        setModalState(() => statusRefreshTick++);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All scheduled alerts were stopped.'),
                          ),
                        );
                      }
                    },
                  ),
                ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
