import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zemyora_doctor/features/register/view/international_credentials_screen.dart';
import 'package:zemyora_doctor/features/register/view_model/upload_documents_view_model.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum MedicalDocType { registrationCertificate, qualificationCertificate }

class MedicalRegistrationViewModel extends ViewModel {
  final TextEditingController registrationNumberController =
      TextEditingController();

  String? _selectedCouncil;
  DateTime? _expiryDate;
  UploadedDocument? _registrationCertificate;
  UploadedDocument? _qualificationCertificate;
  bool _isConfirmed = false;
  String? _errorMessage;

  static const List<String> availableCouncils = [
    'NCISM (National Commission for Indian System of Medicine)',
    'Travancore-Cochin Medical Council (Kerala)',
    'Karnataka Ayurvedic & Unani Practitioners Board',
    'Tamil Nadu Board of Indian Medicine',
    'Maharashtra Council of Indian Medicine',
    'Delhi Bharatiya Chikitsa Parishad',
    'Gujarat Board of Ayurvedic & Unani Systems',
  ];

  String? get selectedCouncil => _selectedCouncil;
  DateTime? get expiryDate => _expiryDate;
  UploadedDocument? get registrationCertificate => _registrationCertificate;
  UploadedDocument? get qualificationCertificate => _qualificationCertificate;
  bool get isConfirmed => _isConfirmed;
  String? get errorMessage => _errorMessage;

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

  void onContinue(BuildContext context) {
    if (!validate()) return;
    Navigator.pushNamed(
      context,
      InternationalCredentialsScreen.routeName,
    );
  }

  @override
  void dispose() {
    registrationNumberController.dispose();
    super.dispose();
  }
}
