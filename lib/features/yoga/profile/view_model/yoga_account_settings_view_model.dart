import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/profile/repository/yoga_profile_repository.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaAccountSettingsViewModel extends ViewModel {
  static const List<String> languageOptions = [
    'English',
    'Malayalam',
    'Hindi',
    'Tamil',
  ];

  final YogaProfileRepository _repository;

  String _selectedLanguage = 'English';
  bool _classReminders = true;
  bool _newBookings = true;
  bool _libraryUpdates = true;
  bool _isFetching = false;

  YogaAccountSettingsViewModel({YogaProfileRepository? repository})
      : _repository = repository ?? YogaProfileRepository();

  String get selectedLanguage => _selectedLanguage;
  bool get classReminders => _classReminders;
  bool get newBookings => _newBookings;
  bool get libraryUpdates => _libraryUpdates;
  bool get isFetching => _isFetching;

  Future<void> fetchPreferences() async {
    _isFetching = true;
    notifyListeners();

    try {
      await _repository.getPreferences(
        onSuccess: (response) {
          if (response.languageLabel.isNotEmpty) {
            _selectedLanguage = response.languageLabel;
          }
          _classReminders = response.classReminders;
          _newBookings = response.newBookings;
          _libraryUpdates = response.libraryUpdates;
        },
        onError: (_) {
          // Keep defaults if GET returns empty or unsupported
        },
      );
    } catch (_) {
      // Handled silently so user can still save preferences
    } finally {
      _isFetching = false;
      notifyListeners();
    }
  }

  void setLanguage(String value) {
    _selectedLanguage = value;
    notifyListeners();
  }

  void setClassReminders(bool value) {
    _classReminders = value;
    notifyListeners();
  }

  void setNewBookings(bool value) {
    _newBookings = value;
    notifyListeners();
  }

  void setLibraryUpdates(bool value) {
    _libraryUpdates = value;
    notifyListeners();
  }

  Future<void> savePreferences(BuildContext context) async {
    if (isLoading) return;

    isLoading = true;
    try {
      await _repository.savePreferences(
        language: _selectedLanguage,
        classReminders: _classReminders,
        newBookings: _newBookings,
        libraryUpdates: _libraryUpdates,
        onSuccess: (response) {
          showToast(
            response.message ?? 'Preferences saved successfully.',
          );
          if (context.mounted) {
            Navigator.pop(context, true);
          }
        },
        onError: (error) {
          showToast(
            error.message ?? 'Unable to save preferences.',
            isError: true,
          );
        },
      );
    } catch (_) {
      showToast('Unable to save preferences.', isError: true);
    } finally {
      isLoading = false;
    }
  }
}
