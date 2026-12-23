import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:zemyora_doctor/providers/view_model.dart';

enum DocumentUploadType {
  registrationCertificate,
  qualificationCertificate,
  identityDocument,
}

class CreateProfileUploadDocumentsViewModel extends ViewModel {
  String? _registrationCertificateName;
  String? _qualificationCertificateName;
  String? _identityDocumentName;
  bool _isConfirmed = false;
  String? _errorMessage;

  String? get registrationCertificateName => _registrationCertificateName;
  String? get qualificationCertificateName => _qualificationCertificateName;
  String? get identityDocumentName => _identityDocumentName;
  bool get isConfirmed => _isConfirmed;
  String? get errorMessage => _errorMessage;

  Future<void> pickDocument(DocumentUploadType type) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    );
    if (result != null && result.files.isNotEmpty) {
      final fileName = result.files.single.name;
      switch (type) {
        case DocumentUploadType.registrationCertificate:
          _registrationCertificateName = fileName;
          break;
        case DocumentUploadType.qualificationCertificate:
          _qualificationCertificateName = fileName;
          break;
        case DocumentUploadType.identityDocument:
          _identityDocumentName = fileName;
          break;
      }
      _errorMessage = null;
      notifyListeners();
    }
  }

  void toggleConfirmation() {
    _isConfirmed = !_isConfirmed;
    if (_errorMessage != null) {
      _errorMessage = null;
    }
    notifyListeners();
  }

  bool validate() {
    if (_registrationCertificateName == null) {
      _errorMessage = 'Please upload your registration certificate';
      notifyListeners();
      return false;
    }
    if (_qualificationCertificateName == null) {
      _errorMessage = 'Please upload your qualification certificate';
      notifyListeners();
      return false;
    }
    if (_identityDocumentName == null) {
      _errorMessage = 'Please upload your identity document';
      notifyListeners();
      return false;
    }
    if (!_isConfirmed) {
      _errorMessage = 'Please confirm that the details provided are accurate';
      notifyListeners();
      return false;
    }
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void submitProfile(BuildContext context) {
    if (!validate()) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile submitted for verification!'),
      ),
    );
  }
}
