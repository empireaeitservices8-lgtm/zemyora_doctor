import 'package:flutter/material.dart';

enum ScheduleSlotType { available, booked, followUp, blocked }

class ScheduleSlotModel {
  final String time;
  final String title;
  final String subtitle;
  final ScheduleSlotType type;

  const ScheduleSlotModel({
    required this.time,
    required this.title,
    required this.subtitle,
    required this.type,
  });

  Color get accentColor => switch (type) {
        ScheduleSlotType.available => const Color(0xFF395644),
        ScheduleSlotType.booked => const Color(0xFF5D8A6B),
        ScheduleSlotType.followUp => const Color(0xFF9A6324),
        ScheduleSlotType.blocked => const Color(0xFF7B837E),
      };
}

class ScheduleDayItem {
  final String weekdayInitial;
  final int dayNumber;
  final String fullDateLabel;
  final List<ScheduleSlotModel> slots;

  const ScheduleDayItem({
    required this.weekdayInitial,
    required this.dayNumber,
    required this.fullDateLabel,
    required this.slots,
  });
}
