import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/doctor/register/model/profile_step3_model.dart';
import 'package:zemyora_doctor/features/doctor/register/repository/register_repository.dart';
import 'package:zemyora_doctor/features/doctor/register/view/international_credentials_screen.dart';
import 'package:zemyora_doctor/features/doctor/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';
import 'package:zemyora_doctor/utils/app_build_methods.dart';

enum MedicalDocType { registrationCertificate, qualificationCertificate }

class MedicalRegistrationViewModel extends ViewModel {
  final String phoneNumber;
  final RegisterRepository _repository;
  final TextEditingController registrationNumberController =
      TextEditingController();

  String? _selectedCouncil;
  DateTime? _expiryDate;
  UploadedDocument? _registrationCertificate;
  UploadedDocument? _qualificationCertificate;
  bool _isConfirmed = false;
  String? _errorMessage;
  String? _optionsError;
  bool _isLoadingOptions = false;
  ProfileStep3ResponseModel? _lastResponse;

  List<String> _registrationCouncils = [];

  MedicalRegistrationViewModel({
    this.phoneNumber = '',
    RegisterRepository? repository,
  }) : _repository = repository ?? RegisterRepository() {
    fetchOptions();
  }

  List<String> get registrationCouncils => _registrationCouncils;
  bool get isLoadingOptions => _isLoadingOptions;
  String? get optionsError => _optionsError;
  ProfileStep3ResponseModel? get lastResponse => _lastResponse;

  String? get selectedCouncil => _selectedCouncil;
  DateTime? get expiryDate => _expiryDate;
  UploadedDocument? get registrationCertificate => _registrationCertificate;
  UploadedDocument? get qualificationCertificate => _qualificationCertificate;
  bool get isConfirmed => _isConfirmed;
  String? get errorMessage => _errorMessage;

  Future<void> fetchOptions() async {
    if (_isLoadingOptions) return;
    _isLoadingOptions = true;
    _optionsError = null;
    notifyListeners();

    try {
      await _repository.getProfileStep3Options(
        onSuccess: (options) {
          _registrationCouncils = options.registrationCouncils;
        },
        onError: (error) {
          _optionsError = error.message.isNotEmpty
              ? error.message
              : 'Failed to load councils. Please try again.';
        },
      );
    } catch (_) {
      // Handled in onError callback
    } finally {
      _isLoadingOptions = false;
      notifyListeners();
    }
  }

  String? get formattedExpiryDate =>
      _expiryDate != null ? DateFormat('dd MMM yyyy').format(_expiryDate!) : null;

  void setCouncil(String council) {
    _selectedCouncil = council;
    _clearError();
    notifyListeners();
  }

  void setExpiryDate(DateTime date) {
    _expiryDate = date;
    _clearError();
    notifyListeners();
  }

  Future<void> pickDocument(MedicalDocType type) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final picked = result.files.single;
      final doc = UploadedDocument(name: picked.name, path: picked.path);
      switch (type) {
        case MedicalDocType.registrationCertificate:
          _registrationCertificate = doc;
          break;
        case MedicalDocType.qualificationCertificate:
          _qualificationCertificate = doc;
          break;
      }
      _clearError();
      notifyListeners();
    }
  }

  void removeDocument(MedicalDocType type) {
    switch (type) {
      case MedicalDocType.registrationCertificate:
        _registrationCertificate = null;
        break;
      case MedicalDocType.qualificationCertificate:
        _qualificationCertificate = null;
        break;
    }
    notifyListeners();
  }

  void toggleConfirmation() {
    _isConfirmed = !_isConfirmed;
    _clearError();
    notifyListeners();
  }

  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
    }
  }

  bool validate() {
    if (registrationNumberController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your registration ID';
      notifyListeners();
      return false;
    }
    if (_selectedCouncil == null || _selectedCouncil!.isEmpty) {
      _errorMessage = 'Please select your registration council';
      notifyListeners();
      return false;
    }
    if (!_isConfirmed) {
      _errorMessage =
          'Please confirm that the provided details are accurate and valid';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  Future<void> onContinue(BuildContext context) async {
    if (isLoading) return;
    if (!validate()) {
      if (_errorMessage != null) {
        showToast(_errorMessage!, isError: true);
      }
      return;
    }

    final formattedValidity = _expiryDate != null
        ? DateFormat('yyyy-MM-dd').format(_expiryDate!)
        : null;

    isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.saveProfileStep3(
        request: ProfileStep3RequestModel(
          phoneNumber: phoneNumber,
          registrationNumber: registrationNumberController.text.trim(),
          registrationCouncil: _selectedCouncil ?? '',
          registrationValidity: formattedValidity,
          detailsConfirmed: _isConfirmed,
          registrationCertificatePath: _registrationCertificate?.path,
          qualificationCertificatePath: _qualificationCertificate?.path,
        ),
        onSuccess: (response) {
          _lastResponse = response;
          if (!context.mounted) return;
          if (response.message.isNotEmpty) {
            showToast(response.message);
          }
          Navigator.pushNamed(
            context,
            InternationalCredentialsScreen.routeName,
            arguments: InternationalCredentialsParams(
              phoneNumber: phoneNumber,
            ),
          );
        },
        onError: (error) {
          _errorMessage = error.message.isNotEmpty
              ? error.message
              : 'Failed to save medical registration. Please try again.';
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
    registrationNumberController.dispose();
    super.dispose();
  }
}
