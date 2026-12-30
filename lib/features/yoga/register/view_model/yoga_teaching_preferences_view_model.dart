import 'package:flutter/material.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step4_model.dart';
import 'package:zemyora_doctor/features/yoga/register/model/yoga_profile_step4_options_model.dart';
import 'package:zemyora_doctor/features/yoga/register/repository/yoga_register_repository.dart';
import 'package:zemyora_doctor/features/yoga/register/view/yoga_profile_created_screen.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

class YogaTeachingPreferencesViewModel extends ViewModel {
  final String phoneNumber;
  final YogaRegisterRepository _repository;

  YogaProfileStep4OptionsModel _options = const YogaProfileStep4OptionsModel();
  bool _isLoadingOptions = false;
  String? _optionsError;

  final List<String> _selectedCategories = [];
  final List<String> _selectedLevels = [];
  String? _selectedClassFormat;
  String? _selectedCountry;
  String? _selectedTimeZone;

  YogaTeachingPreferencesViewModel({
    this.phoneNumber = '',
    YogaRegisterRepository? repository,
  }) : _repository = repository ?? YogaRegisterRepository() {
    fetchOptions();
  }

  List<String> get sessionCategoryOptions => _options.sessionCategories;
  List<String> get learnerLevelOptions => _options.learnerLevels;
  List<String> get classFormatOptions => _options.classFormats;
  List<String> get countryOptions => _options.countries;
  List<String> get timeZoneOptions => _options.timezones;
  bool get isLoadingOptions => _isLoadingOptions;
  String? get optionsError => _optionsError;

  List<String> get selectedCategories => List.unmodifiable(_selectedCategories);
  String get formattedCategories => _selectedCategories.join(', ');

  List<String> get selectedLevels => List.unmodifiable(_selectedLevels);
  String get formattedLevels => _selectedLevels.join(', ');

  String? get selectedClassFormat => _selectedClassFormat;
  String? get selectedCountry => _selectedCountry;
  String? get selectedTimeZone => _selectedTimeZone;

  Future<void> fetchOptions() async {
    if (_isLoadingOptions) return;
    _isLoadingOptions = true;
    _optionsError = null;
    notifyListeners();

    try {
      await _repository.getProfileStep4Options(
        onSuccess: (response) {
          _options = response;
          if (_selectedCountry == null && response.countries.isNotEmpty) {
            _selectedCountry = response.countries.first;
          }
          if (_selectedTimeZone == null && response.timezones.isNotEmpty) {
            _selectedTimeZone = response.timezones.first;
          }
        },
        onError: (error) {
          _optionsError = error.message.isNotEmpty
              ? error.message
              : 'Failed to load preferences options.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

  void toggleCategory(String value) {
    if (_selectedCategories.contains(value)) {
      _selectedCategories.remove(value);
    } else {
      _selectedCategories.add(value);
    }
    notifyListeners();
  }

  void toggleLevel(String value) {
    if (_selectedLevels.contains(value)) {
      _selectedLevels.remove(value);
    } else {
      _selectedLevels.add(value);
    }
    notifyListeners();
  }

  void setClassFormat(String value) {
    _selectedClassFormat = value;
    notifyListeners();
  }

  void setCountry(String value) {
    _selectedCountry = value;
    notifyListeners();
  }

  void setTimeZone(String value) {
    _selectedTimeZone = value;
    notifyListeners();
  }

  List<String> _resolveClassFormatsList() {
    final fmt = (_selectedClassFormat ?? '').trim();
    if (fmt.toLowerCase().contains('and')) {
      return ['Group', 'Individual'];
    }
    return fmt.isNotEmpty ? [fmt] : [];
  }

  bool validate() {
    if (_selectedCategories.isEmpty) {
      showToast('Please select at least one session category', isError: true);
      return false;
    }
    if (_selectedLevels.isEmpty) {
      showToast('Please select at least one learner level', isError: true);
      return false;
    }
    if (_selectedClassFormat == null || _selectedClassFormat!.isEmpty) {
      showToast('Please select class format', isError: true);
      return false;
    }
    if (_selectedCountry == null || _selectedCountry!.isEmpty) {
      showToast('Please select country of teaching', isError: true);
      return false;
    }
    if (_selectedTimeZone == null || _selectedTimeZone!.isEmpty) {
      showToast('Please select time zone', isError: true);
      return false;
    }
    return true;
  }

  Future<void> completeRegistration(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) return;

    isLoading = true;
    notifyListeners();

    try {
      await _repository.saveProfileStep4(
        request: YogaProfileStep4RequestModel(
          phoneNumber: phoneNumber,
          country: 'IN',
          sessionCategories: List<String>.from(_selectedCategories),
          learnerLevels: List<String>.from(_selectedLevels),
          classFormats: _resolveClassFormatsList(),
          countryOfTeaching: _selectedCountry ?? '',
          timezone: _selectedTimeZone ?? '',
        ),
        onSuccess: (response) {
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          Navigator.pushNamedAndRemoveUntil(
            context,
            YogaProfileCreatedScreen.routeName,
            (route) => false,
            arguments: YogaProfileCreatedParams(
              phoneNumber: phoneNumber,
              timezone: _selectedTimeZone ?? 'IST (UTC+05:30)',
            ),
          );
        },
        onError: (error) {
          showToast(
            error.message.isNotEmpty
                ? error.message
                : 'Failed to complete registration. Please try again.',
            isError: true,
          );
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
