import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step4_model.dart';
import 'package:zemyora_doctor/features/doctor/register/repository/register_repository.dart';
import 'package:zemyora_doctor/features/doctor/register/view/profile_created_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/services/web_api_services.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';
import 'package:zemyora_doctor/utils/sp_keys.dart' as sp_keys;

class InternationalCredentialsViewModel extends ViewModel {
  final String phoneNumber;
  final RegisterRepository _repository;
  final TextEditingController licenceNumberController = TextEditingController();

  String _countryOfPractice = 'India';
  String? _selectedJurisdiction;
  UploadedDocument? _supportingDocument;
  String? _errorMessage;
  String? _optionsError;
  bool _isLoadingOptions = false;
  ProfileStep4ResponseModel? _lastResponse;

  List<String> _countriesOfPractice = [];
  List<String> _additionalJurisdictions = [];

  InternationalCredentialsViewModel({
    this.phoneNumber = '',
    RegisterRepository? repository,
  }) : _repository = repository ?? RegisterRepository() {
    fetchOptions();
  }

  List<String> get countriesOfPractice => _countriesOfPractice;
  List<String> get additionalJurisdictions => _additionalJurisdictions;
  bool get isLoadingOptions => _isLoadingOptions;
  String? get optionsError => _optionsError;
  String? get errorMessage => _errorMessage;
  ProfileStep4ResponseModel? get lastResponse => _lastResponse;

  String get countryOfPractice => _countryOfPractice;
  String? get selectedJurisdiction => _selectedJurisdiction;
  UploadedDocument? get supportingDocument => _supportingDocument;

  Future<void> fetchOptions() async {
    if (_isLoadingOptions) return;
    _isLoadingOptions = true;
    _optionsError = null;
    notifyListeners();

    try {
      await _repository.getProfileStep4Options(
        onSuccess: (options) {
          _countriesOfPractice = options.countriesOfPractice;
          _additionalJurisdictions = options.additionalJurisdictions;
        },
        onError: (error) {
          _optionsError = error.message.isNotEmpty
              ? error.message
              : 'Failed to load options. Please try again.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

  void setCountryOfPractice(String value) {
    _countryOfPractice = value;
    _errorMessage = null;
    notifyListeners();
  }

  void setJurisdiction(String value) {
    _selectedJurisdiction = value;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> pickSupportingDocument() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      _supportingDocument = UploadedDocument(
        name: picked.name,
        path: picked.path,
      );
      notifyListeners();
    }
  }

  void removeSupportingDocument() {
    _supportingDocument = null;
    notifyListeners();
  }

  Future<void> completeRegistration(BuildContext context) async {
    if (isLoading) return;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.saveProfileStep4(
        request: ProfileStep4RequestModel(
          phoneNumber: phoneNumber,
          country: 'IN',
          countryOfPractice: _countryOfPractice,
          additionalJurisdiction: _selectedJurisdiction ?? '',
          internationalLicenceNumber: licenceNumberController.text.trim(),
        ),
        onSuccess: (response) async {
          _lastResponse = response;
          if (response.isApproved &&
              response.token != null &&
              response.token!.isNotEmpty) {
            final sp = await SharedPreferences.getInstance();
            await sp.setString(sp_keys.keyToken, response.token!);
            await WebAPIService().initTokenToHeader();
          }
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          Navigator.pushNamedAndRemoveUntil(
            context,
            ProfileCreatedScreen.routeName,
            (route) => false,
            arguments: ProfileCreatedParams(
              isApproved: response.isApproved,
              verificationStatus: response.verificationStatus,
              message: response.message,
            ),
          );
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to complete registration. Please try again.';
          notifyListeners();
          if (_errorMessage != null) {
            showToast(_errorMessage!, isError: true);
          }
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    licenceNumberController.dispose();
    super.dispose();
  }
}
