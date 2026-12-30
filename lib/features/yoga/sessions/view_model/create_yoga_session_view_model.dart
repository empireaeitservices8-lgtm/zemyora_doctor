import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/yoga/sessions/model/yoga_sessions_model.dart';
import 'package:zemyora_doctor/features/yoga/sessions/repository/yoga_sessions_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class CreateYogaSessionViewModel extends ViewModel {
  static const List<String> categoryOptions = [
    'Yoga',
    'Meditation',
    'Breathwork',
    'Pranayama',
    'Mindfulness',
  ];

  static const List<String> levelOptions = [
    'Beginner',
    'Intermediate',
    'Advanced',
    'All levels',
  ];

  static const List<String> classFormatOptions = [
    'Group',
    'Individual',
  ];

  static const List<String> durationOptions = [
    '30 minutes',
    '45 minutes',
    '60 minutes',
    '75 minutes',
    '90 minutes',
  ];

  final bool isEdit;
  final YogaSessionModel? existingSession;
  final YogaSessionsRepository _repository;
  final ImagePicker _imagePicker = ImagePicker();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController capacityController =
      TextEditingController(text: '12');
  final TextEditingController feeController =
      TextEditingController(text: '350');
  final TextEditingController descriptionController = TextEditingController();

  File? _coverImage;
  String _selectedCategory = 'Yoga';
  String _selectedLevel = 'Beginner';
  String _selectedFormat = 'Group';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 10, minute: 0);
  String _selectedDuration = '45 minutes';
  bool _dateTimeModified = false;

  CreateYogaSessionViewModel({
    this.isEdit = false,
    this.existingSession,
    YogaSessionsRepository? repository,
  }) : _repository = repository ?? YogaSessionsRepository() {
    if (isEdit && existingSession != null) {
      final s = existingSession!;
      titleController.text = s.title;
      capacityController.text = s.capacity.toString();
      feeController.text = s.formattedFee;
      descriptionController.text = s.description;
      if (s.category.isNotEmpty) _selectedCategory = s.category;
      if (s.level.isNotEmpty) _selectedLevel = s.level;
      if (s.sessionFormat.isNotEmpty) _selectedFormat = s.sessionFormat;
      if (s.durationMinutes > 0) {
        _selectedDuration = '${s.durationMinutes} minutes';
      }
      final parsedStart = DateTime.tryParse(s.startAtUtc)?.toLocal();
      if (parsedStart != null) {
        _selectedDate = DateTime(
          parsedStart.year,
          parsedStart.month,
          parsedStart.day,
        );
        _startTime = TimeOfDay(
          hour: parsedStart.hour,
          minute: parsedStart.minute,
        );
      } else {
        _initDefaultFutureDateTime();
      }
    } else {
      _initDefaultFutureDateTime();
    }
  }

  void _initDefaultFutureDateTime() {
    final defaultStart = _nextFutureDateTime();
    _selectedDate = DateTime(
      defaultStart.year,
      defaultStart.month,
      defaultStart.day,
    );
    _startTime = TimeOfDay(
      hour: defaultStart.hour,
      minute: defaultStart.minute,
    );
  }

  DateTime _nextFutureDateTime() {
    final now = DateTime.now();
    final minsToAdd = 15 - (now.minute % 15);
    return DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
    ).add(Duration(minutes: minsToAdd == 0 ? 15 : minsToAdd));
  }

  DateTime _combinedDateTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  bool _isPastDateTime(DateTime date, TimeOfDay time) {
    return !_combinedDateTime(date, time).isAfter(DateTime.now());
  }

  File? get coverImage => _coverImage;
  String? get existingThumbnailUrl => existingSession?.thumbnailUrl;
  String get selectedCategory => _selectedCategory;
  String get selectedLevel => _selectedLevel;
  String get selectedFormat => _selectedFormat;
  DateTime get selectedDate => _selectedDate;
  TimeOfDay get startTime => _startTime;
  String get selectedDuration => _selectedDuration;

  String get formattedDate => DateFormat('d MMM yyyy').format(_selectedDate);

  String get formattedStartTime {
    final hour = _startTime.hourOfPeriod == 0 ? 12 : _startTime.hourOfPeriod;
    final hourStr = hour.toString().padLeft(2, '0');
    final minStr = _startTime.minute.toString().padLeft(2, '0');
    final period = _startTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hourStr:$minStr $period';
  }

  int get _durationMinutes {
    final match = RegExp(r'\d+').firstMatch(_selectedDuration);
    return int.tryParse(match?.group(0) ?? '') ?? 45;
  }

  String get _startAtUtcIso {
    final localDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _startTime.hour,
      _startTime.minute,
    );
    final utc = localDateTime.toUtc();
    return DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'").format(utc);
  }

  Future<void> pickCoverImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked != null) {
      _coverImage = File(picked.path);
      notifyListeners();
    }
  }

  void setCategory(String value) {
    _selectedCategory = value;
    notifyListeners();
  }

  void setLevel(String value) {
    _selectedLevel = value;
    notifyListeners();
  }

  void setFormat(String value) {
    _selectedFormat = value;
    if (value == 'Individual') {
      capacityController.text = '1';
    } else if (capacityController.text.trim() == '1') {
      capacityController.text = '12';
    }
    notifyListeners();
  }

  void setDate(DateTime date) {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final pickedOnly = DateTime(date.year, date.month, date.day);
    if (pickedOnly.isBefore(todayOnly)) {
      showToast('Please select today or a future date', isError: true);
      return;
    }
    _selectedDate = pickedOnly;
    _dateTimeModified = true;
    if (_isPastDateTime(_selectedDate, _startTime)) {
      final next = _nextFutureDateTime();
      _selectedDate = DateTime(next.year, next.month, next.day);
      _startTime = TimeOfDay(hour: next.hour, minute: next.minute);
    }
    notifyListeners();
  }

  bool setStartTime(TimeOfDay time) {
    if (_isPastDateTime(_selectedDate, time)) {
      showToast('Please select a future time', isError: true);
      return false;
    }
    _startTime = time;
    _dateTimeModified = true;
    notifyListeners();
    return true;
  }

  void setDuration(String value) {
    _selectedDuration = value;
    notifyListeners();
  }

  bool validate() {
    if (titleController.text.trim().isEmpty) {
      showToast('Please enter a session title', isError: true);
      return false;
    }
    final cap = int.tryParse(capacityController.text.trim()) ?? 0;
    if (cap <= 0) {
      showToast('Please enter valid learner capacity', isError: true);
      return false;
    }
    final fee = num.tryParse(feeController.text.trim()) ?? 0;
    if (fee <= 0) {
      showToast('Please enter a valid fee per session', isError: true);
      return false;
    }
    if ((!isEdit || _dateTimeModified) &&
        _isPastDateTime(_selectedDate, _startTime)) {
      showToast('Please select a future date and time', isError: true);
      return false;
    }
    return true;
  }

  Future<void> publishSession(BuildContext context) async {
    if (!validate() || isLoading) return;

    isLoading = true;
    try {
      final capacity = int.tryParse(capacityController.text.trim()) ?? 1;
      final fee = num.tryParse(feeController.text.trim()) ?? 0;

      if (isEdit && existingSession != null && existingSession!.id > 0) {
        await _repository.updateYogaSession(
          id: existingSession!.id,
          title: titleController.text.trim(),
          category: _selectedCategory,
          level: _selectedLevel,
          sessionFormat: _selectedFormat,
          startAtUtc: _startAtUtcIso,
          durationMinutes: _durationMinutes,
          capacity: capacity,
          feeAmount: fee,
          currency: existingSession!.currency,
          description: descriptionController.text.trim(),
          coverImage: _coverImage,
          onSuccess: (response) {
            showToast(
              response.message ?? 'Session updated successfully.',
            );
            if (context.mounted) {
              Navigator.pop(context, true);
            }
          },
          onError: (error) {
            showToast(
              error.message ?? 'Unable to update session.',
              isError: true,
            );
          },
        );
      } else {
        await _repository.createYogaSession(
          title: titleController.text.trim(),
          category: _selectedCategory,
          level: _selectedLevel,
          sessionFormat: _selectedFormat,
          startAtUtc: _startAtUtcIso,
          durationMinutes: _durationMinutes,
          capacity: capacity,
          feeAmount: fee,
          currency: 'INR',
          description: descriptionController.text.trim(),
          coverImage: _coverImage,
          onSuccess: (response) {
            showToast(
              response.message ?? 'Session created successfully.',
            );
            if (context.mounted) {
              Navigator.pop(context, true);
            }
          },
          onError: (error) {
            showToast(
              error.message ?? 'Unable to create session.',
              isError: true,
            );
          },
        );
      }
    } catch (_) {
      showToast(
        isEdit ? 'Unable to update session.' : 'Unable to create session.',
        isError: true,
      );
    } finally {
      isLoading = false;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    capacityController.dispose();
    feeController.dispose();
    descriptionController.dispose();
    super.dispose();
  }
}
